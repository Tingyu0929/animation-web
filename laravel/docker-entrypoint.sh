#!/bin/bash
set -e

# 所有設定（APP_KEY、DB 密碼…）由 docker-compose 以環境變數注入，容器內不使用 .env 檔
rm -f bootstrap/cache/*.php

if [ "$(id -u)" = "0" ]; then
    # 持久化的 storage volume 確保可寫
    mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs
    chown -R www-data:www-data storage bootstrap/cache
fi

if [ "${RUN_MIGRATIONS:-0}" = "1" ]; then
    echo "Running database migrations..."
    until php artisan migrate --force; do
        echo "Database not ready or migration failed, retrying in 3s..."
        sleep 3
    done
fi

php artisan package:discover --ansi || true
php artisan config:cache
php artisan route:cache
php artisan view:cache

exec "$@"
