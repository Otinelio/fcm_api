<?php

namespace Tests\Feature;

use App\Models\Client;
use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\Restaurant;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class WalletPassTest extends TestCase
{
    use RefreshDatabase;

    private function createClient(string $email, string $phone, string $firstName = 'Client'): Client
    {
        return Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => $firstName,
            'last_name' => 'Test',
            'phone' => $phone,
            'email' => $email,
            'password' => 'Secret123!',
        ]);
    }

    private function createCardForClient(Client $client): LoyaltyCard
    {
        $restaurant = Restaurant::create([
            'name' => 'Chez Miva',
            'email' => 'chez-miva-' . uniqid() . '@example.com',
            'phone' => '+22890' . random_int(100000, 999999),
            'password' => 'Secret123!',
            'status' => 'active',
        ]);

        $program = LoyaltyProgram::create([
            'restaurant_id' => $restaurant->id,
            'name' => 'Carte Tampons',
            'type' => 'stamp',
            'is_active' => true,
            'config' => ['goal' => 10, 'color' => '#4F46E5'],
        ]);

        return LoyaltyCard::create([
            'client_id' => $client->id,
            'restaurant_id' => $restaurant->id,
            'loyalty_program_id' => $program->id,
            'card_code' => 'MV-1234',
            'qr_token' => 'qr-token-' . uniqid(),
            'progress' => ['stamps' => 4, 'current' => 4],
            'status' => 'active',
        ]);
    }

    public function test_returns_501_when_google_wallet_not_configured(): void
    {
        Config::set('wallet.google.enabled', false);

        $client = $this->createClient('client1@example.com', '+22890111222');
        $card = $this->createCardForClient($client);

        Sanctum::actingAs($client, ['*']);

        $this->getJson("/api/loyalty-cards/{$card->id}/wallet-pass?platform=google")
            ->assertStatus(501);
    }

    public function test_returns_403_for_other_clients_card(): void
    {
        $owner = $this->createClient('owner@example.com', '+22890111223', 'Owner');
        $other = $this->createClient('other@example.com', '+22890111224', 'Other');
        $card = $this->createCardForClient($owner);

        Sanctum::actingAs($other, ['*']);

        $this->getJson("/api/loyalty-cards/{$card->id}/wallet-pass?platform=google")
            ->assertStatus(403);
    }

    public function test_returns_501_for_apple_platform(): void
    {
        $client = $this->createClient('client2@example.com', '+22890111225');
        $card = $this->createCardForClient($client);

        Sanctum::actingAs($client, ['*']);

        $this->getJson("/api/loyalty-cards/{$card->id}/wallet-pass?platform=apple")
            ->assertStatus(501);
    }

    public function test_generates_valid_signed_google_wallet_save_url(): void
    {
        $keyPair = openssl_pkey_new([
            'private_key_bits' => 2048,
            'private_key_type' => OPENSSL_KEYTYPE_RSA,
        ]);
        $privateKeyPem = '';
        openssl_pkey_export($keyPair, $privateKeyPem);
        $publicKeyPem = openssl_pkey_get_details($keyPair)['key'];

        $saPath = sys_get_temp_dir() . '/test-google-wallet-sa-' . uniqid() . '.json';
        file_put_contents($saPath, json_encode([
            'client_email' => 'wallet@mivafid.iam.gserviceaccount.com',
            'private_key' => $privateKeyPem,
        ]));

        try {
            Config::set('wallet.google.enabled', true);
            Config::set('wallet.google.issuer_id', '3388000000012345678');
            Config::set('wallet.google.service_account_path', $saPath);
            Config::set('wallet.google.origins', ['https://miva-fid.vercel.app']);

            $client = $this->createClient('kossi@example.com', '+22890111226', 'Kossi');
            $card = $this->createCardForClient($client);

            Sanctum::actingAs($client, ['*']);

            $response = $this->getJson("/api/loyalty-cards/{$card->id}/wallet-pass?platform=google")
                ->assertStatus(200)
                ->assertJsonPath('platform', 'google');

            $url = $response->json('url');
            $this->assertStringStartsWith('https://pay.google.com/gp/v/save/', $url);

            $jwt = substr($url, strlen('https://pay.google.com/gp/v/save/'));
            [$headerB64, $claimsB64, $sigB64] = explode('.', $jwt);

            $signature = base64_decode(strtr($sigB64, '-_', '+/'));
            $verified = openssl_verify(
                "{$headerB64}.{$claimsB64}",
                $signature,
                $publicKeyPem,
                OPENSSL_ALGO_SHA256
            );
            $this->assertSame(1, $verified);

            $claims = json_decode(base64_decode(strtr($claimsB64, '-_', '+/')), true);
            $this->assertSame('savetowallet', $claims['typ']);
            $this->assertSame('google', $claims['aud']);
            $this->assertSame(
                "3388000000012345678.card_{$card->id}",
                $claims['payload']['loyaltyObjects'][0]['id']
            );
            $this->assertSame(
                $card->qr_token,
                $claims['payload']['loyaltyObjects'][0]['barcode']['value']
            );
        } finally {
            @unlink($saPath);
        }
    }
}
