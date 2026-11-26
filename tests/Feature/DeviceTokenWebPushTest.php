<?php

namespace Tests\Feature;

use App\Models\Client;
use App\Models\DeviceToken;
use App\Models\Restaurant;
use App\Services\Fcm\FcmService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DeviceTokenWebPushTest extends TestCase
{
    use RefreshDatabase;

    public function test_client_can_register_web_pwa_device_token(): void
    {
        $client = Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => 'Afi',
            'phone' => '+22890000801',
            'password' => bcrypt('secret123'),
        ]);
        Sanctum::actingAs($client);

        $token = str_repeat('a', 260).':APA91bWebClientTokenTest';

        $response = $this->postJson('/api/device-tokens', [
            'token' => $token,
            'platform' => 'web',
        ]);

        $response->assertNoContent();

        $this->assertDatabaseHas('device_tokens', [
            'token' => $token,
            'platform' => 'web',
            'tokenable_type' => Client::class,
            'tokenable_id' => $client->id,
        ]);
    }

    public function test_merchant_restaurant_can_register_web_pwa_device_token(): void
    {
        $restaurant = Restaurant::create([
            'name' => 'Boutique Miva',
            'category' => 'Commerce',
            'email' => 'merchant-webpush@example.com',
            'password' => bcrypt('password123'),
        ]);
        Sanctum::actingAs($restaurant);

        $token = str_repeat('b', 180).':APA91bWebMerchantTokenTest';

        $response = $this->postJson('/api/device-tokens', [
            'token' => $token,
            'platform' => 'web',
        ]);

        $response->assertNoContent();

        $this->assertDatabaseHas('device_tokens', [
            'token' => $token,
            'platform' => 'web',
            'tokenable_type' => Restaurant::class,
            'tokenable_id' => $restaurant->id,
        ]);

        $stored = DeviceToken::where('token', $token)->firstOrFail();
        $this->assertSame('web', $stored->platform);
    }

    public function test_fcm_service_builds_valid_webpush_payload_with_string_data_and_icons(): void
    {
        config(['services.firebase.project_id' => 'mivafid-app']);

        Http::fake([
            'https://fcm.googleapis.com/*' => Http::response(['name' => 'projects/mivafid-app/messages/1'], 200),
        ]);

        $fcm = new class extends FcmService
        {
            public function getAccessToken(): string
            {
                return 'fake-access-token';
            }
        };

        $sent = $fcm->sendToToken(
            'fake-web-token',
            ['title' => 'Nouveau tampon', 'body' => 'Vous avez gagné +1 tampon !'],
            ['notification_id' => 42, 'campaign_id' => 7, 'is_vip' => true],
            null,
            'stamp_added',
            'https://cdn.example.com/banner.jpg',
        );

        $this->assertTrue($sent);

        Http::assertSent(function ($request) {
            $msg = $request->data()['message'] ?? [];

            return $msg['token'] === 'fake-web-token'
                && ($msg['data']['notification_id'] ?? null) === '42'
                && ($msg['data']['campaign_id'] ?? null) === '7'
                && ($msg['data']['is_vip'] ?? null) === '1'
                && ($msg['webpush']['headers']['Urgency'] ?? null) === 'high'
                && ($msg['webpush']['notification']['icon'] ?? null) === '/icons/Icon-192.png'
                && ($msg['webpush']['notification']['badge'] ?? null) === '/icons/Icon-192.png'
                && ($msg['webpush']['notification']['image'] ?? null) === 'https://cdn.example.com/banner.jpg'
                && ($msg['webpush']['fcm_options']['link'] ?? null) === '/client/wallet';
        });
    }
}
