<?php

namespace App\Services\Otp;

use App\Mail\OtpCodeMail;
use App\Services\Otp\Channels\SmsOtpChannel;
use App\Services\Otp\Channels\WhatsAppOtpChannel;
use App\Services\Otp\Channels\ZavuEmailChannel;
use App\Services\Otp\Channels\ZavuWhatsAppChannel;
use Illuminate\Support\Facades\App;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Throwable;

/**
 * Point d'entrée unique pour l'envoi d'un code OTP.
 *
 * Pour les numéros de téléphone, envoi direct par SMS via Zavu.dev (SmsOtpChannel)
 * avec repli sur Africa's Talking si besoin.
 */
class OtpDeliveryService
{
    public function __construct(
        private readonly WhatsAppOtpChannel $whatsapp,
        private readonly SmsOtpChannel $sms,
        private readonly ?ZavuWhatsAppChannel $zavuWhatsapp = null,
        private readonly ?ZavuEmailChannel $zavuEmail = null,
    ) {}

    private function zavuMail(): ZavuEmailChannel
    {
        return $this->zavuEmail ?? app(ZavuEmailChannel::class);
    }

    public function send(string $identifier, string $code): void
    {
        if (str_contains($identifier, '@')) {
            if (App::environment('testing')) {
                return;
            }
            $this->sendEmail($identifier, $code);

            return;
        }

        if ($this->shouldSkipRealDelivery()) {
            return;
        }

        // Envoi SMS direct via Zavu.dev (avec fallback Africa's Talking)
        $this->sms->send($identifier, $code);
    }

    /** `protected` : surchargé dans les tests unitaires ou contourné si ZAVU_FORCE_DELIVERY=true en dev local. */
    protected function shouldSkipRealDelivery(): bool
    {
        if (App::environment('testing')) {
            return true;
        }

        if (config('services.zavu.force_delivery')) {
            return false;
        }

        return (bool) config('app.debug');
    }

    private function sendEmail(string $email, string $code): void
    {
        $webhookUrl = trim((string) config('services.otp_mail_webhook.url', ''));
        if ($webhookUrl !== '') {
            $this->sendEmailViaWebhook($webhookUrl, $email, $code);

            return;
        }

        try {
            Mail::to($email)->send(new OtpCodeMail($code));
        } catch (Throwable $e) {
            Log::error("OtpDeliveryService: échec envoi email OTP SMTP à {$email}.", [
                'exception' => $e->getMessage(),
            ]);

            throw new \RuntimeException("Échec de l'envoi de l'e-mail OTP.", 0, $e);
        }
    }

    private function sendEmailViaWebhook(string $url, string $email, string $code): void
    {
        try {
            $html = (new OtpCodeMail($code))->render();
            $timeout = max(5, (int) config('services.otp_mail_webhook.timeout', 15));

            $response = Http::timeout($timeout)
                ->acceptJson()
                ->post($url, [
                    'secret' => (string) config('services.otp_mail_webhook.secret', ''),
                    'to' => $email,
                    'subject' => 'Votre code de vérification Miva Fid',
                    'html' => $html,
                    'from_name' => (string) config('mail.from.name', 'MivaFid'),
                ]);

            if (! $response->successful()) {
                Log::error("OtpDeliveryService: webhook HTTP {$response->status()} pour {$email}.");
                throw new \RuntimeException("Échec du relais e-mail OTP (HTTP {$response->status()}).");
            }

            $json = $response->json();
            if (is_array($json) && array_key_exists('ok', $json) && $json['ok'] !== true) {
                $err = (string) ($json['error'] ?? 'erreur inconnue');
                Log::error("OtpDeliveryService: webhook a refusé l'envoi pour {$email} ({$err}).");
                throw new \RuntimeException("Échec du relais e-mail OTP ({$err}).");
            }
        } catch (Throwable $e) {
            if ($e instanceof \RuntimeException) {
                throw $e;
            }
            Log::error("OtpDeliveryService: exception webhook OTP pour {$email}.", [
                'exception' => $e->getMessage(),
            ]);

            throw new \RuntimeException("Échec de l'envoi de l'e-mail OTP.", 0, $e);
        }
    }
}
