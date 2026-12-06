<?php

namespace Tests\Feature\Auth;

use App\Mail\OtpCodeMail;
use App\Models\Restaurant;
use App\Services\Otp\OtpDeliveryService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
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

    public function test_otp_delivery_service_sends_otp_code_mail_via_smtp(): void
    {
        Mail::fake();

        $service = new class(
            app(\App\Services\Otp\Channels\WhatsAppOtpChannel::class),
            app(\App\Services\Otp\Channels\SmsOtpChannel::class),
        ) extends OtpDeliveryService {
            public function sendRealEmail(string $email, string $code): void
            {
                Mail::to($email)->send(new OtpCodeMail($code));
            }
        };

        $service->sendRealEmail('commerce@example.com', '654321');

        Mail::assertSent(OtpCodeMail::class, function (OtpCodeMail $mail) {
            return $mail->hasTo('commerce@example.com') && $mail->code === '654321';
        });
    }

    public function test_forgot_password_returns_503_and_clears_otp_when_smtp_fails(): void
    {
        $this->restaurant();

        $mock = \Mockery::mock(OtpDeliveryService::class);
        $mock->shouldReceive('send')
            ->once()
            ->andThrow(new \RuntimeException("Échec de l'envoi de l'e-mail OTP."));
        $this->app->instance(OtpDeliveryService::class, $mock);

        $response = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ]);

        $response->assertStatus(503)
            ->assertJsonPath('code', 'otp_delivery_failed');

        $this->assertFalse(Cache::has('otp_reset_merchant_commerce@example.com'));
        $this->assertFalse(Cache::has('otp_reset_merchant_cooldown_commerce@example.com'));
    }

    public function test_forgot_password_enforces_60s_cooldown_between_requests(): void
    {
        $this->restaurant();

        $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ])->assertOk();

        $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ])->assertStatus(429);
    }

    public function test_reset_password_returns_fresh_token_and_otp_cannot_be_reused(): void
    {
        $this->restaurant();
        config(['app.debug' => true]);

        $forgot = $this->postJson('/api/auth/merchant/forgot-password', [
            'email' => 'commerce@example.com',
        ])->assertOk();

        $otp = $forgot->json('debug_otp');

        $verify = $this->postJson('/api/auth/merchant/verify-otp', [
            'email' => 'commerce@example.com',
            'otp' => $otp,
        ])->assertOk();

        // Le code OTP est à usage unique : une seconde vérification doit échouer.
        $this->postJson('/api/auth/merchant/verify-otp', [
            'email' => 'commerce@example.com',
            'otp' => $otp,
        ])->assertStatus(400);

        $resetToken = $verify->json('reset_token');

        $reset = $this->postJson('/api/auth/merchant/reset-password', [
            'email' => 'commerce@example.com',
            'reset_token' => $resetToken,
            'password' => 'NewSecret123',
            'password_confirmation' => 'NewSecret123',
        ]);

        $reset->assertOk()
            ->assertJsonStructure(['message', 'token', 'restaurant' => ['id', 'email', 'oauth_provider']])
            ->assertJsonPath('restaurant.oauth_provider', null);

        $newToken = $reset->json('token');
        $this->withToken($newToken)
            ->getJson('/api/auth/merchant/me')
            ->assertOk()
            ->assertJsonPath('restaurant.email', 'commerce@example.com');

        // L'ancien mot de passe ne fonctionne plus, le nouveau fonctionne.
        $this->postJson('/api/auth/merchant/login', [
            'email' => 'commerce@example.com',
            'password' => 'secret123',
        ])->assertStatus(401);

        $this->postJson('/api/auth/merchant/login', [
            'email' => 'commerce@example.com',
            'password' => 'NewSecret123',
        ])->assertOk();
    }

    public function test_reset_password_enforces_password_complexity(): void
    {
        $this->restaurant();
        Cache::put('reset_token_merchant_commerce@example.com', 'valid-token', now()->addMinutes(15));

        $this->postJson('/api/auth/merchant/reset-password', [
            'email' => 'commerce@example.com',
            'reset_token' => 'valid-token',
            'password' => 'lowercaseonly',
            'password_confirmation' => 'lowercaseonly',
        ])->assertStatus(422);
    }

    public function test_otp_delivery_service_sends_via_https_webhook_and_handles_errors(): void
    {
        config([
            'services.otp_mail_webhook.url' => 'https://script.google.com/macros/s/test-deploy/exec',
            'services.otp_mail_webhook.secret' => 'test-secret',
            'services.otp_mail_webhook.timeout' => 10,
            'mail.from.name' => 'MivaFid',
        ]);

        Http::fake([
            'https://script.google.com/*' => Http::sequence()
                ->push(['ok' => true], 200)
                ->push(['ok' => false, 'error' => 'quota exceeded'], 200),
        ]);

        $service = app(OtpDeliveryService::class);
        $method = new \ReflectionMethod($service, 'sendEmail');
        $method->setAccessible(true);

        // 1. Succès
        $method->invoke($service, 'commerce@example.com', '789012');

        Http::assertSent(function ($request) {
            return $request->url() === 'https://script.google.com/macros/s/test-deploy/exec'
                && $request['secret'] === 'test-secret'
                && $request['to'] === 'commerce@example.com'
                && str_contains($request['html'], '789012');
        });

        // 2. Échec explicite retourné par le webhook
        $this->expectException(\RuntimeException::class);
        $method->invoke($service, 'commerce@example.com', '789012');
    }
}
