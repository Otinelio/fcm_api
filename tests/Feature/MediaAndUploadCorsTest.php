<?php

namespace Tests\Feature;

use App\Models\Client;
use App\Models\Restaurant;
use App\Support\StorageUrlResolver;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class MediaAndUploadCorsTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_requests_resolve_https_media_url_behind_trusted_proxy(): void
    {
        $request = Request::create(
            'http://distract-buffalo-mockup.ngrok-free.dev/api/auth/me',
            'GET',
            [],
            [],
            [],
            [
                'HTTP_X_FORWARDED_PROTO' => 'https',
                'HTTP_HOST' => 'distract-buffalo-mockup.ngrok-free.dev',
            ]
        );
        Request::setTrustedProxies(['127.0.0.1'], Request::HEADER_X_FORWARDED_PROTO);
        app()->instance('request', $request);

        $resolved = StorageUrlResolver::resolve('http://old-ngrok.ngrok-free.dev/storage/logos/demo.jpg?v=123');

        $this->assertSame(
            'https://distract-buffalo-mockup.ngrok-free.dev/api/media/logos/demo.jpg?v=123',
            $resolved
        );
    }

    public function test_public_media_endpoint_serves_file_with_cors_headers(): void
    {
        Storage::fake('public');
        Storage::disk('public')->put('logos/sample.png', UploadedFile::fake()->image('sample.png', 120, 120)->get());

        $response = $this->withHeaders([
            'Origin' => 'https://miva-fid-client.vercel.app',
            'ngrok-skip-browser-warning' => 'true',
        ])->get('/api/media/logos/sample.png');

        $response->assertOk();
        $response->assertHeader('Access-Control-Allow-Origin');
    }

    public function test_merchant_can_upload_logo_and_receive_media_url(): void
    {
        Storage::fake('public');
        $restaurant = Restaurant::create([
            'name' => 'Test Logo',
            'category' => 'Restaurant',
            'email' => 'logo-test@example.com',
            'password' => bcrypt('password123'),
        ]);
        Sanctum::actingAs($restaurant);

        $file = UploadedFile::fake()->image('logo.png', 300, 300);

        $response = $this->post('/api/auth/merchant/profile/logo', [
            'logo' => $file,
        ], ['Accept' => 'application/json']);

        $response->assertOk();
        $logoUrl = $response->json('restaurant.logo_url');
        $this->assertNotEmpty($logoUrl);
        $this->assertStringContainsString('/api/media/logos/', $logoUrl);
    }

    public function test_client_can_upload_avatar_and_receive_media_url(): void
    {
        Storage::fake('public');
        $client = Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => 'Kossi',
            'phone' => '+22890000909',
            'password' => bcrypt('secret123'),
        ]);
        Sanctum::actingAs($client);

        $file = UploadedFile::fake()->image('avatar.jpg', 300, 300);

        $response = $this->post('/api/auth/profile/avatar', [
            'avatar' => $file,
        ], ['Accept' => 'application/json']);

        $response->assertOk();
        $avatarUrl = $response->json('client.avatar_url');
        $this->assertNotEmpty($avatarUrl);
        $this->assertStringContainsString('/api/media/avatars/', $avatarUrl);
    }
}
