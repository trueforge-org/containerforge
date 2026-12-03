#!/usr/bin/env bash

# Symfony needs a secret. Generate one on first start unless the user provides it.
if [[ -z "${APP_SECRET:-}" ]]; then
    if [[ -s /config/app_secret ]]; then
        APP_SECRET="$(cat /config/app_secret)"
    else
        APP_SECRET="$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')"
        (umask 077; printf '%s' "${APP_SECRET}" > /config/app_secret) || echo "**** could not persist APP_SECRET in /config, using a temporary one ****"
    fi
    export APP_SECRET
fi

# Scratch space: generated thumbnails (served through public/media) and the Symfony cache.
mkdir -p /tmp/pixapop/media /tmp/pixapop/cache /tmp/pixapop/log

exec php -S 0.0.0.0:80 -t /app/www/public
