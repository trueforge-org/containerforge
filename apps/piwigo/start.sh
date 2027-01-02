#!/usr/bin/env bash
set -euo pipefail

mkdir -p /config/www
mkdir -p /gallery/galleries /gallery/upload || echo "/gallery is not writable for UID $(id -u), so photos cannot be uploaded" >&2

# The image links these folders to /config/www. The bundled files are copied on the first start and
# after an update of Piwigo. Files that are not part of Piwigo are left alone.
version="$(sed -n "s/^define('PHPWG_VERSION', '\(.*\)');.*/\1/p" /app/www/public/include/constants.php)"
stamp=/config/www/.bundled-version
if [[ ! -f "${stamp}" || "$(cat "${stamp}")" != "${version}" ]]; then
    echo "Copying the bundled files of Piwigo ${version} to /config/www"
    cp -r /app/defaults/. /config/www/
    echo "${version}" > "${stamp}"
fi

# Piwigo sends requests to itself, for example after an upload, so one worker would wait forever
export PHP_CLI_SERVER_WORKERS="${PHP_CLI_SERVER_WORKERS:-4}"

cd /app/www/public
exec php -S 0.0.0.0:80
