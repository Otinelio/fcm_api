<?php

namespace Tests\Feature\Auth;

use App\Models\Restaurant;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

/**
 * `RestaurantAuthController::forgotPassword/verifyResetOtp/resetPassword`
 * acceptent désormais `phone` OU `email`, comme `ClientAuthController` — la
 * version marchand était restée email-only depuis son introduction.
 */
class RestaurantForgotPasswordTest extends TestCase
{
    use RefreshDatabase;

    private function restaurant(array $overrides = []): Restaurant
    {
        return Restaurant::create(array_merge([
            'name' => 'Chez Awa',
            'category' => 'Restaurant',
            'email' => 'commerce@example.com',
            'phone' => '+22890000001',
            'password' => bcrypt('secret123'),
        ], $overrides));
    }

    public function test_forgot_password_by_email_still_works(): void
    {
        $this->restaurant();

        config(['app.debug' => true]);
        $response = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ]);

        $response->assertOk();
        $this->assertNotEmpty($response->json('debug_otp'));
    }

    public function test_full_reset_flow_by_phone(): void
    {
        $restaurant = $this->restaurant();

        config(['app.debug' => true]);
        $forgot = $this->postJson('/api/auth/merchant/forgot-password', [
            'phone' => '+22890000001',
        ]);
        $forgot->assertOk();
        $otp = $forgot->json('debug_otp');

        $verify = $this->postJson('/api/auth/merchant/verify-otp', [
            'phone' => '+22890000001',
            'otp' => $otp,
        ]);
        $verify->assertOk();
        $resetToken = $verify->json('reset_token');
        $this->assertNotEmpty($resetToken);

        $reset = $this->postJson('/api/auth/merchant/reset-password', [
            'phone' => '+22890000001',
            'reset_token' => $resetToken,
            'password' => 'NewSecret123',
            'password_confirmation' => 'NewSecret123',
        ]);
        $reset->assertOk();

        $this->assertTrue(Hash::check('NewSecret123', $restaurant->fresh()->password));
    }

    public function test_forgot_password_requires_phone_or_email(): void
    {
        $response = $this->postJson('/api/auth/merchant/forgot-password', []);
        $response->assertStatus(422);
    }

    public function test_forgot_password_returns_neutral_ok_for_unknown_identifier_without_sending_otp(): void
    {
        $this->restaurant();
        config(['app.debug' => true]);

        $response = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'inconnu@example.com',
        ]);
        $response->assertOk()
            ->assertJsonMissingPath('debug_otp');

        $this->assertFalse(Cache::has('otp_reset_merchant_inconnu@example.com'));
    }

    public function test_full_reset_flow_by_email_is_case_insensitive(): void
    {
        $restaurant = $this->restaurant();
        config(['app.debug' => true]);

        $forgot = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => '  Commerce@Example.COM ',
        ]);
        $forgot->assertOk();
        $otp = $forgot->json('debug_otp');
        $this->assertNotEmpty($otp);

        $verify = $this->postJson('/api/auth/merchant/verify-otp', [
            'email' => 'commerce@example.com',
            'otp' => $otp,
        ]);
        $verify->assertOk();
        $resetToken = $verify->json('reset_token');

        $reset = $this->postJson('/api/auth/merchant/reset-password', [
            'email' => 'COMMERCE@example.com',
            'reset_token' => $resetToken,
            'password' => 'NewSecret123',
            'password_confirmation' => 'NewSecret123',
        ]);
        $reset->assertOk();

        $this->assertTrue(Hash::check('NewSecret123', $restaurant->fresh()->password));
    }

    public function test_verify_otp_blocks_after_five_failed_attempts(): void
    {
        $this->withoutMiddleware(\Illuminate\Routing\Middleware\ThrottleRequests::class);
        $this->restaurant();
        config(['app.debug' => true]);

        $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ])->assertOk();

        for ($i = 0; $i < 4; $i++) {
            $this->postJson('/api/auth/merchant/verify-otp', [
                'email' => 'commerce@example.com',
                'otp' => '000000',
            ])->assertStatus(400);
        }

        $this->postJson('/api/auth/merchant/verify-otp', [
            'email' => 'commerce@example.com',
            'otp' => '000000',
        ])->assertStatus(429);

        $this->assertFalse(Cache::has('otp_reset_merchant_commerce@example.com'));
    }

    public function test_oauth_restaurant_cannot_use_forgot_password(): void
    {
        $this->restaurant(['oauth_provider' => 'google', 'password' => null]);

        $response = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ]);
        $response->assertStatus(403);
    }

    public function test_reset_password_rejects_expired_or_wrong_token(): void
    {
        $this->restaurant();
        Cache::put('reset_token_merchant_+22890000001', 'the-real-token', now()->addMinutes(15));

        $response = $this->postJson('/api/auth/merchant/reset-password', [
            'phone' => '+22890000001',
            'reset_token' => 'wrong-token',
            'password' => 'NewSecret123',
            'password_confirmation' => 'NewSecret123',
        ]);
        $response->assertStatus(400);
    }
}
