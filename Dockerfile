# Étape 1 : Compilation des assets frontend (Vite / Tailwind)
FROM node:22-alpine AS assets
WORKDIR /app
COPY package.json package-lock.json vite.config.js ./
COPY resources ./resources
RUN npm ci && npm run build

# Étape 2 : Image PHP 8.3 + FrankenPHP (serveur HTTP/HTTPS de production)
FROM dunglas/frankenphp:1-php8.3

# Installation des extensions PHP requises par Laravel, Filament, PostGIS et QR Code
RUN install-php-extensions \
    intl \
    zip \
    pdo_pgsql \
    pgsql \
    gd \
    pcntl \
    bcmath \
    opcache \
    redis

# Installation de Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app

# Copie du code de l'application et des assets compilés
COPY . .
COPY --from=assets /app/public/build ./public/build

# Installation des dépendances PHP de production
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Création des dossiers de cache/logs si absents et permissions
RUN mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/logs bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

# Commande par défaut pour le service API (peut être surchargée pour reverb / worker)
CMD ["sh", "-c", "php artisan storage:link || true && php artisan config:cache && php artisan route:cache && php artisan view:cache && frankenphp php-server --listen :${PORT:-8000} --root /app/public"]
