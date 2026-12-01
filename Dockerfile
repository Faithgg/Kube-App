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
