#!/usr/bin/env bash
set -euo pipefail

export TZ="${TZ:-Etc/UTC}"
: "${FIRESHARE_PORT:=8080}"
: "${ADMIN_USERNAME:=admin}"
: "${ADMIN_PASSWORD:=admin}"
export FIRESHARE_PORT ADMIN_USERNAME ADMIN_PASSWORD

# persistent state: sqlite db, secret key, processed media
mkdir -p /config/data /config/processed
rm -f /config/data/*.lock /config/data/jobs.sqlite

# library dirs are optional for an empty start, warn instead of failing on a read-only rootfs
for d in /videos /images; do
  mkdir -p "${d}" 2>/dev/null || echo "warning: ${d} is not writable, mount a volume there"
done

# ephemeral nginx and python scratch space
mkdir -p /tmp/nginx/client_body /tmp/nginx/proxy /tmp/nginx/fastcgi \
  /tmp/nginx/uwsgi /tmp/nginx/scgi /tmp/nginx/auth /tmp/pip

# secret key: env wins, else reuse the stored key, else generate and store it (umask 077)
secret_file=/config/data/.secret_key
if [[ -z "${SECRET_KEY:-}" || "${SECRET_KEY}" == "PLACEHOLDERSECRETKEY000000000000" ]]; then
  if [[ ! -s "${secret_file}" ]]; then
    (umask 077 && /app/venv/bin/python -c 'import secrets; print(secrets.token_hex(32))' > "${secret_file}")
  fi
  SECRET_KEY="$(cat "${secret_file}")"
fi
export SECRET_KEY

# render the nginx template to /tmp
sed -e "s/__FIRESHARE_PORT__/${FIRESHARE_PORT}/" \
  -e "s/__NGINX_WORKER_PROCESSES__/${NGINX_WORKER_PROCESSES:-2}/" \
  -e "s|__S3_CA_BUNDLE__|${AWS_CA_BUNDLE:-/etc/ssl/certs/ca-certificates.crt}|" \
  /defaults/nginx.conf.template > /tmp/nginx.conf
nginx -c /tmp/nginx.conf

cd /app/server
/app/venv/bin/flask db upgrade --directory /app/migrations
# UNVERIFIED: command names taken from the upstream entrypoint summary
/app/venv/bin/fireshare migrate-game-assets || echo "migrate-game-assets failed, continuing"

if [[ ! -e /config/data/.boomerangs_generated ]]; then
  /app/venv/bin/python -m fireshare.cli create-boomerang-posters || echo "create-boomerang-posters failed, continuing"
  touch /config/data/.boomerangs_generated
fi

# live streaming: MediaMTX takes the stream on port 1935, the live service handles chat and recordings.
# MediaMTX always runs. With ENABLE_LIVE_STREAMING off, fireshare refuses every stream.
is_off() { [[ "${1,,}" =~ ^(false|0|no|off)$ ]]; }
mkdir -p /config/processed/streams/rec /config/processed/streams/vods
export MTX_PATHDEFAULTS_RECORDPATH="/config/processed/streams/rec/%path/%Y-%m-%d_%H-%M-%S-%f%z"
if is_off "${ENABLE_LIVE_VODS:-}"; then
  export MTX_PATHDEFAULTS_RECORD=no
fi
/usr/local/bin/mediamtx /defaults/mediamtx.yml &
if ! is_off "${ENABLE_LIVE_STREAMING:-}"; then
  (
    while true; do
      /app/venv/bin/fireshare live-service || true
      echo "the live service stopped, restarting in 5s"
      sleep 5
    done
  ) &
fi

exec /app/venv/bin/gunicorn --config /app/server/gunicorn.conf.py \
  --bind=127.0.0.1:5000 "fireshare:create_app(init_schedule=True)"
