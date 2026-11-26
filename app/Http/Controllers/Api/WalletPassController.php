<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\LoyaltyCard;
use App\Services\Wallet\GoogleWalletService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WalletPassController extends Controller
{
    public function __construct(
        private readonly GoogleWalletService $googleWallet,
    ) {}

    /**
     * GET /api/loyalty-cards/{loyaltyCard}/wallet-pass?platform=google
     *
     * Retourne l'URL officielle `https://pay.google.com/gp/v/save/<JWT>` pour
     * ajouter la carte du client authentifié dans Google Wallet.
     */
    public function show(Request $request, LoyaltyCard $loyaltyCard): JsonResponse
    {
        if ((int) $loyaltyCard->client_id !== (int) $request->user()->id) {
            abort(403, 'Accès refusé à cette carte de fidélité.');
        }

        $platform = strtolower((string) $request->query('platform', 'google'));

        if ($platform !== 'google') {
            return response()->json([
                'message' => 'Seul Google Wallet est supporté pour le moment.',
            ], 501);
        }

        if (! $this->googleWallet->isConfigured()) {
            return response()->json([
                'message' => 'Google Wallet n\'est pas encore activé sur ce serveur.',
            ], 501);
        }

        $url = $this->googleWallet->createSaveUrl($loyaltyCard);

        return response()->json([
            'platform' => 'google',
            'url' => $url,
        ]);
    }
}

