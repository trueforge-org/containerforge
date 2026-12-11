#!/usr/bin/env bash
set -eu

# ecoDMS (native DMSService + bundled Java) needs a local PostgreSQL, started here on localhost only.
# All state lives in /config, scratch in /tmp.
PGDATA=/config/postgres
SRV=/opt/ecodms/ecodmsserver

mkdir -p /config/{server,contentstore,data,dupai,log,ocr,postgres,workdir/scaninput,workdir/lucene} /tmp/ecotmp

# seed packaged config files only when missing
for f in ecodms.properties ecoDMSLic.elf; do
    [[ -e /config/server/${f} ]] || cp /usr/share/ecodms/defaults/"${f}" /config/server/"${f}"
done

if [[ -n "${TZ:-}" ]]; then
    export TZ
fi

PG_OPTS=(-c listen_addresses=127.0.0.1 -c unix_socket_directories=/tmp -c port=5432)

first_run=false
if [[ ! -s "${PGDATA}/PG_VERSION" ]]; then
    first_run=true
    echo "[ecodms] initialising PostgreSQL in ${PGDATA} (listens on localhost only, no external access)"
    initdb -D "${PGDATA}" -U postgres --auth-local=trust --auth-host=scram-sha-256 --encoding=UTF8 >/dev/null
fi

postgres -D "${PGDATA}" "${PG_OPTS[@]}" &
PG_PID=$!

until pg_isready -q -h /tmp -p 5432 -U postgres; do
    kill -0 "${PG_PID}" 2>/dev/null || { echo "[ecodms] PostgreSQL exited during startup"; exit 1; }
    sleep 1
done

if [[ "${first_run}" == "true" ]] || ! psql -h /tmp -U postgres -Atc "select 1 from pg_database where datname='ecodms'" | grep -q 1; then
    echo "[ecodms] creating ecoDMS database"
    psql -h /tmp -U postgres -v ON_ERROR_STOP=1 -f /opt/ecodms/create_db.sql
fi

echo "[ecodms] starting ecoDMS server"
cd "${SRV}"
./DMSService -s >/tmp/ecodms-service.log 2>&1 &

stop() {
    echo "[ecodms] stopping"
    ./DMSService -t || true
    kill -TERM "${PG_PID}" 2>/dev/null || true
    wait "${PG_PID}" 2>/dev/null || true
    exit 0
}
trap stop TERM INT

# stay in the foreground while PostgreSQL runs
while kill -0 "${PG_PID}" 2>/dev/null; do
    sleep 5 &
    wait $! || true
done
echo "[ecodms] PostgreSQL stopped, exiting"
exit 1
