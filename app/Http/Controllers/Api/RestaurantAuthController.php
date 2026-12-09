<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ForgotPasswordRestaurantRequest;
use App\Http\Requests\Auth\LoginRestaurantRequest;
use App\Http\Requests\Auth\RegisterRestaurantRequest;
use App\Http\Requests\Auth\ResetPasswordRestaurantRequest;
use App\Http\Requests\Auth\SocialLoginRequest;
use App\Http\Requests\Auth\UpdateBusinessInfoRequest;
use App\Http\Requests\Auth\UpdateLogoRequest;
use App\Http\Requests\Auth\ValidateMerchantStep1Request;
use App\Http\Requests\Auth\VerifyResetOtpRestaurantRequest;
use App\Models\Restaurant;
use App\Services\Auth\SocialAuthService;
use App\Services\Otp\OtpDeliveryService;
use App\Support\CurrentActor;
use App\Support\RestaurantPayload;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use MatanYadaev\EloquentSpatial\Objects\Point;

class RestaurantAuthController extends Controller
{
    private const DEFAULT_NOTIFICATION_PREFERENCES = [
        'new_client' => true,
        'reward' => true,
        'low_sms' => true,
        'weekly_report' => false,
        'promotions' => false,
    ];

    public function __construct(
        private readonly SocialAuthService $socialAuth,
    ) {}

    // ─────────────────────────────────────────────────────────
    // Register (email + password) — étape "Inscription"
    // ─────────────────────────────────────────────────────────

    /**
     * POST /api/auth/merchant/validate-step1
     *
     * Pré-valide les informations du commerce (nom unique, catégorie, téléphone unique)
     * avant de laisser le marchand configurer son programme et créer son compte.
     */
    public function validateStep1(ValidateMerchantStep1Request $request): JsonResponse
    {
        return response()->json([
            'valid' => true,
            'message' => 'Informations du commerce valides.',
        ]);
    }

    /**
     * POST /api/auth/merchant/register
     */
    public function register(RegisterRestaurantRequest $request): JsonResponse
    {
        $businessInfo = $request->validated('business_info') ?? [];

        $restaurant = DB::transaction(function () use ($request, $businessInfo) {
            $legal = [];
            if ($request->boolean('terms_accepted') || $request->filled('terms_version')) {
                $legal['terms_version'] = (string) ($request->input('terms_version') ?: '1.0');
                $legal['terms_accepted_at'] = now();
            }
            if ($request->has('marketing_opt_in')) {
                $optIn = $request->boolean('marketing_opt_in');
                $legal['marketing_opt_in'] = $optIn;
                $legal['marketing_opt_in_at'] = $optIn ? now() : null;
            }

            return Restaurant::create(array_merge([
                'email' => $request->email,
                'password' => $request->password, // Cast 'hashed' dans le modèle
            ], $businessInfo, $legal));
        });

        $token = $restaurant->createToken('merchant-app')->plainTextToken;

        return response()->json([
            'message' => 'Inscription réussie.',
            'access_token' => $token,
            'token_type' => 'Bearer',
            'restaurant' => $this->restaurantData($restaurant, $request),
        ], 201);
    }

    // ─────────────────────────────────────────────────────────
    // Login (email + password)
    // ─────────────────────────────────────────────────────────

    /**
     * POST /api/auth/merchant/login
     */
    public function login(LoginRestaurantRequest $request): JsonResponse
    {
        $request->ensureIsNotRateLimited();

        $restaurant = Restaurant::where('email', $request->email)->first();

        if (! $restaurant) {
            $request->hitRateLimiter();

            return response()->json([
                'message' => 'Email ou mot de passe incorrect.',
            ], 401);
        }

        if ($restaurant->isOAuthUser()) {
            $request->hitRateLimiter();

            return response()->json([
                'message' => $restaurant->authMethodDeniedMessage(),
            ], 403);
        }

        if (! Hash::check($request->password, $restaurant->password)) {
            $request->hitRateLimiter();

            return response()->json([
                'message' => 'Email ou mot de passe incorrect.',
            ], 401);
        }

        $request->clearRateLimiter();

        $token = $restaurant->createToken('merchant-app')->plainTextToken;

        return response()->json([
            'message' => 'Connexion réussie.',
            'access_token' => $token,
            'token_type' => 'Bearer',
            'restaurant' => $this->restaurantData($restaurant, $request),
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Social Login (Google / Apple)
    // ─────────────────────────────────────────────────────────

    /**
     * POST /api/auth/merchant/social
     *
     * Reçoit un id_token du SDK Google/Apple côté Flutter, le valide côté
     * serveur, et retourne un token + le restaurant (nouveau ou existant).
     * `has_business_info` indique au front s'il faut router vers step1.
     */
    public function socialLogin(SocialLoginRequest $request): JsonResponse
    {
        try {
            $oauthData = $this->socialAuth->validateToken(
                $request->provider,
                $request->id_token,
            );
        } catch (\InvalidArgumentException $e) {
            return response()->json(['message' => $e->getMessage()], 401);
        }

        $action = $request->input('action', 'login');
        $allowCreation = ($action === 'signup');

        try {
            ['restaurant' => $restaurant, 'is_new' => $isNew] = $this->socialAuth->findOrCreateRestaurant(
                provider: $request->provider,
                oauthId: $oauthData['sub'],
                email: $oauthData['email'] ?? null,
                allowCreation: $allowCreation,
            );
        } catch (\InvalidArgumentException $e) {
            return response()->json(['message' => $e->getMessage()], 403);
        }

        $businessInfo = $request->validated('business_info') ?? [];
        $legal = [];
        if ($request->boolean('terms_accepted') || $request->filled('terms_version')) {
            $legal['terms_version'] = (string) ($request->input('terms_version') ?: '1.0');
            $legal['terms_accepted_at'] = now();
        }
        if ($request->has('marketing_opt_in')) {
            $optIn = $request->boolean('marketing_opt_in');
            $legal['marketing_opt_in'] = $optIn;
            $legal['marketing_opt_in_at'] = $optIn ? now() : null;
        }
        $updates = ($businessInfo !== [] && ($isNew || empty($restaurant->name)))
            ? array_merge($businessInfo, $legal)
            : $legal;
        if ($updates !== []) {
            DB::transaction(function () use ($restaurant, $updates) {
                $restaurant->update($updates);
            });
            $restaurant->refresh();
        }

        $token = $restaurant->createToken('merchant-app')->plainTextToken;

        return response()->json([
            'message' => $isNew ? 'Compte créé via '.$request->provider.'.' : 'Connexion réussie.',
            'access_token' => $token,
            'token_type' => 'Bearer',
            'restaurant' => $this->restaurantData($restaurant, $request),
        ], $isNew ? 201 : 200);
    }

    // ─────────────────────────────────────────────────────────
    // Business info (step1) — authentifié
    // ─────────────────────────────────────────────────────────

    /**
     * PUT /api/auth/merchant/profile
     */
    public function updateBusinessInfo(UpdateBusinessInfoRequest $request): JsonResponse
    {
        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        $data = collect($request->validated())->except(['latitude', 'longitude'])->all();
        if ($request->filled('latitude') && $request->filled('longitude')) {
            $data['location'] = new Point((float) $request->latitude, (float) $request->longitude);
        }

        $restaurant->update($data);

        return response()->json([
            'message' => 'Informations du commerce mises à jour.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    /**
     * POST /api/auth/merchant/profile/logo
     *
     * Upload (ou remplace) le logo du commerce.
     */
    public function uploadLogo(UpdateLogoRequest $request): JsonResponse
    {
        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        // Un ré-upload peut changer de format (png -> jpg) : on nettoie toute
        // ancienne extension avant d'écrire la nouvelle, sinon l'ancien fichier
        // reste orphelin sur le disque.
        $this->purgeLogoFiles($restaurant);

        $extension = $request->file('logo')->extension();
        $path = $request->file('logo')->storeAs('logos', "{$restaurant->uuid}.{$extension}", 'public');

        if ($path === false) {
            return response()->json([
                'message' => 'Échec de l\'enregistrement du logo. Réessayez.',
            ], 500);
        }

        // Chemin déterministe (logos/{uuid}.{ext}) : un ré-upload avec la même
        // extension produirait la même URL, servie en cache côté client sinon.
        $restaurant->update(['logo_url' => asset(Storage::url($path)).'?v='.now()->timestamp]);

        return response()->json([
            'message' => 'Logo mis à jour.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    /**
     * DELETE /api/auth/merchant/profile/logo
     */
    public function deleteLogo(Request $request): JsonResponse
    {
        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        $this->purgeLogoFiles($restaurant);
        $restaurant->update(['logo_url' => null]);

        return response()->json([
            'message' => 'Logo supprimé.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    /**
     * Supprime tous les fichiers logo connus pour ce restaurant, toutes
     * extensions confondues (utilisé avant un ré-upload et lors de la
     * suppression).
     */
    private function purgeLogoFiles(Restaurant $restaurant): void
    {
        foreach (['jpg', 'jpeg', 'png', 'webp'] as $ext) {
            Storage::disk('public')->delete("logos/{$restaurant->uuid}.{$ext}");
        }
    }

    /**
     * PUT /api/auth/merchant/plan
     *
     * Rattache le commerce à une formule de la table `plans`. Le paiement
     * n'est pas encore branché : le changement est direct.
     */
    public function updatePlan(Request $request): JsonResponse
    {
        $request->validate([
            'plan' => ['required', 'string', 'exists:plans,slug'],
        ]);

        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        $restaurant->update([
            'plan_id' => DB::table('plans')->where('slug', $request->plan)->value('id'),
        ]);

        return response()->json([
            'message' => 'Formule mise à jour.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Me / Logout
    // ─────────────────────────────────────────────────────────

    /**
     * GET /api/auth/merchant/me
     */
    public function me(Request $request): JsonResponse
    {
        /** @var Restaurant $restaurant */
        $restaurant = auth()->user();

        return response()->json([
            'restaurant' => $this->restaurantData($restaurant, $request),
        ]);
    }

    /**
     * POST /api/auth/merchant/logout
     */
    public function logout(): JsonResponse
    {
        /** @var Restaurant $restaurant */
        $restaurant = auth()->user();

        $restaurant->currentAccessToken()->delete();

        return response()->json([
            'message' => 'Déconnexion réussie.',
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Change Password (authenticated) — mirror ClientAuthController
    // ─────────────────────────────────────────────────────────

    /**
     * POST /api/auth/merchant/verify-password
     *
     * Vérifie que le mot de passe fourni correspond bien au mot de passe
     * actuel. Utilisé comme première étape du flux de changement de mot de
     * passe.
     */
    public function verifyPassword(Request $request): JsonResponse
    {
        $request->validate([
            'current_password' => 'required|string',
        ]);

        $actor = CurrentActor::resolve($request);
        $hashed = $actor->staffUser?->password ?? $request->user()->password;

        if (! Hash::check($request->current_password, $hashed)) {
            return response()->json([
                'message' => 'Le mot de passe est incorrect.',
                'valid' => false,
            ], 422);
        }

        return response()->json([
            'message' => 'Mot de passe vérifié.',
            'valid' => true,
        ]);
    }

    /**
     * PUT /api/auth/merchant/change-password
     *
     * Permet au marchand connecté de modifier son mot de passe.
     * Requiert : current_password, password, password_confirmation.
     */
    public function changePassword(Request $request): JsonResponse
    {
        $request->validate([
            'current_password' => 'required|string',
            'password' => 'required|string|min:8|confirmed',
        ]);

        $actor = CurrentActor::resolve($request);
        $target = $actor->staffUser ?? $request->user();

        if (! Hash::check($request->current_password, $target->password)) {
            return response()->json([
                'message' => 'Le mot de passe actuel est incorrect.',
            ], 422);
        }

        if (Hash::check($request->password, $target->password)) {
            return response()->json([
                'message' => 'Le nouveau mot de passe doit être différent de l\'actuel.',
            ], 422);
        }

        $target->update(['password' => Hash::make($request->password)]);

        return response()->json([
            'message' => 'Votre mot de passe a été modifié avec succès.',
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Email / Account deletion — authentifié, admin
    // ─────────────────────────────────────────────────────────

    /**
     * PUT /api/auth/merchant/email
     *
     * Change l'email du commerce. Exige le mot de passe actuel (les comptes
     * OAuth n'en ont pas : ils doivent passer par leur provider).
     */
    public function updateEmail(Request $request): JsonResponse
    {
        $request->validate([
            'email' => ['required', 'email', 'max:255', Rule::unique('restaurants', 'email')],
            'current_password' => ['required', 'string'],
        ], [
            'email.unique' => 'Cette adresse e-mail est déjà utilisée par un autre commerce.',
        ]);

        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        if (! Hash::check($request->current_password, (string) $restaurant->password)) {
            return response()->json([
                'message' => 'Le mot de passe actuel est incorrect.',
            ], 422);
        }

        $restaurant->update(['email' => $request->email]);

        return response()->json([
            'message' => 'Adresse e-mail mise à jour.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    /**
     * DELETE /api/auth/merchant/account
     *
     * Suppression SOFT du compte : la ligne reste en base (historique
     * fidélité conservé pour l'anti-fraude) mais tous les tokens sont
     * révoqués et le login devient impossible. Exige le mot de passe.
     */
    public function deleteAccount(Request $request): JsonResponse
    {
        $request->validate([
            'current_password' => ['required', 'string'],
        ]);

        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        if (! Hash::check($request->current_password, (string) $restaurant->password)) {
            return response()->json([
                'message' => 'Le mot de passe actuel est incorrect.',
            ], 422);
        }

        DB::transaction(function () use ($restaurant) {
            // Tous les tokens appartiennent au Restaurant (voir CurrentActor)
            // : cette révocation déconnecte aussi chaque membre de l'équipe.
            $restaurant->tokens()->delete();
            $restaurant->delete(); // SoftDeletes
        });

        return response()->json([
            'message' => 'Votre compte a été supprimé. Vos données de fidélité sont conservées de manière sécurisée.',
        ]);
    }

    /**
     * POST /api/auth/merchant/legal/accept
     *
     * Enregistre l'acceptation d'une nouvelle version des CGU / Politique de confidentialité.
     */
    public function acceptLegal(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'terms_version' => ['required', 'string', 'max:32'],
        ]);

        /** @var Restaurant $restaurant */
        $restaurant = $request->user();
        $restaurant->update([
            'terms_version' => $validated['terms_version'],
            'terms_accepted_at' => now(),
        ]);

        return response()->json([
            'message' => 'Acceptation enregistrée.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    /**
     * PUT /api/auth/merchant/notification-preferences
     *
     * Clés acceptées : `new_client`, `reward`, `low_sms`, `weekly_report`,
     * `promotions` (voir `notifications_screen.dart`) — seules celles
     * envoyées sont modifiées, les autres gardent leur valeur actuelle.
     */
    public function updateNotificationPreferences(Request $request): JsonResponse
    {
        $request->validate([
            'new_client' => ['sometimes', 'boolean'],
            'reward' => ['sometimes', 'boolean'],
            'low_sms' => ['sometimes', 'boolean'],
            'weekly_report' => ['sometimes', 'boolean'],
            'promotions' => ['sometimes', 'boolean'],
        ]);

        /** @var Restaurant $restaurant */
        $restaurant = $request->user();

        $restaurant->update([
            'notification_preferences' => [
                ...self::DEFAULT_NOTIFICATION_PREFERENCES,
                ...$restaurant->notification_preferences ?? [],
                ...$request->only(array_keys(self::DEFAULT_NOTIFICATION_PREFERENCES)),
            ],
        ]);

        return response()->json([
            'message' => 'Préférences mises à jour.',
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Password Recovery (OTP, même mécanisme que ClientAuthController)
    // ─────────────────────────────────────────────────────────

    /**
     * `phone` OU `email` — même choix que côté client (`ClientAuthController`),
     * validé par `required_without` dans les deux `FormRequest`.
     */
    public function forgotPassword(ForgotPasswordRestaurantRequest $request): JsonResponse
    {
        $identifier = $request->phone ?? $request->email;

        $restaurant = Restaurant::where(isset($request->phone) ? 'phone' : 'email', $identifier)->first();

        if (! $restaurant) {
            return response()->json([
                'message' => 'Si un compte existe avec cet identifiant, un code de réinitialisation a été envoyé.',
            ]);
        }

        if ($restaurant->isOAuthUser()) {
            return response()->json([
                'message' => $restaurant->authMethodDeniedMessage(),
            ], 403);
        }

        $otpTtlMinutes = max(1, (int) config('auth.otp_ttl_minutes', 10));
        $cooldownSeconds = max(10, (int) config('auth.otp_cooldown_seconds', 60));

        $cooldownKey = 'otp_reset_merchant_cooldown_'.$identifier;
        if (Cache::has($cooldownKey)) {
            return response()->json([
                'message' => 'Un code vient déjà d\'être envoyé. Veuillez patienter quelques secondes avant de réessayer.',
            ], 429);
        }

        $otp = (string) random_int(100000, 999999);
        $otpKey = 'otp_reset_merchant_'.$identifier;
        $attemptsKey = 'otp_reset_merchant_attempts_'.$identifier;

        Cache::put($otpKey, hash('sha256', $otp), now()->addMinutes($otpTtlMinutes));
        Cache::put($attemptsKey, 0, now()->addMinutes($otpTtlMinutes));

        try {
            app(OtpDeliveryService::class)->send($identifier, $otp);
        } catch (\Throwable $e) {
            Cache::forget($otpKey);
            Cache::forget($attemptsKey);

            return response()->json([
                'message' => "L'envoi du code de vérification par e-mail a échoué. Veuillez réessayer dans quelques instants.",
                'code' => 'otp_delivery_failed',
            ], 503);
        }

        Cache::put($cooldownKey, 1, now()->addSeconds($cooldownSeconds));

        $response = ['message' => 'Si un compte existe avec cet identifiant, un code de réinitialisation a été envoyé.'];

        if (config('app.debug')) {
            $response['debug_otp'] = $otp;
        }

        return response()->json($response);
    }

    public function verifyResetOtp(VerifyResetOtpRestaurantRequest $request): JsonResponse
    {
        $identifier = $request->phone ?? $request->email;
        $otpKey = 'otp_reset_merchant_'.$identifier;
        $attemptsKey = 'otp_reset_merchant_attempts_'.$identifier;

        $cachedHash = Cache::get($otpKey);
        if (! $cachedHash) {
            return response()->json([
                'code' => 'otp_expired',
                'message' => 'Le code de réinitialisation a expiré. Veuillez demander un nouveau code.',
            ], 400);
        }

        $attempts = (int) Cache::get($attemptsKey, 0);
        if ($attempts >= 5) {
            Cache::forget($otpKey);
            Cache::forget($attemptsKey);

            return response()->json([
                'code' => 'otp_too_many_attempts',
                'message' => 'Trop de tentatives. Veuillez demander un nouveau code.',
            ], 429);
        }

        if (! hash_equals($cachedHash, hash('sha256', $request->otp))) {
            $newAttempts = $attempts + 1;
            if ($newAttempts >= 5) {
                Cache::forget($otpKey);
                Cache::forget($attemptsKey);

                return response()->json([
                    'code' => 'otp_too_many_attempts',
                    'message' => 'Trop de tentatives. Veuillez demander un nouveau code.',
                ], 429);
            }

            Cache::put($attemptsKey, $newAttempts, now()->addMinutes((int) config('auth.otp_ttl_minutes', 10)));

            return response()->json([
                'code' => 'otp_invalid',
                'message' => 'Le code saisi est incorrect. Vérifiez-le et réessayez.',
            ], 400);
        }

        $resetToken = (string) Str::uuid();
        Cache::put('reset_token_merchant_'.$identifier, $resetToken, now()->addMinutes(15));
        Cache::forget($otpKey);
        Cache::forget($attemptsKey);

        return response()->json([
            'message' => 'Code vérifié avec succès.',
            'reset_token' => $resetToken,
        ]);
    }

    public function resetPassword(ResetPasswordRestaurantRequest $request): JsonResponse
    {
        $identifier = $request->phone ?? $request->email;
        $cachedToken = Cache::get('reset_token_merchant_'.$identifier);

        if (! $cachedToken || $cachedToken !== $request->reset_token) {
            return response()->json([
                'code' => 'reset_session_expired',
                'message' => 'La session de réinitialisation a expiré. Veuillez recommencer.',
            ], 400);
        }

        $restaurant = Restaurant::where(isset($request->phone) ? 'phone' : 'email', $identifier)->firstOrFail();

        if ($restaurant->isOAuthUser()) {
            return response()->json([
                'message' => $restaurant->authMethodDeniedMessage(),
            ], 403);
        }

        $token = DB::transaction(function () use ($restaurant, $request, $identifier) {
            $restaurant->update([
                'password' => Hash::make($request->password),
            ]);

            Cache::forget('reset_token_merchant_'.$identifier);
            $restaurant->tokens()->delete();

            return $restaurant->createToken('merchant-app')->plainTextToken;
        });

        return response()->json([
            'message' => 'Votre mot de passe a été réinitialisé avec succès.',
            'token' => $token,
            'restaurant' => $this->restaurantData($restaurant->fresh(), $request),
        ]);
    }

    // ─────────────────────────────────────────────────────────
    // Helpers privés
    // ─────────────────────────────────────────────────────────

    private function restaurantData(Restaurant $restaurant, Request $request): array
    {
        return [
            ...RestaurantPayload::build($restaurant),
            'actor' => CurrentActor::resolve($request)->toArray(),
        ];
    }
}
