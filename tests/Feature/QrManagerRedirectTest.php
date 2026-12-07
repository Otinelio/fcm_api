<?php

namespace Tests\Feature;

use App\Models\ManagedQrCode;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class QrManagerRedirectTest extends TestCase
{
    use RefreshDatabase;

    public function test_unassigned_qr_redirects_directly_to_client_app(): void
    {
        $qr = ManagedQrCode::create([
            'code' => 'MVF-TEST',
            'batch_id' => 'LOT-1',
            'status' => 'unassigned',
        ]);

        $response = $this->get("/q/{$qr->code}");

        $response->assertRedirect('https://miva-fid-client.vercel.app');
    }

    public function test_assigned_qr_redirects_to_target_url(): void
    {
        $qr = ManagedQrCode::create([
            'code' => 'MVF-LIVE',
            'batch_id' => 'LOT-1',
            'status' => 'assigned',
            'target_url' => 'https://example.com/menu',
        ]);

        $response = $this->get("/q/{$qr->code}");

        $response->assertRedirect('https://example.com/menu');
    }
}
