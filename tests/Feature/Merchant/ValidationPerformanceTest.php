<?php

namespace Tests\Feature\Merchant;

use App\Models\Client;
use App\Models\LoyaltyCard;
use App\Models\LoyaltyProgram;
use App\Models\Restaurant;
use App\Models\StaffUser;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

class ValidationPerformanceTest extends TestCase
{
    use RefreshDatabase;

    public function test_stamp_and_reward_unlock_query_count_and_latency(): void
    {
        $restaurant = Restaurant::create([
            'name' => 'Test Resto',
            'category' => 'Restauration',
            'email' => 'perf@test.tg',
            'password' => bcrypt('secret'),
        ]);

        $program = LoyaltyProgram::create([
            'restaurant_id' => $restaurant->id,
            'type' => 'stamps',
            'name' => 'Tampons',
            'is_active' => true,
            'config' => [
                'goal' => 2,
                'reward_description' => 'Café offert',
            ],
        ]);

        $client = Client::create([
            'uuid' => (string) Str::uuid(),
            'first_name' => 'Awa',
            'last_name' => 'Kofi',
            'phone' => '+22890001122',
            'email' => 'client@test.tg',
            'password' => bcrypt('secret'),
        ]);

        $card = LoyaltyCard::create([
            'client_id' => $client->id,
            'restaurant_id' => $restaurant->id,
            'loyalty_program_id' => $program->id,
            'card_code' => 'CARD01',
            'qr_token' => 'QR01',
            'status' => 'active',
            'progress' => ['stamps_current' => 0],
        ]);

        $staff = StaffUser::create([
            'restaurant_id' => $restaurant->id,
            'name' => 'Admin',
            'email' => 'admin@test.tg',
            'password' => 'secret',
            'role' => 'admin',
        ]);

        $token = $restaurant->createToken("staff:{$staff->id}", ["staff:{$staff->id}"])->plainTextToken;

        // 1st stamp (no reward unlocked yet)
        DB::flushQueryLog();
        DB::enableQueryLog();
        $t0 = microtime(true);
        $r1 = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/merchant/clients/{$card->id}/stamps");
        $ms1 = round((microtime(true) - $t0) * 1000, 2);
        $q1 = count(DB::getQueryLog());

        // 2nd stamp (unlocks reward)
        DB::flushQueryLog();
        $t1 = microtime(true);
        $r2 = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/merchant/clients/{$card->id}/stamps");
        $ms2 = round((microtime(true) - $t1) * 1000, 2);
        $q2 = count(DB::getQueryLog());

        $r1->assertOk();
        $r2->assertOk()->assertJsonPath('reward_unlocked', true);

        file_put_contents(
            '/tmp/mivafid_perf.txt',
            "stamp_only: queries={$q1} time_ms={$ms1} | stamp_unlock: queries={$q2} time_ms={$ms2}\n",
            FILE_APPEND
        );
    }
}
