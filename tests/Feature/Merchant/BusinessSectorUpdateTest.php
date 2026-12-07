<?php

namespace Tests\Feature\Merchant;

use App\Models\Restaurant;
use App\Models\StaffUser;
use App\Support\BusinessSectors;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BusinessSectorUpdateTest extends TestCase
{
    use RefreshDatabase;

    public function test_merchant_can_save_all_nine_business_sectors(): void
    {
        $restaurant = Restaurant::create([
            'name' => 'Chez Awa',
            'category' => 'Pâtisserie',
            'email' => 'awa@example.com',
            'password' => bcrypt('secret123'),
        ]);

        $admin = StaffUser::create([
            'restaurant_id' => $restaurant->id,
            'name' => 'Awa',
            'email' => 'awa@example.com',
            'password' => 'secret123',
            'role' => 'admin',
        ]);

        $token = $restaurant->createToken("staff:{$admin->id}", ["staff:{$admin->id}"])->plainTextToken;

        $this->assertCount(9, BusinessSectors::ALL);

        foreach (BusinessSectors::ALL as $sector) {
            $response = $this->withHeader('Authorization', "Bearer {$token}")
                ->putJson('/api/auth/merchant/profile', [
                    'name' => 'Chez Awa',
                    'category' => $sector,
                    'phone' => '+22890000099',
                ]);

            $response->assertOk()
                ->assertJsonPath('restaurant.category', $sector);

            $this->assertDatabaseHas('restaurants', [
                'id' => $restaurant->id,
                'category' => $sector,
            ]);
        }
    }

    public function test_historical_category_is_preserved_in_filament_options_and_updates(): void
    {
        $restaurant = Restaurant::create([
            'name' => 'Maison Kofi',
            'category' => 'Salon de coiffure',
            'email' => 'kofi@example.com',
            'password' => bcrypt('secret123'),
        ]);

        $admin = StaffUser::create([
            'restaurant_id' => $restaurant->id,
            'name' => 'Kofi',
            'email' => 'kofi@example.com',
            'password' => 'secret123',
            'role' => 'admin',
        ]);

        $token = $restaurant->createToken("staff:{$admin->id}", ["staff:{$admin->id}"])->plainTextToken;

        $options = BusinessSectors::optionsFor($restaurant->category);
        $this->assertArrayHasKey('Salon de coiffure', $options);
        $this->assertCount(10, $options);

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->putJson('/api/auth/merchant/profile', [
                'name' => 'Maison Kofi Deluxe',
                'category' => 'Salon de coiffure',
                'phone' => '+22890000088',
            ]);

        $response->assertOk()
            ->assertJsonPath('restaurant.name', 'Maison Kofi Deluxe')
            ->assertJsonPath('restaurant.category', 'Salon de coiffure');
    }
}
