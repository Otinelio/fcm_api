<?php

namespace App\Http\Controllers\Api;

use App\Events\LoyaltyCardUpdated;
use App\Events\LoyaltyRewardUpdated;
use App\Http\Controllers\Controller;
use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\LoyaltyReward;
use App\Models\Restaurant;
use App\Services\Fraud\TransactionFraudDetectionService;
use App\Services\Loyalty\LoyaltyTierService;
use App\Services\NotificationDispatcher;
use App\Services\Referral\ReferralService;
use App\Support\CurrentActor;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Dashboard marchand : clientèle, validation de tampons et statistiques.
 *
 * Ces données vivaient côté Supabase alors que l'inscription marchand écrit
 * dans Laravel : le dashboard n'y trouvait jamais rien. Tout est ici adossé
 * aux tables `loyalty_cards` / `loyalty_transactions` du commerce authentifié.
 */
class MerchantDashboardController extends Controller
{
    public function __construct(
        private readonly ReferralService $referralService,
        private readonly NotificationDispatcher $notifications,
        private readonly TransactionFraudDetectionService $fraudDetectionService,
    ) {}

    /**
     * GET /api/merchant/clients
     *
     * Clientèle du commerce (une ligne par carte de fidélité), paginée.
     *
     * Paramètres :
     * - `q` : recherche sur le nom/téléphone ;
     * - `inactive_days` : inactifs depuis N jours (ou jamais actifs) ;
     * - `level` : clé canonique de niveau (`bronze|silver|gold|platinum|custom`) ;
     * - `min_lifetime_cashback` : cashback cumulé à vie >= N FCFA (cashback uniquement) ;
     * - `min_cycles` : ayant terminé le programme au moins N fois ;
     * - `sort` : `activity` (défaut) | `recent` | `oldest` ;
     * - `page` / `per_page` : pagination (per_page plafonné à 100).
     */
    public function clients(Request $request): JsonResponse
    {
        $restaurant = $this->restaurant($request);

        $query = LoyaltyCard::query()
            ->with(['client', 'loyaltyProgram.tiers', 'lastCashbackEarnTransaction'])
            ->where('restaurant_id', $restaurant->id);

        if ($search = trim((string) $request->query('q', ''))) {
            $escapedSearch = str_replace(['\\', '%', '_'], ['\\\\', '\\%', '\\_'], $search);
            $query->whereHas('client', function ($q) use ($escapedSearch) {
                $q->where('first_name', 'like', "%{$escapedSearch}%")
                    ->orWhere('last_name', 'like', "%{$escapedSearch}%")
                    ->orWhere('phone', 'like', "%{$escapedSearch}%");
            });
        }

        if (($inactiveDays = (int) $request->query('inactive_days', 0)) > 0) {
            $limit = now()->subDays($inactiveDays);
            $query->where(function ($q) use ($limit) {
                $q->whereNull('last_activity_at')
                    ->orWhere('last_activity_at', '<', $limit);
            });
        }

        if (($minCycles = (int) $request->query('min_cycles', 0)) > 0) {
            $query->where('cycles_completed', '>=', $minCycles);
        }

        match (trim((string) $request->query('sort', 'activity'))) {
            'recent' => $query->orderByDesc('created_at'),
            'oldest' => $query->orderBy('created_at'),
            default => $query->orderByRaw('COALESCE(last_activity_at, created_at) DESC'),
        };

        $perPage = (int) $request->query('per_page', 25);
        if ($perPage < 1) {
            $perPage = 25;
        }
        $perPage = min($perPage, 100);
        $page = max((int) $request->query('page', 1), 1);

        $levelKey = trim((string) $request->query('level', ''));
        $minLifetimeCashback = (float) $request->query('min_lifetime_cashback', 0);

        // Chemin rapide SQL : sans filtre PHP (`level` ou `min_lifetime_cashback`),
        // on pagine directement en base au lieu d'hydrater tous les clients.
        if ($levelKey === '' && $minLifetimeCashback <= 0) {
            $paginator = $query->paginate($perPage, ['*'], 'page', $page);

            return response()->json([
                'data' => collect($paginator->items())
                    ->map(fn (LoyaltyCard $card) => $this->cardData($card))
                    ->all(),
                'meta' => [
                    'current_page' => $paginator->currentPage(),
                    'last_page' => max(1, $paginator->lastPage()),
                    'per_page' => $paginator->perPage(),
                    'total' => $paginator->total(),
                ],
            ]);
        }

        $cards = $query->get();

        // Filtre de niveau en PHP : le niveau courant est résolu depuis les
        // paliers du programme (LoyaltyTierService), ce n'est pas une colonne
        // requêtable en SQL.
        if ($levelKey !== '') {
            $target = mb_strtolower($levelKey);
            $cards = $cards
                ->filter(function (LoyaltyCard $card) use ($target) {
                    $cardLevel = $card->level;
                    if (! $cardLevel) {
                        return false;
                    }
                    $key = $cardLevel['key'] ?? '';
                    $name = mb_strtolower(trim((string) ($cardLevel['name'] ?? '')));

                    return $key === $target || $name === $target;
                })
                ->values();
        }

        // Segmentation marchand par cashback cumulé à vie (spec §7)
        if ($minLifetimeCashback > 0) {
            $tierService = app(LoyaltyTierService::class);
            $cards = $cards
                ->filter(fn (LoyaltyCard $card) => $tierService->lifetimeCashback($card) >= $minLifetimeCashback)
                ->values();
        }

        return response()->json([
            'data' => $cards
                ->forPage($page, $perPage)
                ->values()
                ->map(fn (LoyaltyCard $card) => $this->cardData($card))
                ->all(),
            'meta' => [
                'current_page' => $page,
                'last_page' => max(1, (int) ceil($cards->count() / $perPage)),
                'per_page' => $perPage,
                'total' => $cards->count(),
            ],
        ]);
    }

    /**
     * GET /api/merchant/clients/{loyaltyCard}
     */
    public function showClient(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $this->authorizeCard($request, $loyaltyCard);
        $loyaltyCard->load('client');

        return response()->json(['client' => $this->cardData($loyaltyCard)]);
    }

    /**
     * GET /api/merchant/clients/lookup?code=
     *
     * Retrouve une carte du commerce depuis son `card_code`, son `qr_token`
     * ou le `uuid` du client — les trois identifiants que l'écran de
     * validation peut recevoir (saisie manuelle ou scan).
     */
    public function lookup(Request $request): JsonResponse
    {
        $request->validate(['code' => ['required', 'string']]);
        $restaurant = $this->restaurant($request);
        $code = trim($request->query('code'));

        // `qr_token` et `clients.uuid` sont des colonnes UUID : les comparer à
        // un code de carte (ex. « QDA9D363 ») ferait échouer la requête
        // Postgres sur un cast invalide, pas seulement renvoyer 0 ligne.
        $isUuid = (bool) preg_match(
            '/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i',
            $code,
        );

        // Saisie manuelle d'un numéro de téléphone : le marchand peut le
        // taper avec espaces/tirets et sans l'indicatif pays. On compare sur
        // les chiffres seuls et on tolère l'indicatif manquant (`LIKE
        // '%suffixe'`) — seuil de 6 chiffres pour éviter un faux positif sur
        // une saisie trop courte.
        $phoneDigits = preg_replace('/\D+/', '', $code);

        $card = LoyaltyCard::query()
            ->with('client')
            ->where('restaurant_id', $restaurant->id)
            ->where(function ($q) use ($code, $isUuid, $phoneDigits) {
                $q->where('card_code', $code);
                if ($isUuid) {
                    $q->orWhere('qr_token', $code)
                        ->orWhereHas('client', fn ($c) => $c->where('uuid', $code));
                }
                if (strlen($phoneDigits) >= 6) {
                    $q->orWhereHas('client', function ($c) use ($phoneDigits) {
                        $c->whereRaw(
                            "regexp_replace(phone, '\\D', '', 'g') LIKE ?",
                            ["%{$phoneDigits}"],
                        );
                    });
                }
            })
            ->first();

        if (! $card) {
            return response()->json([
                'message' => 'Aucun client de votre commerce ne correspond à ce code.',
            ], 404);
        }

        return response()->json(['client' => $this->cardData($card)]);
    }

    /** FCFA par point en mode "Achat", si le programme n'a pas sa propre valeur. */
    private const DEFAULT_FCFA_PER_POINT = 100;

    /**
     * POST /api/merchant/clients/{loyaltyCard}/stamps
     *
     * Accorde un tampon (ou des points) et débloque la récompense dès que
     * l'objectif du programme est atteint. La transaction est journalisée
     * dans `loyalty_transactions` — c'est elle qui alimente les statistiques.
     *
     * En mode "Achat" (`spend`), le gain n'est plus un forfait de 1 : le
     * marchand saisit le montant réel (`amount_fcfa`), converti en points au
     * taux du programme (`config.fcfa_per_point`, 100 par défaut — même
     * valeur que `LoyaltyProgramController::store`, c'est le taux déjà
     * annoncé au marchand pendant l'onboarding).
     */
    public function addStamp(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $restaurant = $this->authorizeCard($request, $loyaltyCard);

        if (! in_array($loyaltyCard->status, ['active', 'reward_available'], true)) {
            return response()->json([
                'message' => 'Cette carte n\'est plus active.',
            ], 422);
        }

        $program = $restaurant->loyaltyProgram;
        if (! $program) {
            return response()->json([
                'message' => 'Aucun programme de fidélité actif.',
            ], 422);
        }

        // Anti double-validation : deux scans/taps rapprochés sur la même
        // carte (mauvais réseau, double-tap) ne doivent pas accorder deux
        // fois le gain. Verrou court, libéré à la fin du bloc.
        $lock = Cache::lock("add-stamp:{$loyaltyCard->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Validation déjà en cours pour cette carte, réessayez dans un instant.',
            ], 409);
        }

        try {
            // Chemin de code structurellement séparé (pas une branche
            // conditionnelle dans `grantStampOrPoints`) : le cashback n'a ni
            // cycle ni objectif, aucun reset ne doit jamais pouvoir s'y
            // appliquer, même par erreur future dans l'autre méthode.
            return $program->type === 'cashback'
                ? $this->grantCashback($request, $restaurant, $loyaltyCard, $program)
                : $this->grantStampOrPoints($request, $restaurant, $loyaltyCard, $program);
        } finally {
            $lock->release();
        }
    }

    /**
     * DELETE /api/merchant/clients/{loyaltyCard}/stamps
     *
     * Retire le dernier tampon accordé sur cette carte (erreur de saisie,
     * scan en double non intercepté...). Restaure `stamps_current` à sa
     * valeur exacte d'avant ce gain (voir `meta.before` posé par
     * `grantStampOrPoints`) et annule les récompenses qu'il avait
     * débloquées — refusé si l'une d'elles a déjà été utilisée par le
     * client, pour ne jamais lui reprendre un avantage déjà consommé.
     *
     * Append-only : la ligne `stamp` d'origine n'est JAMAIS mutée (aucun
     * statut `canceled`) — le retrait est journalisé par une nouvelle ligne
     * `stamp_reversal` (valeur négative, `meta.reverses_transaction_id`,
     * opérateur identifié). L'historique marchand ET client montre donc à
     * la fois le gain et son retrait, ce qui est l'exigence anti-fraude ;
     * les lignes déjà inversées ne sont plus éligibles à un nouveau retrait.
     */
    public function removeStamp(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $restaurant = $this->authorizeCard($request, $loyaltyCard);

        // Même verrou que `addStamp` : les deux opérations mutent
        // `stamps_current` sur la même carte, elles ne doivent jamais
        // s'exécuter en même temps.
        $lock = Cache::lock("add-stamp:{$loyaltyCard->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Validation déjà en cours pour cette carte, réessayez dans un instant.',
            ], 409);
        }

        try {
            // Ids des tampons déjà inversés par une reversal valide — lus
            // depuis `meta` en PHP pour rester indépendants du driver SQL
            // (SQLite en test, Postgres en dev).
            $reversedIds = collect(DB::table('loyalty_transactions')
                ->where('loyalty_card_id', $loyaltyCard->id)
                ->where('type', 'stamp_reversal')
                ->pluck('meta'))
                ->map(fn ($meta) => json_decode((string) $meta, true)['reverses_transaction_id'] ?? null)
                ->filter()
                ->all();

            $lastStamp = DB::table('loyalty_transactions')
                ->where('loyalty_card_id', $loyaltyCard->id)
                ->where('type', 'stamp')
                ->where('status', 'valid')
                ->when($reversedIds !== [], fn ($q) => $q->whereNotIn('id', $reversedIds))
                ->orderByDesc('id')
                ->first();

            if (! $lastStamp) {
                return response()->json(['message' => 'Aucun tampon à retirer.'], 422);
            }

            // Pré-vérification rapide (hors transaction, sans verrou ligne) :
            // rejette tout de suite le cas courant. Ne suffit pas à elle
            // seule — voir le re-check verrouillé ci-dessous.
            $rewards = LoyaltyReward::where('loyalty_transaction_id', $lastStamp->id)->get();

            if ($rewards->contains(fn ($r) => $r->status === 'used')) {
                return response()->json([
                    'message' => 'Impossible de retirer ce tampon : la récompense qu\'il a débloquée a déjà été utilisée.',
                ], 422);
            }

            $meta = $lastStamp->meta ? json_decode($lastStamp->meta, true) : null;
            if (! is_array($meta) || ! array_key_exists('before', $meta)) {
                return response()->json([
                    'message' => 'Ce tampon a été accordé avant la mise à jour du système et ne peut pas être retiré automatiquement.',
                ], 422);
            }

            $staffUserId = CurrentActor::resolve($request)->staffUser?->id;

            // Nombre de cycles franchis par le gain qu'on retire (journalisé
            // dans meta.cycles par grantStampOrPoints ; 0 pour les tampons
            // antérieurs à cette colonne). Ces cycles doivent disparaître du
            // compteur comme la progression et les récompenses associées.
            $cyclesUndone = (int) ($meta['cycles'] ?? 0);

            DB::transaction(function () use ($loyaltyCard, $lastStamp, $meta, $staffUserId, $cyclesUndone) {
                // Re-lecture verrouillée (`lockForUpdate`) : `redeemReward`
                // verrouille la même ligne avant de passer une récompense à
                // `used` (voir plus bas dans ce fichier). Sans ce verrou, un
                // scan de récompense concurrent au retrait pourrait passer
                // les deux vérifications "available" en parallèle, puis ce
                // retrait écraserait le `used` tout juste posé par un
                // `canceled` — la récompense légitimement consommée par le
                // client disparaîtrait de son historique.
                $rewards = LoyaltyReward::where('loyalty_transaction_id', $lastStamp->id)
                    ->lockForUpdate()
                    ->get();

                abort_if(
                    $rewards->contains(fn ($r) => $r->status === 'used'),
                    422,
                    'Impossible de retirer ce tampon : la récompense qu\'il a débloquée a déjà été utilisée.',
                );

                $progress = $loyaltyCard->progress ?? [];

                // D'autres récompenses (d'un cycle antérieur) peuvent rester
                // disponibles indépendamment de celles qu'on annule ici.
                $stillAvailable = LoyaltyReward::where('loyalty_card_id', $loyaltyCard->id)
                    ->where('status', 'available')
                    ->whereNotIn('id', $rewards->pluck('id'))
                    ->exists();

                $loyaltyCard->update([
                    'progress' => array_merge($progress, ['stamps_current' => $meta['before']]),
                    'status' => $stillAvailable ? 'reward_available' : 'active',
                    'completed_at' => null,
                    'last_activity_at' => now(),
                    'cycles_completed' => max(0, (int) $loyaltyCard->cycles_completed - $cyclesUndone),
                ]);

                foreach ($rewards as $reward) {
                    // `loyalty_transaction_id` reste pointé sur la ligne
                    // stamp ORIGINALE : c'est bien « la transaction qui a
                    // débloqué la récompense » (sémantique de la colonne,
                    // cf. migration). Le fait qu'elle soit annulée se lit
                    // via `canceled_*` + la reversal liée dans l'historique.
                    $reward->update([
                        'status' => 'canceled',
                        'canceled_at' => now(),
                        'cancel_reason' => 'Tampon retiré par le marchand',
                        'canceled_by_staff_user_id' => $staffUserId,
                    ]);
                }

                // Append-only : nouvelle ligne inverse plutôt que mutation
                // de la ligne d'origine. Valeur négative = miroir exact du
                // gain ; `reverses_transaction_id` permet de retrouver la
                // paire gain/retrait dans l'audit.
                DB::table('loyalty_transactions')->insert([
                    'loyalty_card_id' => $loyaltyCard->id,
                    'type' => 'stamp_reversal',
                    'value' => -abs((float) $lastStamp->value),
                    'validation_method' => 'merchant_app',
                    'status' => 'valid',
                    'staff_user_id' => $staffUserId,
                    'meta' => json_encode(['reverses_transaction_id' => $lastStamp->id]),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                // Annule les signaux `cycle_completed` générés par le gain
                // retiré (les plus récents d'abord) — append-only : statut
                // `canceled`, jamais de suppression.
                if ($cyclesUndone > 0) {
                    $cycleIds = DB::table('loyalty_transactions')
                        ->where('loyalty_card_id', $loyaltyCard->id)
                        ->where('type', 'cycle_completed')
                        ->where('status', 'valid')
                        ->orderByDesc('id')
                        ->limit($cyclesUndone)
                        ->pluck('id');

                    if ($cycleIds->isNotEmpty()) {
                        DB::table('loyalty_transactions')
                            ->whereIn('id', $cycleIds)
                            ->update(['status' => 'canceled', 'updated_at' => now()]);
                    }
                }
            });

            $freshCard = $loyaltyCard->fresh()->load(['client', 'loyaltyProgram']);
            LoyaltyCardUpdated::dispatch($freshCard);

            foreach ($rewards as $reward) {
                LoyaltyRewardUpdated::dispatch($reward->fresh()->load('loyaltyCard.client'));
            }

            $removedValue = abs((int) $lastStamp->value);
            $freshProgram = $freshCard->loyaltyProgram;
            if ($freshProgram?->type === 'spend') {
                $this->notifications->send(
                    $freshCard->client,
                    'points_removed',
                    "{$restaurant->name} • Points retirés",
                    "{$removedValue} point(s) retirés sur votre carte.",
                    ['card_id' => $freshCard->id, 'value' => $removedValue],
                );
            } else {
                $this->notifications->send(
                    $freshCard->client,
                    'stamp_removed',
                    "{$restaurant->name} • Tampon retiré",
                    "Un tampon a été retiré de votre carte.",
                    ['card_id' => $freshCard->id, 'value' => 1],
                );
            }

            return response()->json([
                'message' => 'Tampon retiré.',
                'client' => $this->cardData($freshCard),
            ]);
        } finally {
            $lock->release();
        }
    }

    /**
     * Mode Cashback : crédite un pourcentage du montant de l'achat en solde
     * utilisable — pas de cycle, pas de récompense, pas de reset.
     */
    private function grantCashback(
        Request $request,
        Restaurant $restaurant,
        LoyaltyCard $loyaltyCard,
        LoyaltyProgram $program,
    ): JsonResponse {
        $request->validate([
            'amount_fcfa' => ['required', 'numeric', 'min:1'],
        ], [
            'amount_fcfa.required' => 'Le montant de l\'achat est requis pour ce programme.',
        ]);

        $tierService = app(LoyaltyTierService::class);
        $tiers = $tierService->tiers($program);

        // Capturé avant toute mutation — seul moyen de détecter un
        // changement de niveau (`LoyaltyCard::level` est un accesseur
        // recalculé à la lecture, jamais stocké).
        $levelKeyBefore = $loyaltyCard->level['key'] ?? null;

        $amountFcfa = (float) $request->input('amount_fcfa');
        $percentage = (float) ($program->config['cashback_percentage'] ?? 0);
        $earnedFcfa = round($amountFcfa * $percentage / 100, 2);

        $idempotencyKey = $request->input('idempotency_key');
        if ($idempotencyKey) {
            $existing = DB::table('loyalty_transactions')
                ->where('loyalty_card_id', $loyaltyCard->id)
                ->where('meta->idempotency_key', (string) $idempotencyKey)
                ->first();
            if ($existing) {
                return response()->json([
                    'message' => 'Transaction déjà traitée.',
                    'client' => $this->cardData($loyaltyCard->fresh()->load(['client', 'loyaltyProgram'])),
                    'cashback_earned' => (float) $existing->value,
                ]);
            }
        }

        $this->fraudDetectionService->validateAndThrowIfSuspicious(
            $loyaltyCard,
            $program,
            $amountFcfa,
            $earnedFcfa,
            'cashback_earn',
            $restaurant
        );

        $staffUserId = CurrentActor::resolve($request)->staffUser?->id;
        $restaurantId = $restaurant->id;
        $createdRewardIds = [];

        DB::transaction(function () use (
            $loyaltyCard, $program, $tierService, $earnedFcfa, $amountFcfa, $tiers, $restaurantId, $staffUserId, $idempotencyKey, &$createdRewardIds,
        ) {
            $card = LoyaltyCard::query()
                ->whereKey($loyaltyCard->id)
                ->lockForUpdate()
                ->first();

            $balanceBefore = (float) $card->cashback_balance_fcfa;

            $cashbackMeta = [
                'before' => $balanceBefore,
                'after' => $balanceBefore + $earnedFcfa,
            ];
            if ($idempotencyKey) {
                $cashbackMeta['idempotency_key'] = $idempotencyKey;
            }

            DB::table('loyalty_transactions')->insert([
                'loyalty_card_id' => $card->id,
                'type' => 'cashback_earn',
                'value' => $earnedFcfa,
                'montant_commande_fcfa' => $amountFcfa,
                'validation_method' => 'merchant_app',
                'status' => 'valid',
                'staff_user_id' => $staffUserId,
                'meta' => json_encode($cashbackMeta),
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            // Si cette opération est la toute première du filleul sur cette
            // carte et qu'un parrainage est en attente, la valide et
            // débloque la récompense du parrain — voir `ReferralService`.
            $this->referralService->validateFirstOperation($card);

            $card->update([
                'cashback_balance_fcfa' => $balanceBefore + $earnedFcfa,
                'last_activity_at' => now(),
            ]);

            // Relation déjà résolue dans ce contrôleur (`$program`) : évite
            // que `lifetimeMetric()` recharge le programme depuis une
            // relation potentiellement pas encore en cache sur ce modèle.
            $card->setRelation('loyaltyProgram', $program);
            $metricAfter = $tierService->lifetimeMetric($card);

            foreach ($this->cashbackTiersToUnlock($card, $tiers, $metricAfter) as $tier) {
                $rewardDescription = trim((string) ($tier['reward_description'] ?? ''));
                if ($rewardDescription === '') {
                    // Palier sans récompense configurée : attribue
                    // seulement le niveau (déjà reflété par
                    // `LoyaltyCard::level`, calculé à la lecture) — rien à
                    // débloquer.
                    continue;
                }

                $reward = LoyaltyReward::create([
                    'loyalty_card_id' => $loyaltyCard->id,
                    'restaurant_id' => $restaurantId,
                    'program_tier_id' => $tier['id'],
                    'title' => $rewardDescription,
                    'unlocked_at' => now(),
                    'expires_at' => $tier['validity_days'] ? now()->addDays((int) $tier['validity_days']) : null,
                ]);
                $createdRewardIds[] = $reward->id;
            }
        });

        $freshCard = $loyaltyCard->fresh()->load(['client.deviceTokens']);
        $freshCard->setRelation('loyaltyProgram', $program);
        LoyaltyCardUpdated::dispatch($freshCard);

        $restaurantCtx = $this->notificationRestaurantContext($restaurant, $program);

        $this->notifications->send(
            $freshCard->client,
            'cashback_received',
            "{$restaurant->name} • Cashback reçu",
            number_format($earnedFcfa, 0, ',', ' ')." FCFA de cashback crédités.",
            array_merge($restaurantCtx, ['card_id' => $freshCard->id]),
        );

        $levelAfter = $freshCard->level;
        $levelKeyAfter = $levelAfter['key'] ?? null;
        if ($levelKeyAfter !== null && $levelKeyAfter !== $levelKeyBefore) {
            $this->notifications->send(
                $freshCard->client,
                'level_up',
                "{$restaurant->name} • Nouveau niveau 🏆",
                "Vous êtes maintenant niveau {$levelAfter['name']} !",
                array_merge($restaurantCtx, ['card_id' => $freshCard->id, 'level_name' => $levelAfter['name']]),
            );
        }

        if ($createdRewardIds !== []) {
            $rewards = LoyaltyReward::with('programTier.loyaltyProgram')
                ->whereIn('id', $createdRewardIds)
                ->get();
            foreach ($rewards as $reward) {
                $reward->setRelation('loyaltyCard', $freshCard);
                LoyaltyRewardUpdated::dispatch($reward);
                $this->notifications->send(
                    $freshCard->client,
                    'reward_unlocked',
                    "{$restaurant->name} • Récompense débloquée 🎁",
                    "Récompense débloquée : {$reward->title}",
                    array_merge($restaurantCtx, ['reward_id' => $reward->id]),
                );
            }
        }

        return response()->json([
            'message' => number_format($earnedFcfa, 0, ',', ' ').' FCFA de cashback crédités.',
            'reward_unlocked' => count($createdRewardIds) > 0,
            'rewards_unlocked_count' => count($createdRewardIds),
            'cashback_earned' => $earnedFcfa,
            'client' => $this->cardData($freshCard),
        ]);
    }

    /**
     * Paliers franchis entre `$before` et `$after` (métrique croissante,
     * jamais reset) — Tampons/Achats uniquement (voir `grantStampOrPoints`) :
     * - 1 seul palier configuré : répété à chaque multiple entier franchi
     *   (ex. tous les 10 tampons).
     * - 2+ paliers : chacun ne peut être franchi qu'une fois dans la vie de
     *   la carte (seuils strictement croissants), plafonné au dernier.
     *
     * Le cashback utilise `cashbackTiersToUnlock()` à la place (métrique pas
     * forcément croissante en base `solde`, before/after n'y suffit pas).
     *
     * @param  array  $tiers  Depuis `LoyaltyTierService::tiers()`.
     * @return array Sous-ensemble de `$tiers` (avec doublons possibles si mono-palier).
     */
    private function crossedTiers(array $tiers, float $before, float $after): array
    {
        if (count($tiers) === 0) {
            return [];
        }

        if (count($tiers) === 1) {
            $goal = $tiers[0]['goal'];
            $crossedBefore = intdiv((int) $before, $goal);
            $crossedAfter = intdiv((int) $after, $goal);

            return array_fill(0, max(0, $crossedAfter - $crossedBefore), $tiers[0]);
        }

        return array_values(array_filter(
            $tiers,
            fn ($tier) => $tier['goal'] > $before && $tier['goal'] <= $after,
        ));
    }

    /**
     * Paliers cashback à débloquer côté marchand pour ce crédit — jamais
     * re-débloqués une fois servis, même si la métrique redescend puis
     * remonte au-dessus d'un seuil déjà franchi (base `solde`, voir
     * `LoyaltyTierService::lifetimeMetric`). Contrairement à `crossedTiers`,
     * ne s'appuie pas sur un intervalle before/after (la métrique cashback
     * n'est pas forcément croissante) : la seule source de vérité est « ce
     * palier a-t-il déjà produit une récompense pour cette carte ? ». Un
     * palier sans récompense configurée n'a jamais de `LoyaltyReward` à
     * vérifier — le re-détecter à chaque appel ne crée rien, donc sans
     * risque de doublon (voir l'appelant, qui saute la création si le texte
     * de récompense est vide). S'applique aussi bien à 1 palier configuré
     * qu'à plusieurs : le cashback n'a pas de comportement "cycle répété".
     *
     * @param  array  $tiers  Depuis `LoyaltyTierService::tiers()`.
     */
    private function cashbackTiersToUnlock(LoyaltyCard $loyaltyCard, array $tiers, float $metricAfter): array
    {
        if ($tiers === []) {
            return [];
        }

        $alreadyUnlockedTierIds = LoyaltyReward::where('loyalty_card_id', $loyaltyCard->id)
            ->whereNotNull('program_tier_id')
            ->pluck('program_tier_id')
            ->all();

        return array_values(array_filter(
            $tiers,
            fn ($tier) => $tier['goal'] <= $metricAfter && ! in_array($tier['id'], $alreadyUnlockedTierIds, true),
        ));
    }

    /**
     * POST /api/merchant/clients/{loyaltyCard}/redeem-cashback
     *
     * Utilisation du solde cashback comme réduction sur un achat en cours —
     * plafonnée au solde et, si configuré, impossible tant que le solde n'a
     * pas atteint le seuil minimum (`cashback_redeem_threshold_fcfa`).
     */
    public function redeemCashback(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $restaurant = $this->authorizeCard($request, $loyaltyCard);
        $program = $restaurant->loyaltyProgram;

        if (! $program || $program->type !== 'cashback') {
            return response()->json([
                'message' => 'Ce programme ne gère pas de cashback.',
            ], 422);
        }

        $request->validate([
            'amount_fcfa' => ['required', 'numeric', 'min:1'],
            'redeem_amount_fcfa' => ['required', 'numeric', 'min:1'],
        ], [
            'amount_fcfa.required' => 'Le montant de l\'achat est requis.',
            'redeem_amount_fcfa.required' => 'Le montant de cashback à utiliser est requis.',
        ]);

        $amountFcfa = (float) $request->input('amount_fcfa');
        $redeemAmount = (float) $request->input('redeem_amount_fcfa');

        // Indépendant du seuil configurable (`cashback_redeem_threshold_fcfa`,
        // optionnel) : cette règle s'applique toujours, même sans seuil
        // défini — le cashback utilisé ne réduit jamais l'achat sous zéro.
        if ($redeemAmount > $amountFcfa) {
            return response()->json([
                'message' => 'Le cashback utilisé ne peut pas dépasser le montant de l\'achat.',
            ], 422);
        }

        $threshold = $program->config['cashback_redeem_threshold_fcfa'] ?? null;
        if ($threshold !== null && $loyaltyCard->cashback_available_fcfa < (float) $threshold) {
            return response()->json([
                'message' => "Seuil non atteint : le solde doit atteindre {$threshold} FCFA avant utilisation (solde actuel : {$loyaltyCard->cashback_available_fcfa} FCFA).",
            ], 422);
        }

        $staffUserId = CurrentActor::resolve($request)->staffUser?->id;

        // Le verrou est acquis AVANT toute lecture du solde : vérifier le
        // solde avant la zone protégée laisserait deux requêtes simultanées
        // valider contre le même montant et débiter deux fois (TOCTOU).
        $lock = Cache::lock("redeem-cashback:{$loyaltyCard->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Validation déjà en cours pour cette carte, réessayez dans un instant.',
            ], 409);
        }

        try {
            DB::transaction(function () use ($loyaltyCard, $redeemAmount, $amountFcfa, $threshold, $staffUserId) {
                // Rechargement de la carte sous `LockForUpdate` : c'est ce
                // solde frais — pas celui lu hors verrou — qui est comparé.
                $card = LoyaltyCard::query()
                    ->whereKey($loyaltyCard->id)
                    ->lockForUpdate()
                    ->first();

                if ($card === null || $redeemAmount > $card->cashback_available_fcfa) {
                    throw ValidationException::withMessages([
                        'redeem_amount_fcfa' => 'Solde cashback insuffisant.',
                    ]);
                }

                if ($threshold !== null && $card->cashback_available_fcfa < (float) $threshold) {
                    throw ValidationException::withMessages([
                        'redeem_amount_fcfa' => "Seuil non atteint : le solde doit atteindre {$threshold} FCFA avant utilisation.",
                    ]);
                }

                $card->update([
                    'cashback_balance_fcfa' => $card->cashback_balance_fcfa - $redeemAmount,
                    'last_activity_at' => now(),
                ]);

                DB::table('loyalty_transactions')->insert([
                    'loyalty_card_id' => $loyaltyCard->id,
                    'type' => 'cashback_redeem',
                    'value' => $redeemAmount,
                    'montant_commande_fcfa' => $amountFcfa,
                    'validation_method' => 'merchant_app',
                    'status' => 'valid',
                    'staff_user_id' => $staffUserId,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            });
        } finally {
            $lock->release();
        }

        $freshCard = $loyaltyCard->fresh()->load(['client.deviceTokens']);
        $freshCard->setRelation('loyaltyProgram', $program);
        LoyaltyCardUpdated::dispatch($freshCard);

        $restaurantCtx = $this->notificationRestaurantContext($restaurant, $program);

        $this->notifications->send(
            $freshCard->client,
            'cashback_redeemed',
            "{$restaurant->name} • Cashback utilisé",
            number_format($redeemAmount, 0, ',', ' ')." FCFA utilisés.",
            array_merge($restaurantCtx, ['card_id' => $freshCard->id, 'value' => $redeemAmount]),
        );

        return response()->json([
            'message' => 'Cashback utilisé.',
            'client' => $this->cardData($freshCard),
        ]);
    }

    /**
     * DELETE /api/merchant/clients/{loyaltyCard}/cashback
     *
     * Retire le dernier crédit de cashback accordé sur cette carte (erreur
     * de saisie, scan en double non intercepté...). Restaure le solde à sa
     * valeur exacte d'avant ce gain (voir `meta.before` posé par
     * `grantCashback`) et annule les récompenses de palier qu'il avait
     * débloquées — refusé si l'une d'elles a déjà été utilisée par le
     * client, pour ne jamais lui reprendre un avantage déjà consommé.
     *
     * Symétrique de `removeStamp` : append-only (nouvelle ligne
     * `cashback_reversal` de valeur négative, `meta.reverses_transaction_id`),
     * verrou Redis + relecture sous `lockForUpdate`.
     */
    public function removeCashback(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $restaurant = $this->authorizeCard($request, $loyaltyCard);
        $program = $restaurant->loyaltyProgram;

        if (! $program || $program->type !== 'cashback') {
            return response()->json([
                'message' => 'Ce programme ne gère pas de cashback.',
            ], 422);
        }

        $lock = Cache::lock("remove-cashback:{$loyaltyCard->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Retrait déjà en cours pour cette carte, réessayez dans un instant.',
            ], 409);
        }

        try {
            $lastEarn = DB::table('loyalty_transactions')
                ->where('loyalty_card_id', $loyaltyCard->id)
                ->where('type', 'cashback_earn')
                ->where('status', 'valid')
                ->orderByDesc('id')
                ->first();

            if (! $lastEarn) {
                return response()->json(['message' => 'Aucun crédit de cashback à retirer.'], 422);
            }

            $meta = $lastEarn->meta ? json_decode((string) $lastEarn->meta, true) : null;
            if (! is_array($meta) || ! array_key_exists('before', $meta)) {
                return response()->json([
                    'message' => 'Ce crédit de cashback a été enregistré avant la mise à jour du système et ne peut pas être retiré automatiquement.',
                ], 422);
            }

            $staffUserId = CurrentActor::resolve($request)->staffUser?->id;

            // Récompenses de palier débloquées par ce crédit (liées par la
            // transaction d'origine) — à annuler si aucune n'est utilisée.
            $rewards = LoyaltyReward::where('loyalty_transaction_id', $lastEarn->id)->get();

            if ($rewards->contains(fn ($r) => $r->status === 'used')) {
                return response()->json([
                    'message' => 'Impossible de retirer ce crédit : une récompense qu\'il a débloquée a déjà été utilisée.',
                ], 422);
            }

            DB::transaction(function () use ($loyaltyCard, $lastEarn, $meta, $staffUserId, $rewards) {
                $rewards = LoyaltyReward::where('loyalty_transaction_id', $lastEarn->id)
                    ->lockForUpdate()
                    ->get();

                abort_if(
                    $rewards->contains(fn ($r) => $r->status === 'used'),
                    422,
                    'Impossible de retirer ce crédit : une récompense qu\'il a débloquée a déjà été utilisée.',
                );

                $loyaltyCard->update([
                    'cashback_balance_fcfa' => $meta['before'],
                    'last_activity_at' => now(),
                ]);

                foreach ($rewards as $reward) {
                    $reward->update([
                        'status' => 'canceled',
                        'canceled_at' => now(),
                        'cancel_reason' => 'Crédit cashback retiré par le marchand',
                        'canceled_by_staff_user_id' => $staffUserId,
                    ]);
                }

                // Append-only : nouvelle ligne inverse plutôt que mutation
                // de la ligne d'origine. Valeur négative = miroir exact du
                // gain ; `reverses_transaction_id` permet de retrouver la
                // paire gain/retrait dans l'audit.
                DB::table('loyalty_transactions')->insert([
                    'loyalty_card_id' => $loyaltyCard->id,
                    'type' => 'cashback_reversal',
                    'value' => -abs((float) $lastEarn->value),
                    'montant_commande_fcfa' => $lastEarn->montant_commande_fcfa,
                    'validation_method' => 'merchant_app',
                    'status' => 'valid',
                    'staff_user_id' => $staffUserId,
                    'meta' => json_encode(['reverses_transaction_id' => $lastEarn->id]),
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            });

            $freshCard = $loyaltyCard->fresh()->load(['client', 'loyaltyProgram']);
            LoyaltyCardUpdated::dispatch($freshCard);

            foreach ($rewards as $reward) {
                LoyaltyRewardUpdated::dispatch($reward->fresh()->load('loyaltyCard.client'));
            }

            $this->notifications->send(
                $freshCard->client,
                'cashback_removed',
                "{$restaurant->name} • Cashback retiré",
                number_format(abs((float) $lastEarn->value), 0, ',', ' ')." FCFA de cashback retirés.",
                ['card_id' => $freshCard->id, 'value' => abs((float) $lastEarn->value)],
            );

            return response()->json([
                'message' => 'Cashback retiré.',
                'client' => $this->cardData($freshCard),
            ]);
        } finally {
            $lock->release();
        }
    }

    /**
     * GET /api/merchant/clients/{loyaltyCard}/history
     *
     * Historique consultable par l'admin ET l'opérateur (contrairement à
     * `/merchant/clients` en liste, réservé admin) — voir spec équipe.
     */
    public function clientHistory(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        $this->authorizeCard($request, $loyaltyCard);

        $perPage = min((int) $request->query('per_page', 15), 100);

        $paginated = DB::table('loyalty_transactions')
            ->leftJoin('staff_users', 'staff_users.id', '=', 'loyalty_transactions.staff_user_id')
            ->where('loyalty_transactions.loyalty_card_id', $loyaltyCard->id)
            // `stamp_reversal` : le retrait d'un tampon est une opération
            // à part entière de l'historique anti-fraude — il doit être
            // visible, pas masqué par la mutation silencieuse du gain.
            ->whereIn('loyalty_transactions.type', ['stamp', 'stamp_reversal', 'cashback_earn', 'cashback_redeem'])
            ->where('loyalty_transactions.status', 'valid')
            ->orderByDesc('loyalty_transactions.created_at')
            ->orderByDesc('loyalty_transactions.id')
            ->paginate($perPage, [
                'loyalty_transactions.type',
                'loyalty_transactions.value',
                'loyalty_transactions.montant_commande_fcfa',
                'loyalty_transactions.created_at',
                'loyalty_transactions.is_suspicious',
                'loyalty_transactions.suspicious_reason',
                'staff_users.name as staff_name',
                'staff_users.role as staff_role',
            ]);

        $numeric = function ($value) {
            if ($value === null) {
                return null;
            }
            $float = (float) $value;

            return floor($float) == $float ? (int) $float : $float;
        };

        $history = collect($paginated->items())->map(fn ($row) => [
            'type' => $row->type,
            'value' => $numeric($row->value),
            'montant_commande_fcfa' => $numeric($row->montant_commande_fcfa),
            'created_at' => $row->created_at,
            'is_suspicious' => (bool) $row->is_suspicious,
            'suspicious_reason' => $row->suspicious_reason,
            'staff_name' => $row->staff_name,
            'staff_role' => $row->staff_role,
        ]);

        return response()->json([
            'history' => $history,
            'meta' => [
                'current_page' => $paginated->currentPage(),
                'last_page' => $paginated->lastPage(),
                'total' => $paginated->total(),
            ],
        ]);
    }

    private function grantStampOrPoints(
        Request $request,
        Restaurant $restaurant,
        LoyaltyCard $loyaltyCard,
        LoyaltyProgram $program,
    ): JsonResponse {
        $isSpendMode = $program->type === 'spend';
        $amountFcfa = null;
        $earned = 1;

        if ($isSpendMode) {
            $request->validate([
                'amount_fcfa' => ['required', 'numeric', 'min:1'],
            ], [
                'amount_fcfa.required' => 'Le montant de l\'achat est requis pour ce programme.',
            ]);

            $amountFcfa = (float) $request->input('amount_fcfa');
            $rate = (int) ($program->config['fcfa_per_point'] ?? self::DEFAULT_FCFA_PER_POINT);
            $earned = intdiv((int) $amountFcfa, $rate);

            if ($earned < 1) {
                return response()->json([
                    'message' => "Montant insuffisant : il faut au moins {$rate} FCFA pour gagner un point.",
                ], 422);
            }
        }

        $idempotencyKey = $request->input('idempotency_key');
        if ($idempotencyKey) {
            $existing = DB::table('loyalty_transactions')
                ->where('loyalty_card_id', $loyaltyCard->id)
                ->where('meta->idempotency_key', (string) $idempotencyKey)
                ->first();
            if ($existing) {
                return response()->json([
                    'message' => 'Transaction déjà traitée.',
                    'client' => $this->cardData($loyaltyCard->fresh()->load(['client', 'loyaltyProgram'])),
                    'points_earned' => (int) $existing->value,
                    'reward_unlocked' => false,
                ]);
            }
        }

        $this->fraudDetectionService->validateAndThrowIfSuspicious(
            $loyaltyCard,
            $program,
            $amountFcfa,
            $earned,
            'stamp',
            $restaurant
        );

        $tierService = app(LoyaltyTierService::class);
        $tiers = $tierService->tiers($program);
        $loops = (bool) $program->loops;
        $cycleGoal = count($tiers) > 0 ? $tiers[count($tiers) - 1]['goal'] : null;

        if ($loyaltyCard->completed_at !== null) {
            return response()->json([
                'message' => 'Ce programme est terminé pour cette carte : aucune nouvelle progression n\'est possible.',
            ], 422);
        }

        $staffUserId = CurrentActor::resolve($request)->staffUser?->id;
        $restaurantId = $restaurant->id;
        $createdRewardIds = [];
        $unlockedTiers = [];
        $cardCompleted = false;
        $cyclesCompleted = 0;
        $rewardUnlocked = false;

        DB::transaction(function () use (
            $loyaltyCard, $program, $tiers, $loops, $cycleGoal,
            $earned, $amountFcfa, $restaurantId, $staffUserId, $idempotencyKey,
            &$createdRewardIds, &$unlockedTiers, &$cardCompleted, &$cyclesCompleted, &$rewardUnlocked,
        ) {
            $card = LoyaltyCard::query()
                ->whereKey($loyaltyCard->id)
                ->lockForUpdate()
                ->first();

            if ($card->completed_at !== null) {
                abort(422, 'Ce programme est terminé pour cette carte : aucune nouvelle progression n\'est possible.');
            }

            $progress = $card->progress ?? [];
            $before = (int) ($progress['stamps_current'] ?? 0);
            $fullCyclesCompleted = 0;
            $cardCompleted = false;
            $current = $before + $earned;

            if ($cycleGoal !== null) {
                if ($loops) {
                    // Boucle : consomme le cycle courant puis wrap à 0 — un
                    // gros gain peut franchir plusieurs cycles d'un coup.
                    $cursor = $before;
                    $target = $before + $earned;
                    while ($target >= $cycleGoal) {
                        $unlockedTiers = array_merge($unlockedTiers, $this->crossedTiers($tiers, $cursor, $cycleGoal));
                        $fullCyclesCompleted++;
                        $target -= $cycleGoal;
                        $cursor = 0;
                    }
                    $unlockedTiers = array_merge($unlockedTiers, $this->crossedTiers($tiers, $cursor, $target));
                    $current = $target;
                } else {
                    // Cycle unique : plafonné au dernier palier, la carte se
                    // termine dès qu'il est atteint.
                    $rawTarget = $before + $earned;
                    $current = min($rawTarget, $cycleGoal);
                    $unlockedTiers = $this->crossedTiers($tiers, $before, $current);
                    if ($rawTarget >= $cycleGoal) {
                        $cardCompleted = true;
                        $fullCyclesCompleted = 1;
                    }
                }
            }

            $cyclesCompleted = count($unlockedTiers);
            $rewardUnlocked = $cyclesCompleted > 0;

            // Niveau max historique — uniquement pour le multi-palier (le
            // mono-palier n'a pas de notion de "niveau", voir LoyaltyTierService)
            // — jamais rétrogradé, indépendant d'un futur reset de cycle.
            $maxLevelUpdate = [];
            if (count($tiers) > 1 && $unlockedTiers !== []) {
                $best = collect($unlockedTiers)->sortByDesc('order')->first();
                if ($best !== null && (int) $card->max_level_order < (int) $best['order']) {
                    $maxLevelUpdate = [
                        'max_level_name' => $best['level_name'],
                        'max_level_order' => $best['order'],
                        'max_level_reached_at' => now(),
                    ];
                }
            }

            $card->update(array_merge(
                [
                    'progress' => array_merge($progress, ['stamps_current' => $current]),
                    'status' => $rewardUnlocked ? 'reward_available' : 'active',
                    'last_activity_at' => now(),
                    // Compteur à vie de cycles terminés — sert au filtrage
                    // marchand ; décrémenté par removeStamp via meta.cycles.
                    'cycles_completed' => $card->cycles_completed + $fullCyclesCompleted,
                ],
                $cardCompleted ? ['completed_at' => now()] : [],
                $maxLevelUpdate,
            ));

            // `meta.before`/`meta.after` capture le `stamps_current` juste
            // avant/après ce gain — c'est ce qui permet à `removeStamp` de
            // restaurer l'état exact sans avoir à rejouer la logique de
            // cycle/boucle en sens inverse. `meta.cycles` journalise les
            // cycles franchis par CE gain : removeStamp annulera exactement
            // autant de lignes `cycle_completed` et décrémentera le compteur.
            $stampMeta = ['before' => $before, 'after' => $current, 'cycles' => $fullCyclesCompleted];
            if ($idempotencyKey) {
                $stampMeta['idempotency_key'] = $idempotencyKey;
            }

            $stampTransactionId = DB::table('loyalty_transactions')->insertGetId([
                'loyalty_card_id' => $card->id,
                'type' => 'stamp',
                'value' => $earned,
                'montant_commande_fcfa' => $amountFcfa,
                'validation_method' => 'merchant_app',
                'status' => 'valid',
                'staff_user_id' => $staffUserId,
                'meta' => json_encode($stampMeta),
                'created_at' => now(),
                'updated_at' => now(),
            ]);

            // Si cette opération est la toute première du filleul sur cette
            // carte et qu'un parrainage est en attente, la valide et
            // débloque la récompense du parrain — voir `ReferralService`.
            $this->referralService->validateFirstOperation($card);

            // Signal historique de fin de cycle — vaut aussi bien pour un
            // mono-palier (boucle) que pour un multi-palier (boucle ou
            // dernier cycle unique) désormais.
            for ($i = 0; $i < $fullCyclesCompleted; $i++) {
                DB::table('loyalty_transactions')->insert([
                    'loyalty_card_id' => $card->id,
                    'type' => 'cycle_completed',
                    'value' => $cycleGoal,
                    'validation_method' => 'merchant_app',
                    'status' => 'valid',
                    'staff_user_id' => $staffUserId, // même traçabilité opérateur que les autres insertions
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);
            }

            foreach ($unlockedTiers as $tier) {
                $reward = LoyaltyReward::create([
                    'loyalty_card_id' => $card->id,
                    'loyalty_transaction_id' => $stampTransactionId,
                    'restaurant_id' => $restaurantId,
                    'program_tier_id' => $tier['id'],
                    'title' => $tier['reward_description'],
                    'unlocked_at' => now(),
                    'expires_at' => $tier['validity_days'] ? now()->addDays((int) $tier['validity_days']) : null,
                ]);
                $createdRewardIds[] = $reward->id;
            }
        });

        $freshCard = $loyaltyCard->fresh()->load(['client.deviceTokens']);
        $freshCard->setRelation('loyaltyProgram', $program);

        // Diffusion Reverb : le wallet client se met à jour en direct, sans
        // pull-to-refresh (voir routes/channels.php, canal `loyalty.{clientId}`
        // déjà autorisé).
        LoyaltyCardUpdated::dispatch($freshCard);

        $restaurantCtx = $this->notificationRestaurantContext($restaurant, $program);
        $isSpendMode = $program->type === 'spend';
        if ($isSpendMode) {
            $this->notifications->send(
                $freshCard->client,
                'points_added',
                "{$restaurant->name} • Points ajoutés",
                "+{$earned} point(s) ajoutés sur votre carte.",
                array_merge($restaurantCtx, ['card_id' => $freshCard->id, 'value' => $earned]),
            );
        } else {
            $this->notifications->send(
                $freshCard->client,
                'stamp_added',
                "{$restaurant->name} • Tampon ajouté",
                "+1 tampon ajouté sur votre carte.",
                array_merge($restaurantCtx, ['card_id' => $freshCard->id, 'value' => 1]),
            );
        }

        // Une récompense fraîchement débloquée doit apparaître dans l'écran
        // "Mes récompenses" du client sans qu'il n'ait à tirer pour rafraîchir.
        if ($createdRewardIds !== []) {
            $rewards = LoyaltyReward::with('programTier.loyaltyProgram')
                ->whereIn('id', $createdRewardIds)
                ->get();
            foreach ($rewards as $reward) {
                $reward->setRelation('loyaltyCard', $freshCard);
                LoyaltyRewardUpdated::dispatch($reward);
                $this->notifications->send(
                    $freshCard->client,
                    'reward_unlocked',
                    "{$restaurant->name} • Récompense débloquée 🎁",
                    "Récompense débloquée : {$reward->title}",
                    array_merge($restaurantCtx, ['reward_id' => $reward->id]),
                );
            }
        }

        $message = match (true) {
            $cardCompleted && $cyclesCompleted > 0 => 'Dernier palier atteint : programme terminé pour cette carte !',
            $cyclesCompleted > 1 => "{$cyclesCompleted} récompenses débloquées !",
            $cyclesCompleted === 1 => 'Récompense débloquée !',
            default => $isSpendMode ? "{$earned} point(s) accordé(s)." : 'Tampon accordé.',
        };

        return response()->json([
            'message' => $message,
            'reward_unlocked' => $rewardUnlocked,
            'rewards_unlocked_count' => $cyclesCompleted,
            'points_earned' => $earned,
            'program_completed' => $cardCompleted,
            'client' => $this->cardData($freshCard),
        ]);
    }

    /**
     * GET /api/merchant/rewards/lookup?token=
     *
     * Résout le QR unique scanné depuis l'app client (préfixe `MIVAFID-REWARD:`
     * reconnu côté Flutter avant l'appel — ce endpoint ne reçoit que le jeton).
     */
    public function lookupReward(Request $request): JsonResponse
    {
        $request->validate(['token' => ['required', 'string']]);
        $restaurant = $this->restaurant($request);

        $reward = LoyaltyReward::query()
            ->with('loyaltyCard.client')
            ->where('restaurant_id', $restaurant->id)
            ->where('redeem_token', trim($request->query('token')))
            ->first();

        if (! $reward) {
            return response()->json([
                'message' => 'Aucune récompense de votre commerce ne correspond à ce code.',
            ], 404);
        }

        return response()->json(['reward' => $this->rewardData($reward, withToken: true)]);
    }

    /**
     * POST /api/merchant/rewards/{loyaltyReward}/redeem
     */
    public function redeemReward(Request $request, LoyaltyReward $loyaltyReward): JsonResponse
    {
        $restaurant = $this->restaurant($request);
        abort_if($loyaltyReward->restaurant_id !== $restaurant->id, 403, 'Cette récompense ne concerne pas votre commerce.');

        $request->validate(['token' => ['required', 'string']]);

        if (! hash_equals((string) $loyaltyReward->redeem_token, (string) $request->input('token'))) {
            return response()->json([
                'message' => 'Code de récompense invalide.',
            ], 422);
        }

        $lock = Cache::lock("redeem-reward:{$loyaltyReward->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Validation déjà en cours pour cette récompense, réessayez dans un instant.',
            ], 409);
        }

        try {
            $usedByStaffUserId = CurrentActor::resolve($request)->staffUser?->id;

            // Re-lecture verrouillée dans une transaction : symétrique du
            // `lockForUpdate` de `removeStamp` sur la même ligne. Sans ça, un
            // retrait de tampon concurrent pourrait committer sa propre
            // annulation entre notre `isRedeemable()` (lu avant le verrou) et
            // ce `update()`, et cette validation écraserait le `canceled`
            // fraîchement posé pour remettre `used` — la récompense
            // paraîtrait consommée alors qu'elle vient d'être retirée.
            DB::transaction(function () use ($loyaltyReward, $usedByStaffUserId) {
                $reward = LoyaltyReward::whereKey($loyaltyReward->id)->lockForUpdate()->first();

                abort_if(! $reward->isRedeemable(), 422, $reward->status !== 'available'
                    ? 'Cette récompense a déjà été utilisée ou annulée.'
                    : 'Cette récompense a expiré.');

                $reward->update([
                    'status' => 'used',
                    'used_at' => now(),
                    'used_by_staff_user_id' => $usedByStaffUserId,
                ]);
            });
        } finally {
            $lock->release();
        }

        $freshReward = $loyaltyReward->fresh()->load(['loyaltyCard.client', 'programTier.loyaltyProgram']);
        LoyaltyRewardUpdated::dispatch($freshReward);

        return response()->json([
            'message' => 'Récompense validée.',
            'reward' => $this->rewardData($freshReward),
        ]);
    }

    /**
     * POST /api/merchant/rewards/{loyaltyReward}/cancel
     */
    public function cancelReward(Request $request, LoyaltyReward $loyaltyReward): JsonResponse
    {
        $restaurant = $this->restaurant($request);
        abort_if($loyaltyReward->restaurant_id !== $restaurant->id, 403, 'Cette récompense ne concerne pas votre commerce.');

        $request->validate(['reason' => ['nullable', 'string', 'max:255']]);

        $lock = Cache::lock("cancel-reward:{$loyaltyReward->id}", 5);
        if (! $lock->get()) {
            return response()->json([
                'message' => 'Annulation déjà en cours pour cette récompense, réessayez dans un instant.',
            ], 409);
        }

        try {
            // Relecture sous verrou : une validation concurrente peut avoir
            // changé le statut entre le binding de route et l'acquisition.
            if ($loyaltyReward->refresh()->status !== 'available') {
                return response()->json([
                    'message' => 'Seule une récompense encore disponible peut être annulée.',
                ], 422);
            }

            $loyaltyReward->update([
                'status' => 'canceled',
                'canceled_at' => now(),
                'cancel_reason' => $request->input('reason'),
                'canceled_by_staff_user_id' => CurrentActor::resolve($request)->staffUser?->id,
            ]);
        } finally {
            $lock->release();
        }

        $freshReward = $loyaltyReward->fresh()->load(['loyaltyCard.client', 'programTier.loyaltyProgram']);
        LoyaltyRewardUpdated::dispatch($freshReward);

        return response()->json([
            'message' => 'Récompense annulée.',
            'reward' => $this->rewardData($freshReward),
        ]);
    }

    /**
     * GET /api/merchant/stats
     */
    public function stats(Request $request): JsonResponse
    {
        $restaurant = $this->restaurant($request);

        $startOfMonth = now()->startOfMonth();
        $endOfMonth = now()->endOfMonth();
        $startOfWeek = now()->startOfWeek();
        $todayStart = now()->startOfDay();
        $todayEnd = now()->endOfDay();
        $w1End = $startOfMonth->copy()->addDays(6)->endOfDay();
        $w2Start = $startOfMonth->copy()->addDays(7)->startOfDay();
        $w2End = $startOfMonth->copy()->addDays(13)->endOfDay();
        $w3Start = $startOfMonth->copy()->addDays(14)->startOfDay();
        $w3End = $startOfMonth->copy()->addDays(20)->endOfDay();
        $w4Start = $startOfMonth->copy()->addDays(21)->startOfDay();
        $minWindowStart = $startOfWeek->lt($startOfMonth) ? $startOfWeek : $startOfMonth;

        // 1. Agrégat unique sur `loyalty_cards` (total, récompenses actives, nouveaux clients).
        $cardsAgg = DB::table('loyalty_cards')
            ->where('restaurant_id', $restaurant->id)
            ->selectRaw(
                "COUNT(*) as total_clients,
                 COALESCE(SUM(CASE WHEN status = 'reward_available' THEN 1 ELSE 0 END), 0) as active_rewards,
                 COALESCE(SUM(CASE WHEN created_at >= ? THEN 1 ELSE 0 END), 0) as new_clients_week,
                 COALESCE(SUM(CASE WHEN created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as new_clients_month",
                [$startOfWeek, $startOfMonth, $endOfMonth]
            )
            ->first();

        // 2. Agrégat unique sur `loyalty_transactions` via JOIN `loyalty_cards`
        // (évite `pluck('id')` + `WHERE IN` géant et regroupe tampons + QR).
        $txAgg = DB::table('loyalty_transactions as lt')
            ->join('loyalty_cards as lc', 'lc.id', '=', 'lt.loyalty_card_id')
            ->where('lc.restaurant_id', $restaurant->id)
            ->whereIn('lt.type', ['stamp', 'stamp_reversal', 'cashback_earn'])
            ->where('lt.status', 'valid')
            ->where('lt.created_at', '>=', $minWindowStart)
            ->selectRaw(
                "COALESCE(SUM(CASE WHEN lt.type IN ('stamp', 'stamp_reversal') AND lt.created_at BETWEEN ? AND ? THEN (CASE WHEN lt.type = 'stamp' THEN 1 ELSE -1 END) ELSE 0 END), 0) as stamps_today,
                 COALESCE(SUM(CASE WHEN lt.type IN ('stamp', 'stamp_reversal') AND lt.created_at BETWEEN ? AND ? THEN (CASE WHEN lt.type = 'stamp' THEN 1 ELSE -1 END) ELSE 0 END), 0) as stamps_month,
                 COALESCE(SUM(CASE WHEN lt.type = 'stamp' AND lt.created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as w1,
                 COALESCE(SUM(CASE WHEN lt.type = 'stamp' AND lt.created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as w2,
                 COALESCE(SUM(CASE WHEN lt.type = 'stamp' AND lt.created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as w3,
                 COALESCE(SUM(CASE WHEN lt.type = 'stamp' AND lt.created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as w4,
                 COALESCE(SUM(CASE WHEN lt.type IN ('stamp', 'cashback_earn') AND lt.created_at >= ? THEN 1 ELSE 0 END), 0) as qr_validations_week,
                 COALESCE(SUM(CASE WHEN lt.type IN ('stamp', 'cashback_earn') AND lt.created_at BETWEEN ? AND ? THEN 1 ELSE 0 END), 0) as qr_validations_month",
                [
                    $todayStart, $todayEnd,
                    $startOfMonth, $endOfMonth,
                    $startOfMonth, $w1End,
                    $w2Start, $w2End,
                    $w3Start, $w3End,
                    $w4Start, $endOfMonth,
                    $startOfWeek,
                    $startOfMonth, $endOfMonth,
                ]
            )
            ->first();

        $stampsToday = max(0, (int) ($txAgg->stamps_today ?? 0));
        $stampsThisMonth = max(0, (int) ($txAgg->stamps_month ?? 0));
        $weeklyActivity = [
            (int) ($txAgg->w1 ?? 0),
            (int) ($txAgg->w2 ?? 0),
            (int) ($txAgg->w3 ?? 0),
            (int) ($txAgg->w4 ?? 0),
        ];

        $recent = LoyaltyCard::query()
            ->with('client')
            ->where('restaurant_id', $restaurant->id)
            ->whereNotNull('last_activity_at')
            ->orderByDesc('last_activity_at')
            ->limit(10)
            ->get()
            ->map(fn (LoyaltyCard $card) => [
                'client_name' => $this->clientName($card),
                'action' => $this->activityLabel($card),
                'at' => $card->last_activity_at?->toIso8601String(),
            ])
            ->all();

        $program = $restaurant->loyaltyProgram;
        $programType = $program?->type ?? 'stamps';

        $pointsDistribution = [];
        $cashbackDistribution = [];
        $cashbackTotalFcfa = 0;

        if (in_array($programType, ['points', 'spend'], true)) {
            $goals = $program?->tiers
                ->pluck('goal')
                ->filter()
                ->sort()
                ->values()
                ->map(fn ($g) => (int) $g)
                ->all();
            if ($goals === []) {
                $goals = [(int) ($program?->config['goal'] ?? 10)];
            }
            $progressValues = LoyaltyCard::where('restaurant_id', $restaurant->id)
                ->select('progress')
                ->get()
                ->map(fn (LoyaltyCard $c) => (int) ($c->progress['stamps_current'] ?? 0))
                ->all();
            $pointsDistribution = $this->bucketByThresholds($progressValues, $goals);
        } elseif ($programType === 'cashback') {
            $balances = DB::table('loyalty_cards')
                ->where('restaurant_id', $restaurant->id)
                ->pluck('cashback_balance_fcfa')
                ->map(fn ($v) => (int) $v)
                ->all();
            $cashbackTotalFcfa = array_sum($balances);
            $cashbackDistribution = $this->bucketByCashbackBrackets($balances);
        }

        $qrNewClientsWeek = (int) ($cardsAgg->new_clients_week ?? 0);
        $qrNewClientsMonth = (int) ($cardsAgg->new_clients_month ?? 0);
        $qrValidationsWeek = (int) ($txAgg->qr_validations_week ?? 0);
        $qrValidationsMonth = (int) ($txAgg->qr_validations_month ?? 0);

        return response()->json([
            'total_clients' => (int) ($cardsAgg->total_clients ?? 0),
            'stamps_today' => $stampsToday,
            'stamps_this_month' => $stampsThisMonth,
            'qr_week_count' => $qrValidationsWeek + $qrNewClientsWeek,
            'qr_month_count' => $qrValidationsMonth + $qrNewClientsMonth,
            'qr_new_clients_count' => $qrNewClientsWeek,
            'weekly_activity' => $weeklyActivity,
            'active_rewards' => (int) ($cardsAgg->active_rewards ?? 0),
            'program_type' => $programType,
            'cashback_total_fcfa' => $cashbackTotalFcfa,
            'points_distribution' => $pointsDistribution,
            'cashback_distribution' => $cashbackDistribution,
            'recent_activity' => $recent,
        ]);
    }

    /**
     * Répartit une liste de valeurs entières en tranches délimitées par des
     * seuils croissants (ex. paliers de points d'un programme Achats).
     *
     * @param  int[]  $values
     * @param  int[]  $thresholds  Seuils strictement croissants.
     * @return array{label: string, count: int}[]
     */
    private function bucketByThresholds(array $values, array $thresholds): array
    {
        if ($thresholds === []) {
            return [];
        }

        sort($thresholds);
        $buckets = [];
        $prev = 0;
        foreach ($thresholds as $i => $t) {
            $t = (int) $t;
            $label = $i === 0
                ? '0 - '.($t - 1)
                : "{$prev} - ".($t - 1);
            $buckets[] = ['label' => $label, 'count' => 0, 'min' => $i === 0 ? 0 : $prev, 'max' => $t - 1];
            $prev = $t;
        }
        $buckets[] = ['label' => "{$prev} et plus", 'count' => 0, 'min' => $prev, 'max' => PHP_INT_MAX];

        foreach ($values as $v) {
            foreach ($buckets as &$b) {
                if ($v >= $b['min'] && $v <= $b['max']) {
                    $b['count']++;
                    break;
                }
            }
        }
        unset($b);

        // Retire les tranches vides pour un affichage propre, mais garde
        // l'ordre croissant.
        return array_values(array_filter($buckets, fn ($b) => $b['count'] > 0));
    }

    /**
     * Répartit les soldes cashback en tranches FCFA fixes, avec le total de
     * la cagnotte par tranche — pour le dashboard mode Cashback.
     *
     * @param  int[]  $balances
     * @return array{label: string, count: int, total_fcfa: int}[]
     */
    private function bucketByCashbackBrackets(array $balances): array
    {
        $brackets = [
            ['label' => '0 FCFA', 'min' => 0, 'max' => 0],
            ['label' => '1 - 999', 'min' => 1, 'max' => 999],
            ['label' => '1 000 - 4 999', 'min' => 1000, 'max' => 4999],
            ['label' => '5 000 - 14 999', 'min' => 5000, 'max' => 14999],
            ['label' => '15 000 et plus', 'min' => 15000, 'max' => PHP_INT_MAX],
        ];

        $result = [];
        foreach ($brackets as $b) {
            $in = array_filter($balances, fn ($v) => $v >= $b['min'] && $v <= $b['max']);
            if (count($in) > 0) {
                $result[] = [
                    'label' => $b['label'],
                    'count' => count($in),
                    'total_fcfa' => (int) array_sum($in),
                ];
            }
        }

        return array_values($result);
    }

    // ─────────────────────────────────────────────────────────
    // Helpers privés
    // ─────────────────────────────────────────────────────────

    private function restaurant(Request $request): Restaurant
    {
        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        return $restaurant;
    }

    /** Libellé de la dernière activité réelle de la carte (pas un hardcode). */
    private function activityLabel(LoyaltyCard $card): string
    {
        $lastType = DB::table('loyalty_transactions')
            ->where('loyalty_card_id', $card->id)
            ->orderByDesc('id')
            ->value('type');

        return match ($lastType) {
            'stamp_reversal' => 'Tampon retiré',
            'cashback_earn' => 'Cashback crédité',
            'cashback_redeem' => 'Cashback utilisé',
            'cycle_completed' => 'Cycle terminé',
            // `stamp` couvre tampons ET points (même type interne) — le
            // libellé dépend du type de programme.
            default => $card->loyaltyProgram?->type === 'spend'
                ? 'Points accordés'
                : 'Tampon accordé',
        };
    }

    /** Contexte commerce pré-résolu pour éviter les requêtes répétées dans NotificationDispatcher. */
    private function notificationRestaurantContext(Restaurant $restaurant, LoyaltyProgram $program): array
    {
        $ctx = [
            'restaurant_id' => (string) $restaurant->id,
            'restaurant_name' => $restaurant->name,
        ];

        $logo = $restaurant->logo_url
            ?: \App\Support\StorageUrlResolver::resolve($program->config['logo_url'] ?? null);
        if ($logo) {
            $ctx['restaurant_logo'] = $logo;
        }

        return $ctx;
    }

    /** Refuse l'accès à une carte qui n'appartient pas au commerce connecté. */
    private function authorizeCard(Request $request, LoyaltyCard $card): Restaurant
    {
        $restaurant = $this->restaurant($request);

        abort_if($card->restaurant_id !== $restaurant->id, 403, 'Cette carte ne concerne pas votre commerce.');

        return $restaurant;
    }

    private function clientName(LoyaltyCard $card): string
    {
        $client = $card->client;
        if (! $client) {
            return 'Client';
        }

        return trim("{$client->first_name} {$client->last_name}") ?: 'Client';
    }

    private function cardData(LoyaltyCard $card): array
    {
        return [
            'id' => (string) $card->id,
            'client_id' => (string) $card->client_id,
            'restaurant_id' => (string) $card->restaurant_id,
            'card_code' => $card->card_code,
            'stamps_current' => (int) ($card->progress['stamps_current'] ?? 0),
            'cashback_balance_fcfa' => $card->cashback_available_fcfa,
            'status' => $card->status,
            'level' => $card->level,
            'cycles_completed' => (int) $card->cycles_completed,
            'reward_available' => $card->status === 'reward_available',
            'program_completed' => $card->completed_at !== null,
            'max_level' => $card->max_level_name ? [
                'name' => $card->max_level_name,
                'reached_at' => $card->max_level_reached_at?->toIso8601String(),
            ] : null,
            'last_activity_at' => $card->last_activity_at?->toIso8601String(),
            'created_at' => $card->created_at?->toIso8601String(),
            'client' => $card->client ? [
                'id' => (string) $card->client->id,
                'uuid' => $card->client->uuid,
                'name' => $this->clientName($card),
                'first_name' => $card->client->first_name,
                'last_name' => $card->client->last_name,
                'phone' => $card->client->phone,
                'email' => $card->client->email,
                'city' => $card->client->city,
                'country' => $card->client->country,
                'birthdate' => $card->client->birthdate?->toDateString(),
                'avatar_url' => $card->client->avatar_url,
            ] : null,
        ];
    }

    private function rewardData(LoyaltyReward $reward, bool $withToken = false): array
    {
        $card = $reward->loyaltyCard;

        $data = [
            'id' => (string) $reward->id,
            'title' => $reward->title,
            'status' => $reward->status,
            'is_expired' => $reward->is_expired,
            'unlocked_at' => $reward->unlocked_at?->toIso8601String(),
            'expires_at' => $reward->expires_at?->toIso8601String(),
            'used_at' => $reward->used_at?->toIso8601String(),
            'client' => $card?->client ? [
                'name' => $this->clientName($card),
                'phone' => $card->client->phone,
            ] : null,
        ];

        // Jeton QR exposé uniquement au lookup (le scan en est la source) —
        // jamais dans les réponses de liste ou de mutation.
        if ($withToken) {
            $data['token'] = $reward->redeem_token;
        }

        return $data;
    }
}
