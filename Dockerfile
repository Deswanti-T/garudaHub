FROM php:8.3-apache

RUN apt-get update && apt-get install -y libpq-dev libzip-dev unzip git \
    && docker-php-ext-install pdo_pgsql zip \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN sed -ri 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/000-default.conf \
    && sed -i 's/AllowOverride None/AllowOverride All/' /etc/apache2/apache2.conf

WORKDIR /var/www/html
COPY garuda-hub/ .

RUN composer install --no-dev --optimize-autoloader --no-interaction \
    && chown -R www-data:www-data storage bootstrap/cache

CMD sh -c 'sed -i "s/Listen 80/Listen ${PORT:-80}/" /etc/apache2/ports.conf && sed -i "s/:80>/:${PORT:-80}>/" /etc/apache2/sites-available/000-default.conf && touch database/database.sqlite && php artisan migrate --force && if [ "$RUN_SEED" = "true" ]; then php artisan db:seed --class=GarudaSeeder --force; fi && chown -R www-data:www-data database storage bootstrap/cache && apache2-foreground'