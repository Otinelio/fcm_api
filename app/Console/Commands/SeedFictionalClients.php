<?php

namespace App\Console\Commands;

use App\Models\Client;
use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\LoyaltyReward;
use App\Models\Referral;
use App\Models\Restaurant;
use Carbon\Carbon;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class SeedFictionalClients extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'merchant:seed-fictional-clients 
                            {email=otidumeando+7@gmail.com : Email du compte marchand}
                            {--clean : Supprimer d\'abord les clients fictifs créés précédemment}';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Crée plusieurs clients fictifs avec historique de fidélité réaliste pour un compte marchand.';

    /**
     * Execute the console command.
     */
    public function handle(): int
    {
        $email = $this->argument('email');
        $restaurant = Restaurant::where('email', $email)->first();

        if (! $restaurant) {
            $this->error("Aucun restaurant trouvé avec l'email : {$email}");
            return self::FAILURE;
        }

        $program = $restaurant->loyaltyProgram;
        if (! $program) {
            $this->error("Le restaurant '{$restaurant->name}' (ID: {$restaurant->id}) n'a aucun programme de fidélité configuré.");
            return self::FAILURE;
        }

        $this->info("Marchand trouvé : {$restaurant->name} (ID: {$restaurant->id}, Email: {$restaurant->email})");
        $this->info("Programme : {$program->name} (Type: {$program->type})");

        $tier = $program->tiers()->orderBy('order')->first();
        $tierGoal = $tier ? $tier->goal : 10;
        $tierRewardDesc = $tier ? $tier->reward_description : '1 café offert';
        $tierId = $tier?->id;

        $welcomeConfig = $program->config['welcome_reward'] ?? null;
        $welcomeEnabled = (bool) ($welcomeConfig['enabled'] ?? false);
        $welcomeTitle = $welcomeConfig['title'] ?? 'Cadeau de bienvenue';
        $welcomeValidity = $welcomeConfig['validity_days'] ?? 5;

        // Définition des clients fictifs (profils réalistes au Togo)
        $fictionalClientsData = [
            [
                'first_name' => 'Afi',
                'last_name' => 'Mensah',
                'phone' => '+22890123456',
                'email' => 'afi.mensah.test@mivafid.com',
                'city' => 'Lomé (Bè-Kpota)',
                'birthdate' => '1998-04-15',
                'stamps' => 8,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [21, 18, 15, 12, 9, 6, 3, 1],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Koffi',
                'last_name' => 'Agbeko',
                'phone' => '+22891234567',
                'email' => 'koffi.agbeko.test@mivafid.com',
                'city' => 'Lomé (Agoè-Nyivé)',
                'birthdate' => '1994-09-22',
                'stamps' => 10,
                'cycles_completed' => 0,
                'status' => 'reward_available',
                'days_active' => [28, 25, 21, 18, 14, 11, 8, 5, 2, 0],
                'has_available_tier_reward' => true,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'used',
            ],
            [
                'first_name' => 'Akossiwa',
                'last_name' => 'Lawson',
                'phone' => '+22892345678',
                'email' => 'akossiwa.lawson.test@mivafid.com',
                'city' => 'Lomé (Tokoin Habitat)',
                'birthdate' => '2001-11-03',
                'stamps' => 4,
                'cycles_completed' => 1,
                'status' => 'active',
                'days_active' => [40, 36, 33, 30, 27, 24, 21, 18, 15, 12, 9, 6, 3, 1],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 1,
                'welcome_reward_status' => 'used',
            ],
            [
                'first_name' => 'Komla',
                'last_name' => 'Bruce',
                'phone' => '+22893456789',
                'email' => 'komla.bruce.test@mivafid.com',
                'city' => 'Lomé (Adidogomé)',
                'birthdate' => '1990-02-18',
                'stamps' => 5,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [15, 12, 9, 6, 2],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Essi',
                'last_name' => 'Trenou',
                'phone' => '+22896567890',
                'email' => 'essi.trenou.test@mivafid.com',
                'city' => 'Lomé (Kégué)',
                'birthdate' => '1997-07-30',
                'stamps' => 3,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [10, 6, 2],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Mawuli',
                'last_name' => 'Aziagba',
                'phone' => '+22897678901',
                'email' => 'mawuli.aziagba.test@mivafid.com',
                'city' => 'Lomé (Hedzranawoé)',
                'birthdate' => '1995-12-12',
                'stamps' => 1,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [1],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Senam',
                'last_name' => 'Gbedey',
                'phone' => '+22898789012',
                'email' => 'senam.gbedey.test@mivafid.com',
                'city' => 'Lomé (Nyékonakpoé)',
                'birthdate' => '2002-05-08',
                'stamps' => 0,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Abra',
                'last_name' => 'Tossou',
                'phone' => '+22899890123',
                'email' => 'abra.tossou.test@mivafid.com',
                'city' => 'Lomé (Amoutiévé)',
                'birthdate' => '1989-08-25',
                'stamps' => 2,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [50, 42],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Yawo',
                'last_name' => 'Amegan',
                'phone' => '+22890901122',
                'email' => 'yawo.amegan.test@mivafid.com',
                'city' => 'Lomé (Baguida)',
                'birthdate' => '1993-01-14',
                'stamps' => 7,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [18, 15, 12, 10, 7, 4, 0],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Enyonam',
                'last_name' => 'Foli',
                'phone' => '+22891112233',
                'email' => 'enyonam.foli.test@mivafid.com',
                'city' => 'Lomé (Casablanca)',
                'birthdate' => '2000-03-27',
                'stamps' => 6,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [16, 13, 10, 7, 4, 1],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Elom',
                'last_name' => 'Adom',
                'phone' => '+22892223344',
                'email' => 'elom.adom.test@mivafid.com',
                'city' => 'Lomé (Deckon)',
                'birthdate' => '1996-10-10',
                'stamps' => 4,
                'cycles_completed' => 0,
                'status' => 'active',
                'days_active' => [14, 10, 5, 2],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 0,
                'welcome_reward_status' => 'available',
            ],
            [
                'first_name' => 'Dzifa',
                'last_name' => 'Gbegnon',
                'phone' => '+22893334455',
                'email' => 'dzifa.gbegnon.test@mivafid.com',
                'city' => 'Lomé (Bè)',
                'birthdate' => '1991-06-19',
                'stamps' => 2,
                'cycles_completed' => 2,
                'status' => 'active',
                'days_active' => [60, 56, 52, 48, 44, 40, 36, 32, 28, 25, 22, 19, 16, 13, 10, 7, 5, 3, 2, 1, 0, 0],
                'has_available_tier_reward' => false,
                'used_tier_rewards' => 2,
                'welcome_reward_status' => 'used',
            ],
        ];

        $phones = collect($fictionalClientsData)->pluck('phone')->all();
        $emails = collect($fictionalClientsData)->pluck('email')->all();

        if ($this->option('clean')) {
            $this->warn('Nettoyage des anciens clients fictifs...');
            $existingClients = Client::whereIn('phone', $phones)->orWhereIn('email', $emails)->get();
            foreach ($existingClients as $oldClient) {
                $cards = LoyaltyCard::where('client_id', $oldClient->id)->get();
                foreach ($cards as $c) {
                    LoyaltyReward::where('loyalty_card_id', $c->id)->delete();
                    DB::table('loyalty_transactions')->where('loyalty_card_id', $c->id)->delete();
                    Referral::where('referrer_card_id', $c->id)->orWhere('referred_card_id', $c->id)->delete();
                    $c->delete();
                }
                Referral::where('referrer_client_id', $oldClient->id)->orWhere('referred_client_id', $oldClient->id)->delete();
                $oldClient->delete();
            }
            $this->info("Anciens clients fictifs supprimés.");
        }

        $createdCards = [];
        $createdClients = [];

        DB::transaction(function () use (
            $restaurant, $program, $fictionalClientsData,
            $tierId, $tierGoal, $tierRewardDesc,
            $welcomeEnabled, $welcomeTitle, $welcomeValidity,
            &$createdCards, &$createdClients
        ) {
            foreach ($fictionalClientsData as $data) {
                // Création ou récupération du client
                $client = Client::firstOrNew(['phone' => $data['phone']]);
                $client->uuid = $client->uuid ?: (string) Str::uuid();
                $client->first_name = $data['first_name'];
                $client->last_name = $data['last_name'];
                $client->email = $data['email'];
                $client->password = Hash::make('password123');
                $client->birthdate = $data['birthdate'];
                $client->country = 'Togo';
                $client->city = $data['city'];
                $client->phone_verified_at = now();
                $client->save();

                $createdClients[$data['first_name']] = $client;

                // Création ou mise à jour de la carte de fidélité
                $card = LoyaltyCard::firstOrNew([
                    'client_id' => $client->id,
                    'restaurant_id' => $restaurant->id,
                ]);

                $card->loyalty_program_id = $program->id;
                $card->progress = ['stamps_current' => $data['stamps']];
                $card->status = $data['status'];
                $card->cycles_completed = $data['cycles_completed'];

                $lastActivity = ! empty($data['days_active'])
                    ? now()->subDays(min($data['days_active']))->subMinutes(rand(10, 180))
                    : now()->subHours(rand(1, 12));

                $card->last_activity_at = $lastActivity;
                $card->created_at = ! empty($data['days_active'])
                    ? now()->subDays(max($data['days_active']))->subHours(rand(2, 8))
                    : now()->subDays(rand(1, 3));
                $card->updated_at = $lastActivity;
                $card->save();

                $createdCards[$data['first_name']] = $card;

                // Nettoyer les anciennes transactions / récompenses de cette carte
                DB::table('loyalty_transactions')->where('loyalty_card_id', $card->id)->delete();
                LoyaltyReward::where('loyalty_card_id', $card->id)->delete();

                // Création du cadeau de bienvenue si configuré
                if ($welcomeEnabled) {
                    $welcomeReward = LoyaltyReward::create([
                        'loyalty_card_id' => $card->id,
                        'restaurant_id' => $restaurant->id,
                        'source' => 'welcome',
                        'is_surprise' => false,
                        'title' => $welcomeTitle,
                        'status' => $data['welcome_reward_status'],
                        'unlocked_at' => $card->created_at,
                        'expires_at' => $welcomeValidity ? $card->created_at->copy()->addDays((int) $welcomeValidity) : null,
                        'used_at' => $data['welcome_reward_status'] === 'used'
                            ? $card->created_at->copy()->addDays(rand(1, 3))
                            : null,
                    ]);
                }

                // Génération des transactions de tampons
                $stampsBefore = 0;
                $cyclesCount = 0;
                $days = $data['days_active'];
                // Trier du plus ancien au plus récent
                rsort($days);

                foreach ($days as $dayIndex => $day) {
                    $txTime = now()->subDays($day)->addHours(rand(8, 19))->addMinutes(rand(0, 59));
                    $stampsAfter = $stampsBefore + 1;
                    $cycleFranchis = 0;

                    if ($stampsAfter >= $tierGoal) {
                        $cycleFranchis = 1;
                        $cyclesCount++;
                        $stampsAfter = 0; // wrap à 0 pour le cycle suivant
                    }

                    $txId = DB::table('loyalty_transactions')->insertGetId([
                        'loyalty_card_id' => $card->id,
                        'staff_user_id' => null,
                        'type' => 'stamp',
                        'value' => 1,
                        'montant_commande_fcfa' => null,
                        'validation_method' => 'merchant_app',
                        'status' => 'valid',
                        'meta' => json_encode([
                            'before' => $stampsBefore,
                            'after' => $stampsAfter,
                            'cycles' => $cycleFranchis,
                        ]),
                        'created_at' => $txTime,
                        'updated_at' => $txTime,
                        'is_suspicious' => false,
                    ]);

                    if ($cycleFranchis > 0) {
                        DB::table('loyalty_transactions')->insert([
                            'loyalty_card_id' => $card->id,
                            'staff_user_id' => null,
                            'type' => 'cycle_completed',
                            'value' => $tierGoal,
                            'validation_method' => 'merchant_app',
                            'status' => 'valid',
                            'meta' => null,
                            'created_at' => $txTime,
                            'updated_at' => $txTime,
                            'is_suspicious' => false,
                        ]);
                    }

                    $stampsBefore = $stampsAfter;
                }

                // Récompenses de palier déjà utilisées
                for ($k = 0; $k < $data['used_tier_rewards']; $k++) {
                    $unlockedAt = now()->subDays(rand(15, 30));
                    LoyaltyReward::create([
                        'loyalty_card_id' => $card->id,
                        'restaurant_id' => $restaurant->id,
                        'program_tier_id' => $tierId,
                        'title' => $tierRewardDesc,
                        'status' => 'used',
                        'unlocked_at' => $unlockedAt,
                        'used_at' => $unlockedAt->copy()->addDays(rand(1, 5)),
                    ]);
                }

                // Récompense de palier disponible actuellement
                if ($data['has_available_tier_reward']) {
                    LoyaltyReward::create([
                        'loyalty_card_id' => $card->id,
                        'restaurant_id' => $restaurant->id,
                        'program_tier_id' => $tierId,
                        'title' => $tierRewardDesc,
                        'status' => 'available',
                        'unlocked_at' => $lastActivity,
                        'expires_at' => now()->addDays(30),
                    ]);
                }
            }

            // Créer une relation de parrainage : Afi Mensah a parrainé Enyonam Foli
            if (isset($createdClients['Afi'], $createdClients['Enyonam'], $createdCards['Afi'], $createdCards['Enyonam'])) {
                Referral::updateOrCreate(
                    [
                        'restaurant_id' => $restaurant->id,
                        'referrer_client_id' => $createdClients['Afi']->id,
                        'referred_client_id' => $createdClients['Enyonam']->id,
                    ],
                    [
                        'referrer_card_id' => $createdCards['Afi']->id,
                        'referred_card_id' => $createdCards['Enyonam']->id,
                        'status' => 'validated',
                        'validated_at' => now()->subDays(16),
                    ]
                );
            }
        });

        $this->newLine();
        $this->info("✅ " . count($fictionalClientsData) . " clients fictifs créés avec succès pour {$restaurant->name} ({$restaurant->email}) !");
        
        $tableRows = [];
        foreach ($fictionalClientsData as $d) {
            $tableRows[] = [
                $d['first_name'] . ' ' . $d['last_name'],
                $d['phone'],
                $d['city'],
                $d['stamps'] . ' / ' . $tierGoal,
                $d['cycles_completed'],
                $d['status'],
                $d['has_available_tier_reward'] ? '🎁 Récompense dispo' : ($d['welcome_reward_status'] === 'available' ? '👋 Bienvenue dispo' : 'Aucune'),
            ];
        }

        $this->table(
            ['Nom', 'Téléphone', 'Ville', 'Tampons', 'Cycles', 'Statut', 'Récompense'],
            $tableRows
        );

        $this->newLine();
        $this->line("Mot de passe par défaut pour tous les clients : <comment>password123</comment>");

        return self::SUCCESS;
    }
}
