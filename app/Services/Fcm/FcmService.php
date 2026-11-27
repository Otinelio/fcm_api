<?php

namespace App\Services\Fcm;

use App\Models\DeviceToken;
use App\Models\NotificationLog;
use Google\Client as GoogleClient;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FcmService
{
    public function getAccessToken(): string
    {
        // On met le token en cache pour ne pas en régénérer un à chaque envoi
        // (il est valide ~1h, FCM/Google rate-limite la génération de tokens)
        return Cache::remember('fcm_access_token', 3500, function () {
            $credentials = config('services.firebase.credentials');

            $this->assertCredentialsMatchProject($credentials);

            $client = new GoogleClient;
            $client->setAuthConfig($credentials);
            $client->addScope('https://www.googleapis.com/auth/firebase.messaging');

            $token = $client->fetchAccessTokenWithAssertion();

            return $token['access_token'];
        });
    }

    /**
     * Le compte de service et l'endpoint FCM doivent viser le même projet.
     *
     * Sans ce contrôle, un compte de service appartenant à un autre projet
     * produit un jeton parfaitement valide, et l'échec n'apparaît qu'à l'envoi
     * sous la forme d'un « FCM send failed » avec un 403 sans explication.
     */
    private function assertCredentialsMatchProject(string|array $credentials): void
    {
        if (is_array($credentials)) {
            $accountProject = $credentials['project_id'] ?? null;
            $sourceDesc = 'FIREBASE_CREDENTIALS_JSON';
        } else {
            if (! is_file($credentials)) {
                throw new \RuntimeException(
                    "Compte de service Firebase introuvable : {$credentials}. "
                    .'Le générer depuis Paramètres du projet > Comptes de service ou renseigner FIREBASE_CREDENTIALS_JSON.'
                );
            }

            $accountProject = json_decode((string) file_get_contents($credentials), true)['project_id'] ?? null;
            $sourceDesc = $credentials;
        }

        $expectedProject = config('services.firebase.project_id');

        if ($accountProject !== null && $expectedProject && $accountProject !== $expectedProject) {
            throw new \RuntimeException(
                "Le compte de service appartient au projet « {$accountProject} » alors que "
                ."FIREBASE_PROJECT_ID vaut « {$expectedProject} ». Générer une nouvelle clé "
                ."privée depuis le projet « {$expectedProject} » et remplacer {$sourceDesc}."
            );
        }
    }

    public function sendToToken(string $deviceToken, array $notification, array $data = [], ?int $userId = null, string $type = 'promo', ?string $imageUrl = null): bool
    {
        $projectId = config('services.firebase.project_id');

        // S'assurer que le type est bien présent dans la payload data pour le routage Flutter
        if (! isset($data['type'])) {
            $data['type'] = $type;
        }

        // FCM HTTP v1 exige strictement map<string, string> pour `data`.
        $normalizedData = self::normalizeDataMap($data);

        $message = [
            'token' => $deviceToken,
            'data' => $normalizedData,
        ];

        if (! empty($notification)) {
            $nativeImage = $imageUrl ?: ($normalizedData['restaurant_logo'] ?? null);

            // ── PAS de bloc `notification` de premier niveau ─────────
            // Le bloc `notification` de premier niveau provoque un
            // affichage automatique par le SDK Firebase sur TOUTES les
            // plateformes, y compris le Web. Sur le Web, l'icône
            // utilisée est celle du manifest PWA (le rond gris « M »)
            // car `notification.icon` n'est pas renseigné. Même en
            // définissant `onBackgroundMessage`, le SDK crée sa propre
            // notification en plus de celle du service worker.
            //
            // Solution : title/body sont déjà dans `data` (ajoutés par
            // les appelants). On les passe UNIQUEMENT via les blocs
            // spécifiques à chaque plateforme (`android.notification`,
            // `apns`, `webpush`) pour garder le contrôle total.

            // Copier title/body dans data s'ils n'y sont pas déjà
            if (! isset($normalizedData['title']) && ! empty($notification['title'])) {
                $normalizedData['title'] = $notification['title'];
                $message['data']['title'] = $notification['title'];
            }
            if (! isset($normalizedData['body']) && ! empty($notification['body'])) {
                $normalizedData['body'] = $notification['body'];
                $message['data']['body'] = $notification['body'];
            }

            $message['android'] = [
                'priority' => 'high',
                'notification' => array_filter([
                    'title' => $notification['title'] ?? null,
                    'body' => $notification['body'] ?? null,
                    'sound' => 'default',
                    'channel_id' => 'high_importance_channel',
                    'image' => $nativeImage,
                ]),
            ];
            $message['apns'] = [
                'headers' => [
                    'apns-priority' => '10',
                ],
                'payload' => [
                    'aps' => [
                        'alert' => array_filter([
                            'title' => $notification['title'] ?? null,
                            'body' => $notification['body'] ?? null,
                        ]),
                        'sound' => 'default',
                        'mutable-content' => 1,
                    ],
                ],
                ...($nativeImage ? ['fcm_options' => ['image' => $nativeImage]] : []),
            ];

            // ── Web Push : data-only (pas de sous-clé `notification`) ─
            // Le service worker reçoit le message via `onBackgroundMessage`,
            // lit title/body/icon depuis `payload.data`, et appelle
            // `showNotification()` avec le logo du restaurant comme icône.
            $message['webpush'] = self::buildWebpushPayload($notification, $normalizedData, $type, $imageUrl);
        }

        $response = Http::withToken($this->getAccessToken())
            ->post("https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send", [
                'message' => $message,
            ]);

        if ($response->successful()) {
            // Enregistrer dans l'historique si un userId est fourni. Colonnes
            // alignées sur le schéma réel de `notification_logs` (voir
            // `2026_07_20_000011_create_notification_logs_table.php` :
            // `client_id`/`channel`/`status`, pas de `user_id`/`type`/`title`/
            // `body`) — l'ancien insert visait un schéma qui n'a jamais existé
            // en base, il levait systématiquement une `PDOException` après
            // l'envoi FCM réussi, faisant échouer le job et le faire retenter
            // par le worker de queue : chaque tentative renvoyait le push,
            // produisant plusieurs notifications réelles sur l'appareil pour
            // un seul événement (ex. parrainage validé) avant l'abandon final
            // en `failed_jobs`.
            if ($userId) {
                NotificationLog::create([
                    'client_id' => $userId,
                    'channel' => 'fcm',
                    'status' => 'sent',
                    'sent_at' => now(),
                ]);
            }

            return true;
        }

        // Token mort : on le supprime pour ne plus jamais réessayer
        if ($response->status() === 404 || str_contains($response->body(), 'UNREGISTERED')) {
            DeviceToken::where('token', $deviceToken)->delete();
        }

        Log::warning('FCM send failed', ['status' => $response->status(), 'body' => $response->body()]);

        return false;
    }

    public function sendToTopic(string $topic, array $notification, array $data = []): bool
    {
        $projectId = config('services.firebase.project_id');
        $normalizedData = self::normalizeDataMap($data);
        $type = $normalizedData['type'] ?? 'promo';

        $message = [
            'topic' => $topic,
            'data' => $normalizedData,
        ];

        if (! empty($notification)) {
            // Copier title/body dans data s'ils n'y sont pas déjà
            if (! isset($normalizedData['title']) && ! empty($notification['title'])) {
                $normalizedData['title'] = $notification['title'];
                $message['data']['title'] = $notification['title'];
            }
            if (! isset($normalizedData['body']) && ! empty($notification['body'])) {
                $normalizedData['body'] = $notification['body'];
                $message['data']['body'] = $notification['body'];
            }

            $message['android'] = [
                'priority' => 'high',
                'notification' => array_filter([
                    'title' => $notification['title'] ?? null,
                    'body' => $notification['body'] ?? null,
                    'sound' => 'default',
                    'channel_id' => 'high_importance_channel',
                ]),
            ];
            $message['apns'] = [
                'headers' => [
                    'apns-priority' => '10',
                ],
                'payload' => [
                    'aps' => [
                        'alert' => array_filter([
                            'title' => $notification['title'] ?? null,
                            'body' => $notification['body'] ?? null,
                        ]),
                        'sound' => 'default',
                    ],
                ],
            ];
            // Web Push : pas de sous-clé `notification` — même logique
            // que sendToToken, le SW gère l'affichage manuellement.
            $message['webpush'] = self::buildWebpushPayload($notification, $normalizedData, $type);
        }

        $response = Http::withToken($this->getAccessToken())
            ->post("https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send", [
                'message' => $message,
            ]);

        if ($response->successful()) {
            return true;
        }

        Log::warning("FCM topic send failed to topic {$topic}", ['status' => $response->status(), 'body' => $response->body()]);

        return false;
    }

    /**
     * FCM HTTP v1 exige que toutes les valeurs de `data` soient des chaînes.
     *
     * @return array<string, string>
     */
    public static function normalizeDataMap(array $data): array
    {
        $normalized = [];
        foreach ($data as $key => $value) {
            if ($value === null) {
                continue;
            }
            if (is_bool($value)) {
                $normalized[(string) $key] = $value ? '1' : '0';
            } elseif (is_array($value) || is_object($value)) {
                $normalized[(string) $key] = json_encode($value, JSON_UNESCAPED_UNICODE) ?: '';
            } else {
                $normalized[(string) $key] = (string) $value;
            }
        }

        return $normalized;
    }

    /**
     * Construit le bloc `webpush` **sans sous-clé `notification`**.
     *
     * Quand un message FCM contient à la fois `notification` (niveau racine)
     * et `webpush.notification`, le SDK Firebase du navigateur affiche
     * automatiquement une notification *avant* que le service worker
     * `onBackgroundMessage` ne s'exécute — le SW en crée ensuite une
     * deuxième. Les deux cohabitent si les tags diffèrent, ou la première
     * (automatique) écrase la seconde si le tag est identique. Dans tous les
     * cas, l'icône de la notification automatique est celle du manifest PWA
     * (le rond gris « M »), car `notification.icon` de premier niveau n'est
     * pas renseigné.
     *
     * Solution : ne PAS mettre de `notification` dans le bloc `webpush`.
     * Le message FCM arrive alors comme un data-only push sur le Web,
     * intercepté uniquement par `onBackgroundMessage` du service worker,
     * qui construit la notification avec le `restaurant_logo` comme icône.
     *
     * Les plateformes natives (Android/iOS) continuent de recevoir le bloc
     * `notification` de premier niveau + leurs overrides respectifs.
     *
     * @param  array<string, string>  $data
     */
    public static function buildWebpushPayload(array $notification, array $data, string $type, ?string $imageUrl = null): array
    {
        return [
            'headers' => [
                'Urgency' => 'high',
            ],
            'fcm_options' => [
                'link' => self::resolveWebTargetPath($type, $data),
            ],
        ];
    }

    /**
     * @param  array<string, string>  $data
     */
    private static function resolveWebTargetPath(string $type, array $data): string
    {
        if (! empty($data['link'])) {
            return $data['link'];
        }

        if (str_starts_with($type, 'merchant_')) {
            return match ($type) {
                'merchant_new_review' => '/merchant/more/reviews',
                'merchant_low_sms', 'merchant_sms_low', 'merchant_sms_depleted' => '/merchant/campaigns',
                default => '/merchant/notifications',
            };
        }

        return match ($type) {
            'reward_unlocked', 'stamp_added', 'points_added', 'cashback_received', 'level_up' => '/client/wallet',
            'referral_pending', 'referral_validated' => '/client/referrals',
            default => '/client/notifications',
        };
    }
}
