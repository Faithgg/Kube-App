# Utilisez une image Docker officielle pour PHP 8.2 avec Apache
FROM php:8.2.8-apache

# Installez les extensions PHP nécessaires
RUN docker-php-ext-install pdo_mysql

# Installez les dépendances système
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    p7zip-full \
    && rm -rf /var/lib/apt/lists/*

# Installez Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copiez les fichiers de l'application dans le conteneur
COPY . /var/www/html/

# Travaillez dans le répertoire de l'application
WORKDIR /var/www/html

# Créez le fichier .env s'il n'existe pas
RUN cp .env.example .env || echo "APP_NAME=Laravel\nAPP_ENV=production\nAPP_DEBUG=false\nAPP_URL=http://localhost\nAPP_KEY=base64:AQIDBA==\nDB_CONNECTION=mysql\nDB_HOST=db\nDB_PORT=3306\nDB_DATABASE=laravel\nDB_USERNAME=laravel\nDB_PASSWORD=laravel" > .env

# Installez les dépendances de l'application avec les options appropriées
RUN composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader

# Générez la clé d'application Laravel
RUN php artisan key:generate --force || true

# Ajustez les permissions
RUN chown -R www-data:www-data /var/www/html
RUN chmod -R 755 /var/www/html/storage /var/www/html/bootstrap/cache
RUN chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Configurez Apache
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Activez les modules Apache nécessaires
RUN a2enmod rewrite
RUN a2enmod headers

# Exposez le port 80
EXPOSE 80