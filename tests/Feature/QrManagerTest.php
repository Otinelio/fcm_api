<?php

namespace Tests\Feature;

use App\Models\ManagedQrCode;
use App\Models\SuperAdmin;
use Illuminate\Foundation\Testing\DatabaseTransactions;
use Tests\TestCase;

class QrManagerTest extends TestCase
{
    use DatabaseTransactions;

    protected function setUp(): void
    {
        parent::setUp();

        SuperAdmin::updateOrCreate(
            ['email' => 'qrcodeadmin@gmail.com'],
            [
                'name' => 'QR Code Admin',
                'password' => 'Othnelio@0812',
                'role' => 'admin',
            ]
        );
    }

    public function test_admin_can_login_with_valid_credentials(): void
    {
        $response = $this->postJson('/api/qr-manager/login', [
            'email' => 'qrcodeadmin@gmail.com',
            'password' => 'Othnelio@0812',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure([
                'access_token',
                'token_type',
                'user' => ['id', 'name', 'email'],
            ]);
    }

    public function test_login_fails_with_invalid_credentials(): void
    {
        $response = $this->postJson('/api/qr-manager/login', [
            'email' => 'qrcodeadmin@gmail.com',
            'password' => 'WrongPassword123',
        ]);

        $response->assertStatus(401);
    }

    public function test_admin_can_generate_batch_of_qr_codes(): void
    {
        $admin = SuperAdmin::where('email', 'qrcodeadmin@gmail.com')->first();

        $response = $this->actingAs($admin, 'sanctum')->postJson('/api/qr-manager/generate-batch', [
            'count' => 5,
            'batch_id' => 'LOT-TEST-UNIT',
            'notes' => 'Stickers de test',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'count' => 5,
                'batch_id' => 'LOT-TEST-UNIT',
            ]);

        $this->assertDatabaseCount('managed_qr_codes', 5);
        $this->assertEquals(5, ManagedQrCode::where('batch_id', 'LOT-TEST-UNIT')->where('status', 'unassigned')->count());
    }

    public function test_admin_can_assign_target_url_to_qr_code(): void
    {
        $admin = SuperAdmin::where('email', 'qrcodeadmin@gmail.com')->first();

        $qr = ManagedQrCode::create([
            'code' => 'MVF-TEST1',
            'batch_id' => 'LOT-TEST',
            'status' => 'unassigned',
        ]);

        $response = $this->actingAs($admin, 'sanctum')->postJson('/api/qr-manager/assign', [
            'code' => 'MVF-TEST1',
            'target_url' => 'https://mivafid.app/#/client/onboarding/join?code=RESTO99',
            'merchant_name' => 'Restaurant Le Miva',
            'location_label' => 'Comptoir caisse',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('data.status', 'assigned')
            ->assertJsonPath('data.merchant_name', 'Restaurant Le Miva');

        $qr->refresh();
        $this->assertEquals('assigned', $qr->status);
        $this->assertEquals('https://mivafid.app/#/client/onboarding/join?code=RESTO99', $qr->target_url);
    }

    public function test_can_resolve_qr_code_via_api(): void
    {
        $qr = ManagedQrCode::create([
            'code' => 'MVF-RESOLVE',
            'batch_id' => 'LOT-TEST',
            'status' => 'assigned',
            'target_url' => 'https://instagram.com/mivafid',
        ]);

        $response = $this->getJson('/api/qr-manager/resolve/MVF-RESOLVE');

        $response->assertStatus(200)
            ->assertJsonPath('data.code', 'MVF-RESOLVE')
            ->assertJsonPath('data.target_url', 'https://instagram.com/mivafid');
    }

    public function test_public_redirect_increments_scan_count_and_redirects_302(): void
    {
        $qr = ManagedQrCode::create([
            'code' => 'MVF-SCAN1',
            'batch_id' => 'LOT-TEST',
            'status' => 'assigned',
            'target_url' => 'https://google.com',
            'scan_count' => 0,
        ]);

        $response = $this->get('/q/MVF-SCAN1');

        $response->assertStatus(302);
        $response->assertRedirect('https://google.com');

        $qr->refresh();
        $this->assertEquals(1, $qr->scan_count);
        $this->assertNotNull($qr->last_scanned_at);
    }

    public function test_unassigned_qr_redirects_to_mivafid_app(): void
    {
        $qr = ManagedQrCode::create([
            'code' => 'MVF-UNASSIGNED',
            'batch_id' => 'LOT-TEST',
            'status' => 'unassigned',
        ]);

        $response = $this->get('/q/MVF-UNASSIGNED');

        $response->assertStatus(302);
        $this->assertStringContainsString('/#/q/MVF-UNASSIGNED', $response->headers->get('Location'));
    }
}
