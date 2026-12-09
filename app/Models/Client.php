<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class Client extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $table = 'clients';

    protected $fillable = [
        'uuid',
        'first_name',
        'last_name',
        'email',
        'phone',
        'password',
        'birthdate',
        'city',
        'country',
        'avatar_url',
        'fcm_token',
        'oauth_provider',
        'oauth_id',
        'phone_verified_at',
        'terms_version',
        'terms_accepted_at',
        'marketing_opt_in',
        'marketing_opt_in_at',
    ];

    protected $hidden = [
        'password',
        'oauth_id',
        'fcm_token',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'birthdate' => 'date',
            'phone_verified_at' => 'datetime',
            'terms_accepted_at' => 'datetime',
            'marketing_opt_in' => 'boolean',
            'marketing_opt_in_at' => 'datetime',
        ];
    }

    /**
     * URL publique dynamique de l'avatar du client, résolue sur l'hôte HTTP courant.
     */
    public function getAvatarUrlAttribute(?string $value): ?string
    {
        return \App\Support\StorageUrlResolver::resolve($value);
    }

    // ─────────────────────────────────────────────────────────
    // Helpers
    // ─────────────────────────────────────────────────────────

    /**
     * Vérifie si le profil est complet (a un phone et un first_name).
     */
    public function isProfileComplete(): bool
    {
        return ! empty($this->phone) && ! empty($this->first_name);
    }

    /**
     * Vérifie si le client s'est inscrit via OAuth.
     */
    public function isOAuthUser(): bool
    {
        return ! empty($this->oauth_provider);
    }

    /**
     * Message affiché quand une action est refusée parce que ce compte
     * utilise une autre méthode d'authentification. `oauth_provider` reste
     * la seule source de vérité (jamais l'email ou le téléphone).
     */
    public function authMethodDeniedMessage(): string
    {
        if ($this->isOAuthUser()) {
            $provider = ucfirst((string) $this->oauth_provider);

            return "Ce compte utilise une connexion {$provider}. Connectez-vous avec {$provider} pour accéder à votre compte.";
        }

        return 'Un compte existe déjà avec cet e-mail et utilise un mot de passe. Connectez-vous avec votre mot de passe.';
    }

    /**
     * Nom complet du client.
     */
    public function getFullNameAttribute(): string
    {
        return trim("{$this->first_name} {$this->last_name}");
    }

    // ─────────────────────────────────────────────────────────
    // Relations
    // ─────────────────────────────────────────────────────────

    public function loyaltyCards()
    {
        return $this->hasMany(LoyaltyCard::class);
    }

    public function geoOptins()
    {
        return $this->hasMany(ClientRestaurantGeoOptin::class, 'client_id');
    }

    public function referralsMade()
    {
        return $this->hasMany(Referral::class, 'referrer_client_id');
    }

    public function referralReceived()
    {
        return $this->hasOne(Referral::class, 'referred_client_id');
    }

    public function deviceTokens()
    {
        return $this->morphMany(DeviceToken::class, 'tokenable');
    }
}
