<?php

namespace Tests\Feature\Merchant;

use App\Models\Client;
use App\Models\NotificationCampaign;
use App\Models\NotificationLog;
use App\Models\Restaurant;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

class CampaignIndexTest extends TestCase
{
    use RefreshDatabase;

    private function restaurantWithToken(): array
    {
        $restaurant = Restaurant::create([
            'name' => 'Chez Awa',
            'category' => 'Restaurant',
            'email' => 'commerce@example.com',
            'password' => bcrypt('password123'),
        ]);
        $token = $restaurant->createToken('merchant-app')->plainTextToken;

        return [$restaurant, $token];
    }

    public function test_index_paginates_campaigns_and_avoids_log_subqueries(): void
    {
        [$restaurant, $token] = $this->restaurantWithToken();

        $client = Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => 'Ali',
            'last_name' => 'Koné',
            'phone' => '+2250700000001',
        ]);

        for ($i = 1; $i <= 25; $i++) {
            $campaign = NotificationCampaign::create([
                'restaurant_id' => $restaurant->id,
                'title' => "Campagne {$i}",
                'message' => "Message {$i}",
                'kind' => 'manual',
                'target' => [
                    'recipient_type' => 'all',
                    'recipients_count' => 1,
                    'recipient_client_ids' => [$client->id],
                ],
                'sent_at' => now()->subMinutes(26 - $i),
                'status' => 'sent',
            ]);

            NotificationLog::create([
                'notification_campaign_id' => $campaign->id,
                'client_id' => $client->id,
                'channel' => 'push',
                'status' => 'sent',
                'sent_at' => now(),
            ]);
        }

        DB::enableQueryLog();
        $resPage1 = $this->withToken($token)->getJson('/api/merchant/campaigns?page=1&limit=20');
        $queries = DB::getQueryLog();
        DB::disableQueryLog();

        $resPage1->assertOk()
            ->assertJsonCount(20, 'campaigns')
            ->assertJsonPath('meta.current_page', 1)
            ->assertJsonPath('meta.last_page', 2)
            ->assertJsonPath('meta.total', 25)
            ->assertJsonPath('meta.has_more', true);

        // Vérifier qu'aucune sous-requête sur notification_logs n'est exécutée sur index()
        foreach ($queries as $q) {
            $this->assertStringNotContainsString('notification_logs', $q['query']);
        }

        $resPage2 = $this->withToken($token)->getJson('/api/merchant/campaigns?page=2&limit=20');
        $resPage2->assertOk()
            ->assertJsonCount(5, 'campaigns')
            ->assertJsonPath('meta.current_page', 2)
            ->assertJsonPath('meta.has_more', false);

        // Vérifier que show() charge bien les compteurs détaillés
        $firstId = $resPage1->json('campaigns.0.id');
        $this->withToken($token)
            ->getJson("/api/merchant/campaigns/{$firstId}")
            ->assertOk()
            ->assertJsonPath('campaign.delivered_count', 1)
            ->assertJsonPath('campaign.failed_count', 0);
    }
}
