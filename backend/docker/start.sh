#!/usr/bin/env bash
set -euo pipefail

# Bind Apache dynamically to Railway's assigned $PORT (default 8080)
PORT="${PORT:-8080}"
sed -ri "s/^Listen [0-9]+/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:[0-9]+>/<VirtualHost *:${PORT}>/g" /etc/apache2/sites-available/000-default.conf

# Ensure runtime writable directories
mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache

# Clear & rebuild Laravel caches with Railway runtime environment variables
php artisan config:clear
php artisan route:clear
php artisan view:clear

php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run production database migrations ONLY when explicitly enabled
if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
    echo "[NexBill] RUN_MIGRATIONS=true -> Running php artisan migrate --force..."
    php artisan migrate --force
fi

echo "[NexBill] Starting Apache on port ${PORT}..."
exec apache2-foreground
