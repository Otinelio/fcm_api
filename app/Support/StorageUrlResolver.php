<?php

namespace App\Support;

use Illuminate\Support\Facades\Storage;

class StorageUrlResolver
{
    /**
     * Résout une URL publique d'asset de manière dynamique et robuste.
     *
     * Si l'URL stockée en base contient une référence au stockage local (/storage/),
     * cette méthode remplace automatiquement l'ancien hôte (ex: ngrok expiré, localhost,
     * ancienne IP LAN) par l'hôte de la requête HTTP active (ex: 192.168.1.83 ou domaine de prod).
     *
     * Si l'URL est externe (ex: avatar Google, CDN tiers), elle est conservée telle quelle.
     *
     * @param  string|null  $urlOrPath
     * @return string|null
     */
    public static function resolve(?string $urlOrPath): ?string
    {
        if ($urlOrPath === null || trim($urlOrPath) === '') {
            return null;
        }

        $urlOrPath = trim($urlOrPath);

        // 1. Détecter si l'URL pointe vers un fichier du stockage public local
        $isLocalStorage = false;
        $relativePath = '';
        $query = '';

        if (str_contains($urlOrPath, '/storage/')) {
            $isLocalStorage = true;
            $parts = explode('/storage/', $urlOrPath, 2);
            $relativePath = $parts[1] ?? '';
        } elseif (str_contains($urlOrPath, '/api/media/')) {
            $isLocalStorage = true;
            $parts = explode('/api/media/', $urlOrPath, 2);
            $relativePath = $parts[1] ?? '';
        } elseif (! str_starts_with($urlOrPath, 'http://') && ! str_starts_with($urlOrPath, 'https://')) {
            // Chemin relatif direct (ex: "logos/uuid.jpg" ou "storage/logos/uuid.jpg")
            $isLocalStorage = true;
            $relativePath = ltrim($urlOrPath, '/');
            if (str_starts_with($relativePath, 'storage/')) {
                $relativePath = substr($relativePath, 8);
            } elseif (str_starts_with($relativePath, 'api/media/')) {
                $relativePath = substr($relativePath, 10);
            }
        }

        // Si ce n'est pas un fichier local (ex: avatar Google https://lh3.googleusercontent.com/...), retourner tel quel
        if (! $isLocalStorage) {
            return $urlOrPath;
        }

        // Séparer les paramètres d'URL éventuels (?v=12345)
        if (str_contains($relativePath, '?')) {
            [$relativePath, $queryStr] = explode('?', $relativePath, 2);
            $query = '?' . $queryStr;
        }

        $relativePath = ltrim($relativePath, '/');

        // Construire l'URL avec l'hôte de la requête HTTP en cours.
        // Sur /api/*, on passe par /api/media/... pour bénéficier des headers CORS Laravel.
        if (app()->bound('request') && request()->getHttpHost()) {
            $scheme = request()->getScheme() ?: 'http';
            $host = request()->getHttpHost();
            $prefix = request()->is('api/*') ? '/api/media' : '/storage';
            return "{$scheme}://{$host}{$prefix}/{$relativePath}{$query}";
        }

        // Contexte console / worker / tests sans requête HTTP active :
        // passer par /api/media/ pour garantir les headers CORS (WebPush / PWA).
        return url('/api/media/' . $relativePath) . $query;
    }
}
