<?php

return [
    'google' => [
        'enabled' => (bool) env('GOOGLE_WALLET_ENABLED', false),
        'issuer_id' => (string) env('GOOGLE_WALLET_ISSUER_ID', ''),
        'service_account_path' => (string) env(
            'GOOGLE_WALLET_SA_PATH',
            storage_path('app/keys/google-wallet-sa.json')
        ),
        'origins' => array_values(array_filter(array_map(
            fn (string $origin): string => rtrim(trim($origin), '/'),
            explode(',', (string) env('GOOGLE_WALLET_ORIGINS', 'https://miva-fid-app.vercel.app'))
        ))),
        'default_logo_url' => (string) env(
            'GOOGLE_WALLET_DEFAULT_LOGO_URL',
            'https://miva-fid-app.vercel.app/icons/Icon-512.png'
        ),
    ],
];

