<?php

namespace App\Support;

final class BusinessSectors
{
    /**
     * Liste officielle des 9 secteurs d'activité Miva Fid.
     *
     * @var list<string>
     */
    public const ALL = [
        'Restauration',
        'Hôtellerie et hébergement',
        'Beauté et bien-être',
        'Mode et habillement',
        'Commerce et distribution',
        'Loisirs et divertissement',
        'Sport et fitness',
        'Services et prestations',
        'Autres activités',
    ];

    /**
     * Retourne les options [valeur => libellé] pour les selects Filament.
     *
     * @return array<string, string>
     */
    public static function options(): array
    {
        return array_combine(self::ALL, self::ALL);
    }

    /**
     * Retourne les options en préservant une éventuelle catégorie historique
     * déjà enregistrée sur un établissement existant.
     *
     * @return array<string, string>
     */
    public static function optionsFor(?string $currentCategory): array
    {
        $options = self::options();

        if (is_string($currentCategory) && $currentCategory !== '' && ! array_key_exists($currentCategory, $options)) {
            return [$currentCategory => "{$currentCategory} (historique)"] + $options;
        }

        return $options;
    }
}
