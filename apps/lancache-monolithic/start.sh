#!/usr/bin/env bash
# Does what the entrypoint hooks of lancachenet/monolithic do, without root and with a read-only root filesystem.
# The config is rendered into /tmp/nginx on every start.
set -euo pipefail

if [[ -n "${CACHE_MEM_SIZE:-}" ]]; then
  echo "CACHE_MEM_SIZE is deprecated, use CACHE_INDEX_SIZE. Using ${CACHE_MEM_SIZE}."
  CACHE_INDEX_SIZE="${CACHE_MEM_SIZE}"
fi

SOURCE=/app/lancache/nginx
RUN_DIR=/tmp/nginx
CONF="${RUN_DIR}/conf"
# lancache-dns separates servers with ';' as well
UPSTREAM_DNS="${UPSTREAM_DNS//;/ }"

for dir in /data/cache /data/logs; do
  if [[ ! -w "${dir}" ]]; then
    echo "ERROR: ${dir} is not writable by $(id -un) (UID $(id -u)). Change the owner of the mounted folder." >&2
    exit 1
  fi
done

# A different cache key or slice size makes an existing cache useless, so stop instead of filling it again.
cache_key="$(awk '/proxy_cache_key/ {print $2}' "${SOURCE}/sites-available/cache.conf.d/root/30_cache_key.conf")"
new_hash="GENERICCACHE_VERSION=${GENERICCACHE_VERSION};CACHE_MODE=${CACHE_MODE};CACHE_SLICE_SIZE=${CACHE_SLICE_SIZE};CACHE_KEY=${cache_key}"
if [[ -d /data/cache/cache && -f /data/cache/CONFIGHASH ]]; then
  old_hash="$(cat /data/cache/CONFIGHASH)"
  if [[ "${old_hash}" != "${new_hash}" ]]; then
    echo "ERROR: the settings do not match the existing cache." >&2
    echo "  Cache:    ${old_hash}" >&2
    echo "  Settings: ${new_hash}" >&2
    echo "Delete CONFIGHASH in the cache folder if the cache is still valid. See https://lancache.net/docs/advanced/config-hash/" >&2
    exit 1
  fi
fi
mkdir -p /data/cache/cache
echo "${new_hash}" > /data/cache/CONFIGHASH

rm -rf "${CONF}"
mkdir -p "${CONF}" "${RUN_DIR}"/{body,proxy,fastcgi,uwsgi,scgi}
cp -r "${SOURCE}/." "${CONF}/"
chmod -R u+w "${CONF}"
mkdir -p "${CONF}"/{sites-enabled,stream-enabled,stream.d}

ln -s "${CONF}/sites-available/10_cache.conf" "${CONF}/sites-enabled/10_generic.conf"
ln -s "${CONF}/sites-available/20_upstream.conf" "${CONF}/sites-enabled/20_upstream.conf"
ln -s "${CONF}/sites-available/30_metrics.conf" "${CONF}/sites-enabled/30_metrics.conf"
ln -s "${CONF}/stream-available/10_sni.conf" "${CONF}/stream-enabled/10_sni.conf"

echo "worker_processes ${NGINX_WORKER_PROCESSES};" > "${CONF}/workers.conf"

cat > "${CONF}/conf.d/00_temp_paths.conf" <<EOT
client_body_temp_path ${RUN_DIR}/body;
proxy_temp_path ${RUN_DIR}/proxy;
fastcgi_temp_path ${RUN_DIR}/fastcgi;
uwsgi_temp_path ${RUN_DIR}/uwsgi;
scgi_temp_path ${RUN_DIR}/scgi;
EOT

# Upstream has this log format in its base image, lancachenet/ubuntu-nginx.
cat > "${CONF}/stream.d/log_format.conf" <<'EOT'
log_format stream_basic '$remote_addr [$time_local] $protocol $status $ssl_preread_server_name $bytes_sent $bytes_received $session_time';
EOT

# Escape a value for the replacement side of sed.
esc() {
  printf '%s' "$1" | sed -e 's/[\\&|]/\\&/g'
}

find "${CONF}" -type f -exec sed -i \
  -e "s#/etc/nginx/\(workers\.conf\|conf\.d\|sites-\|stream\)#${CONF}/\1#g" \
  -e "s|CACHE_INDEX_SIZE|$(esc "${CACHE_INDEX_SIZE}")|g" \
  -e "s|CACHE_DISK_SIZE|$(esc "${CACHE_DISK_SIZE}")|g" \
  -e "s|MIN_FREE_DISK|$(esc "${MIN_FREE_DISK}")|g" \
  -e "s|CACHE_MAX_AGE|$(esc "${CACHE_MAX_AGE}")|g" \
  -e "s|slice 1m;|slice $(esc "${CACHE_SLICE_SIZE}");|g" \
  -e "s|UPSTREAM_DNS|$(esc "${UPSTREAM_DNS}")|g" \
  -e "s|LOG_FORMAT|$(esc "${NGINX_LOG_FORMAT}")|g" \
  -e "s|listen localhost:|listen 127.0.0.1:|" \
  {} +
sed -i -e '/^user /d' -e "s|^pid .*|pid ${RUN_DIR}/nginx.pid;|" "${CONF}/nginx.conf"

# A new setting in upstream's config would stay as a placeholder.
if grep -rnE '\b[A-Z]+_[A-Z_]+\b' "${CONF}" --include='*.conf' | grep -vE ':[[:space:]]*#|\$http_X_LanCache'; then
  echo "ERROR: these settings in the nginx config have no value." >&2
  exit 1
fi

nginx -t -c "${CONF}/nginx.conf"
echo "Cache activity is logged to /data/logs/access.log"
exec nginx -c "${CONF}/nginx.conf" -g 'daemon off;'
