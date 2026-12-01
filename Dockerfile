# Image de l'application (Laravel 8, PHP 8.2 + Apache). Construite pour ARM64 dans le cluster
# par BuildKit (build/build-job.yaml) puis poussee dans le registry prive.
FROM php:8.2.8-apache

RUN apt-get update \
    && apt-get install -y --no-install-recommends git unzip \
    && rm -rf /var/lib/apt/lists/* \
    && docker-php-ext-install pdo_mysql \
    && a2enmod rewrite

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Apache sert le dossier public/ de Laravel
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
    && printf '<Directory ${APACHE_DOCUMENT_ROOT}>\n    FallbackResource /index.php\n</Directory>\n' \
    > /etc/apache2/conf-available/laravel.conf \
    && a2enconf laravel
# FallbackResource : toute URL qui n'est pas un fichier est servie par Laravel (index.php) ;
# remplace le public/.htaccess absent du depot.

WORKDIR /var/www/html
COPY . .

# Dossiers d'ecriture de Laravel (absents du depot), dependances de production uniquement
RUN mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views \
    storage/logs bootstrap/cache \
    && composer install --no-dev --no-interaction --optimize-autoloader \
    && chown -R www-data:www-data storage bootstrap/cache

EXPOSE 80



# # Stage 1 : Installer les dépendances avec Composer
# FROM composer:latest as composer_stage

# WORKDIR /app
# COPY composer.json composer.lock ./

# # Installer sans exécuter les scripts post-autoload (artisan n'existe pas encore)
# RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader --no-scripts

# # Stage 2 : Application finale
# FROM php:8.2.8-apache

# # Installez les dépendances système
# RUN apt-get update \
#     && apt-get install -y --no-install-recommends \
#     git \
#     unzip \
#     p7zip-full \
#     && rm -rf /var/lib/apt/lists/* \
#     && docker-php-ext-install pdo_mysql

# # Activez les modules Apache
# RUN a2enmod rewrite headers

# # Configuration Apache pour Laravel
# ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
# RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
#     && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
#     && printf '<Directory ${APACHE_DOCUMENT_ROOT}>\n    FallbackResource /index.php\n</Directory>\n' \
#     > /etc/apache2/conf-available/laravel.conf \
#     && a2enconf laravel

# WORKDIR /var/www/html

# # Copiez les fichiers de l'application
# COPY . .

# # Copiez les dépendances depuis le stage Composer
# COPY --from=composer_stage /app/vendor ./vendor

# # Créez le fichier .env
# RUN cp .env.example .env || echo "APP_NAME=Laravel\nAPP_ENV=production\nAPP_DEBUG=false\nAPP_URL=http://localhost\nAPP_KEY=base64:AQIDBA==\nDB_CONNECTION=mysql\nDB_HOST=db\nDB_PORT=3306\nDB_DATABASE=laravel\nDB_USERNAME=laravel\nDB_PASSWORD=laravel" > .env

# # Maintenant exécutez les scripts post-autoload de Composer (artisan existe)
# RUN composer dump-autoload --optimize --no-interaction 2>/dev/null || true \
#     && php artisan package:discover --ansi 2>/dev/null || true

# # Générez la clé d'application Laravel
# RUN php artisan key:generate --force --ansi 2>/dev/null || true

# # Créez les répertoires de cache et storage s'ils n'existent pas
# RUN mkdir -p /var/www/html/bootstrap/cache /var/www/html/storage

# # Ajustez les permissions
# RUN chown -R www-data:www-data /var/www/html \
#     && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# # Exposez le port 80
# EXPOSE 80