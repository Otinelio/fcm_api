<?php

namespace Tests\Feature\Auth;

use App\Models\Restaurant;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class MerchantPreAuthOnboardingTest extends TestCase
{
    use RefreshDatabase;

    public function test_validate_step1_succeeds_with_unique_business_info(): void
    {
        $response = $this->postJson('/api/auth/merchant/validate-step1', [
            'name' => 'Chez Maman',
            'category' => 'Restaurant',
            'phone' => '+228 90112233',
        ]);

        $response->assertOk()
            ->assertJson(['valid' => true]);
    }

    public function test_validate_step1_rejects_duplicate_name_and_phone(): void
    {
        Restaurant::create([
            'email' => 'existing@example.com',
            'password' => 'Secret1234',
            'name' => 'Chez Maman',
            'category' => 'Restaurant',
            'phone' => '+228 90112233',
        ]);

        $response = $this->postJson('/api/auth/merchant/validate-step1', [
            'name' => 'Chez Maman',
            'category' => 'Restaurant',
            'phone' => '+228 90112233',
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['name', 'phone']);
    }

    public function test_register_persists_business_info_atomically(): void
    {
        $response = $this->postJson('/api/auth/merchant/register', [
            'email' => 'new@example.com',
            'password' => 'Secret1234',
            'business_info' => [
                'name' => 'Boulangerie Soleil',
                'category' => 'Pâtisserie',
                'phone' => '+228 90445566',
                'whatsapp' => '+22890445566',
            ],
        ]);

        $response->assertCreated()
            ->assertJsonPath('restaurant.name', 'Boulangerie Soleil')
            ->assertJsonPath('restaurant.phone', '+228 90445566')
            ->assertJsonPath('restaurant.has_business_info', true);

        $this->assertDatabaseHas('restaurants', [
            'email' => 'new@example.com',
            'name' => 'Boulangerie Soleil',
            'phone' => '+228 90445566',
        ]);
    }

    public function test_register_rolls_back_when_business_info_phone_is_duplicate(): void
    {
        Restaurant::create([
            'email' => 'existing@example.com',
            'password' => 'Secret1234',
            'name' => 'Autre Commerce',
            'category' => 'Café',
            'phone' => '+228 90445566',
        ]);

        $response = $this->postJson('/api/auth/merchant/register', [
            'email' => 'new@example.com',
            'password' => 'Secret1234',
            'business_info' => [
                'name' => 'Boulangerie Soleil',
                'category' => 'Pâtisserie',
                'phone' => '+228 90445566',
            ],
        ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['business_info.phone']);

        $this->assertDatabaseMissing('restaurants', [
            'email' => 'new@example.com',
        ]);
    }
}
