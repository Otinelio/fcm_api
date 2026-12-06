<?php

return [

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    // Relais HTTPS (Google Apps Script) pour contourner le blocage SMTP sur Railway
    'otp_mail_webhook' => [
        'url' => env('OTP_MAIL_WEBHOOK_URL'),
        'secret' => env('OTP_MAIL_WEBHOOK_SECRET'),
        'timeout' => (int) env('OTP_MAIL_WEBHOOK_TIMEOUT', 15),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    // Communications unifiées via Zavu.dev (SMS, WhatsApp, Email)
    'zavu' => [
        'api_key' => env('ZAVU_API_KEY'),
        'sender_id' => env('ZAVU_SENDER_ID'),
        'whatsapp_template' => env('ZAVU_WHATSAPP_TEMPLATE', 'otp_verification'),
        'from_email' => env('ZAVU_FROM_EMAIL', 'no-reply@mivafid.com'),
        'force_delivery' => (bool) env('ZAVU_FORCE_DELIVERY', false),
    ],

    // Envoi OTP par SMS via Africa's Talking (repli alternatif)
    'africastalking' => [
        'username' => env('AFRICASTALKING_USERNAME'),
        'api_key' => env('AFRICASTALKING_API_KEY'),
        'sender_id' => env('AFRICASTALKING_SENDER_ID'),
    ],

    // Envoi OTP par WhatsApp (canal prioritaire pour un numéro de téléphone)
    // via 360dialog (BSP Cloud API) — voir
    // `App\Services\Otp\Channels\WhatsAppOtpChannel`.
    'dialog360' => [
        'api_key' => env('DIALOG360_API_KEY'),
        // Nom du modèle "Authentification" approuvé côté WhatsApp Business Manager.
        'otp_template' => env('DIALOG360_OTP_TEMPLATE', 'otp_verification'),
        'template_lang' => env('DIALOG360_TEMPLATE_LANG', 'fr'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],
    'firebase' => [
        // Doit être le projet Firebase qui a émis les id_token de l'app mobile
        // (celui de son google-services.json). Un projet différent ici et le
        // jeton est rejeté avec « Token Firebase invalide ».
        'project_id' => env('FIREBASE_PROJECT_ID', ''),

        // URL du frontend PWA — utilisée comme base pour les icônes de
        // fallback dans les push Web (voir FcmService::buildWebpushPayload).
        'frontend_url' => env('FIREBASE_FRONTEND_URL', 'https://miva-fid-app.vercel.app'),

        // Chemin du compte de service (FCM) ou contenu JSON/base64 via env.
        'credentials' => (function () {
            if ($json = env('FIREBASE_CREDENTIALS_JSON')) {
                $decoded = json_decode($json, true);
                if (! is_array($decoded) && ($base64 = base64_decode($json, true))) {
                    $decoded = json_decode($base64, true);
                }
                if (is_array($decoded)) {
                    return $decoded;
                }
            }

            $path = env('FIREBASE_CREDENTIALS', 'storage/app/firebase/service-account.json');

            return str_starts_with($path, '/') ? $path : base_path($path);
        })(),

        // Tolérance d'horloge à la vérification des id_token. Un serveur qui
        // dérive de quelques secondes rejetterait sinon des jetons valides
        // avec « token used too early ».
        'leeway' => (int) env('FIREBASE_TOKEN_LEEWAY', 60),
    ],

    // ── OAuth Providers (validation de tokens côté serveur) ──────────
    'google' => [
        'client_id' => env('GOOGLE_CLIENT_ID'),
    ],

    'apple' => [
        'client_id' => env('APPLE_CLIENT_ID'), // Bundle ID iOS
    ],

    'campaigns' => [
        // Coupure temporaire de la plage d'envoi 8h-20h (`CampaignThrottle`)
        // pour tests manuels — remettre à `true` (ou retirer la variable)
        // une fois les tests terminés.
        'send_window_enabled' => (bool) env('CAMPAIGN_SEND_WINDOW_ENABLED', true),
    ],

    'loyalty' => [
        'max_scans_per_hour' => (int) env('LOYALTY_MAX_SCANS_PER_HOUR', 3),
        'max_purchase_amount' => (float) env('LOYALTY_MAX_PURCHASE_AMOUNT', 500000),
    ],

    // Chemin URL sécurisé du panneau Filament (remplace /admin)
    'filament' => [
        'path' => env('FILAMENT_PATH', 'miva-hq-9x4k'),
    ],

];
