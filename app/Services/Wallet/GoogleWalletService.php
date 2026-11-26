<?php

namespace App\Services\Wallet;

use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\Restaurant;
use Google\Client as GoogleClient;
use Illuminate\Support\Facades\Log;
use RuntimeException;

class GoogleWalletService
{
    private const WALLET_SCOPE = 'https://www.googleapis.com/auth/wallet_object.issuer';
    private const BASE_URL = 'https://walletobjects.googleapis.com/walletobjects/v1';

    public function isConfigured(): bool
    {
        if (! config('wallet.google.enabled')) {
            return false;
        }

        $issuerId = (string) config('wallet.google.issuer_id');
        $saPath = (string) config('wallet.google.service_account_path');

        if ($issuerId === '' || $saPath === '' || ! is_file($saPath) || ! is_readable($saPath)) {
            return false;
        }

        $credentials = $this->readServiceAccount();

        return ! empty($credentials['client_email']) && ! empty($credentials['private_key']);
    }

    /**
     * Génère l'URL officielle `https://pay.google.com/gp/v/save/<JWT>` pour
     * permettre au client d'enregistrer sa carte dans Google Wallet.
     */
    public function createSaveUrl(LoyaltyCard $card): string
    {
        if (! $this->isConfigured()) {
            throw new RuntimeException('Google Wallet is not configured.');
        }

        $card->loadMissing(['restaurant', 'loyaltyProgram', 'client']);

        $classPayload = $this->buildLoyaltyClassPayload($card->restaurant, $card->loyaltyProgram);
        $objectPayload = $this->buildLoyaltyObjectPayload($card);

        // Synchronise la classe et l'objet via l'API REST si possible (permet
        // de mettre à jour une carte déjà ajoutée ou de préparer l'objet).
        $this->syncClassBestEffort($classPayload);

        $credentials = $this->readServiceAccount();
        $now = time();

        $claims = [
            'iss' => $credentials['client_email'],
            'aud' => 'google',
            'origins' => config('wallet.google.origins', []),
            'typ' => 'savetowallet',
            'iat' => $now,
            'payload' => [
                'loyaltyClasses' => [$classPayload],
                'loyaltyObjects' => [$objectPayload],
            ],
        ];

        $jwt = $this->signJwtRs256($claims, $credentials['private_key']);

        return 'https://pay.google.com/gp/v/save/' . $jwt;
    }

    /**
     * Met à jour le solde/palier d'une carte existante dans Google Wallet après
     * une validation en caisse. Sans effet si la carte n'a jamais été ajoutée
     * à Google Wallet (404 ignoré).
     */
    public function syncCardObject(LoyaltyCard $card): void
    {
        if (! $this->isConfigured()) {
            return;
        }

        try {
            $card->loadMissing(['restaurant', 'loyaltyProgram', 'client']);
            $objectPayload = $this->buildLoyaltyObjectPayload($card);
            $objectId = rawurlencode($objectPayload['id']);

            $http = $this->authorizedHttpClient();
            $response = $http->patch(self::BASE_URL . "/loyaltyObject/{$objectId}", [
                'json' => [
                    'loyaltyPoints' => $objectPayload['loyaltyPoints'],
                    'secondaryLoyaltyPoints' => $objectPayload['secondaryLoyaltyPoints'] ?? null,
                    'barcode' => $objectPayload['barcode'],
                    'state' => $objectPayload['state'],
                ],
                'http_errors' => false,
            ]);

            if ($response->getStatusCode() >= 500) {
                Log::warning('Google Wallet sync server error', [
                    'card_id' => $card->id,
                    'status' => $response->getStatusCode(),
                ]);
            }
        } catch (\Throwable $e) {
            Log::warning('Google Wallet sync failed', [
                'card_id' => $card->id,
                'error' => $e->getMessage(),
            ]);
        }
    }

    public function buildLoyaltyClassPayload(Restaurant $restaurant, ?LoyaltyProgram $program): array
    {
        $issuerId = (string) config('wallet.google.issuer_id');
        $classId = "{$issuerId}.restaurant_{$restaurant->id}";

        $logoUrl = $this->resolveHttpsLogoUrl($program?->config['logo_url'] ?? $restaurant->logo_url);
        $hexColor = $this->resolveHexColor($program?->config['color'] ?? null);
        $programName = $program?->name ?: "{$restaurant->name} Fidélité";

        return [
            'id' => $classId,
            'issuerName' => $restaurant->name,
            'programName' => $programName,
            'programLogo' => [
                'sourceUri' => [
                    'uri' => $logoUrl,
                ],
                'contentDescription' => [
                    'defaultValue' => [
                        'language' => 'fr',
                        'value' => $restaurant->name,
                    ],
                ],
            ],
            'hexBackgroundColor' => $hexColor,
            'reviewStatus' => 'UNDER_REVIEW',
        ];
    }

    public function buildLoyaltyObjectPayload(LoyaltyCard $card): array
    {
        $issuerId = (string) config('wallet.google.issuer_id');
        $classId = "{$issuerId}.restaurant_{$card->restaurant_id}";
        $objectId = "{$issuerId}.card_{$card->id}";

        [$pointsLabel, $pointsValue] = $this->resolveBalance($card);

        $payload = [
            'id' => $objectId,
            'classId' => $classId,
            'state' => 'ACTIVE',
            'accountId' => $card->card_code ?: "CARD-{$card->id}",
            'accountName' => $card->client?->full_name ?: 'Client Miva Fid',
            'barcode' => [
                'type' => 'QR_CODE',
                'value' => $card->qr_token,
                'alternateText' => $card->card_code ?: '',
            ],
            'loyaltyPoints' => [
                'label' => $pointsLabel,
                'balance' => [
                    'string' => $pointsValue,
                ],
            ],
        ];

        if (! empty($card->vip_tier)) {
            $payload['secondaryLoyaltyPoints'] = [
                'label' => 'Palier',
                'balance' => [
                    'string' => (string) $card->vip_tier,
                ],
            ];
        }

        return $payload;
    }

    private function syncClassBestEffort(array $classPayload): void
    {
        try {
            $http = $this->authorizedHttpClient();
            $classId = rawurlencode($classPayload['id']);
            $check = $http->get(self::BASE_URL . "/loyaltyClass/{$classId}", ['http_errors' => false]);

            if ($check->getStatusCode() === 404) {
                $http->post(self::BASE_URL . '/loyaltyClass', [
                    'json' => $classPayload,
                    'http_errors' => false,
                ]);
            } elseif ($check->getStatusCode() === 200) {
                $http->put(self::BASE_URL . "/loyaltyClass/{$classId}", [
                    'json' => $classPayload,
                    'http_errors' => false,
                ]);
            }
        } catch (\Throwable $e) {
            Log::debug('Google Wallet class sync skipped', ['error' => $e->getMessage()]);
        }
    }

    private function authorizedHttpClient(): \GuzzleHttp\ClientInterface
    {
        $client = new GoogleClient();
        $client->setAuthConfig((string) config('wallet.google.service_account_path'));
        $client->addScope(self::WALLET_SCOPE);

        return $client->authorize();
    }

    /**
     * @return array{0: string, 1: string}
     */
    private function resolveBalance(LoyaltyCard $card): array
    {
        $type = $card->loyaltyProgram?->type ?? 'stamp';
        $progress = $card->progress ?? [];

        return match ($type) {
            'cashback' => [
                'Cashback',
                number_format((float) $card->cashback_available_fcfa, 0, ',', ' ') . ' FCFA',
            ],
            'points' => [
                'Points',
                (string) ($progress['points'] ?? $progress['current'] ?? 0),
            ],
            'vip' => [
                'Visites',
                (string) ($progress['visits'] ?? $progress['stamps'] ?? $progress['current'] ?? 0),
            ],
            default => [
                'Tampons',
                ($progress['stamps'] ?? $progress['current'] ?? 0) . '/' . ($card->goal ?? 10),
            ],
        };
    }

    private function resolveHttpsLogoUrl(?string $rawUrl): string
    {
        if (
            ! empty($rawUrl)
            && str_starts_with($rawUrl, 'https://')
            && ! str_contains($rawUrl, 'ngrok')
        ) {
            return $rawUrl;
        }

        return (string) config('wallet.google.default_logo_url');
    }

    private function resolveHexColor(?string $rawColor): string
    {
        if (! empty($rawColor) && preg_match('/^#[0-9A-Fa-f]{6}$/', $rawColor) === 1) {
            return strtoupper($rawColor);
        }

        return '#4F46E5';
    }

    private function readServiceAccount(): array
    {
        $raw = file_get_contents((string) config('wallet.google.service_account_path'));
        if ($raw === false) {
            return [];
        }

        $decoded = json_decode($raw, true);

        return is_array($decoded) ? $decoded : [];
    }

    private function signJwtRs256(array $claims, string $privateKeyPem): string
    {
        $header = ['alg' => 'RS256', 'typ' => 'JWT'];
        $segments = [
            $this->base64UrlEncode(json_encode($header, JSON_THROW_ON_ERROR)),
            $this->base64UrlEncode(json_encode($claims, JSON_THROW_ON_ERROR)),
        ];

        $signingInput = implode('.', $segments);
        $signature = '';

        $ok = openssl_sign($signingInput, $signature, $privateKeyPem, OPENSSL_ALGO_SHA256);
        if (! $ok) {
            throw new RuntimeException('Unable to sign Google Wallet JWT.');
        }

        $segments[] = $this->base64UrlEncode($signature);

        return implode('.', $segments);
    }

    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}

