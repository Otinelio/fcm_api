<?php

namespace App\Console\Commands;

use App\Mail\OtpCodeMail;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;
use Throwable;

class TestOtpSmtpCommand extends Command
{
    protected $signature = 'otp:test-smtp {email : Adresse e-mail destinataire du test}';

    protected $description = 'Teste la connexion SMTP et envoie un e-mail OTP de vérification sans exposer de secrets.';

    public function handle(): int
    {
        $email = trim((string) $this->argument('email'));
        $mailer = (string) config('mail.default');
        $host = (string) config("mail.mailers.{$mailer}.host");
        $port = (int) config("mail.mailers.{$mailer}.port");
        $scheme = (string) (config("mail.mailers.{$mailer}.scheme") ?? 'default');
        $timeout = (string) (config("mail.mailers.{$mailer}.timeout") ?? 'null');
        $fromAddress = (string) config('mail.from.address');
        $fromName = (string) config('mail.from.name');

        $this->info("Configuration Mail active : mailer={$mailer}, host={$host}:{$port}, scheme={$scheme}, timeout={$timeout}s, from={$fromName} <{$fromAddress}>");

        $start = microtime(true);
        try {
            Mail::to($email)->send(new OtpCodeMail('123456'));
            $ms = round((microtime(true) - $start) * 1000);
            $this->info("SUCCÈS ({$ms} ms) : e-mail OTP de test envoyé à {$email}.");

            return self::SUCCESS;
        } catch (Throwable $e) {
            $ms = round((microtime(true) - $start) * 1000);
            $this->error("ÉCHEC ({$ms} ms) : {$e->getMessage()}");

            return self::FAILURE;
        }
    }
}
