#!/bin/sh
set -eu

mkdir -p /config /tmp/nginx

# The PostgreSQL settings are upstream's own file for this version. Spring reads the connection
# from the environment, so the password never lands in a file or the process list.
DB_CONFIG=""
if [ -n "${WISEMAPPING_DB_URL:-}" ]; then
  DB_CONFIG="file:/app/config/postgresql.yml,"
  export SPRING_DATASOURCE_URL="${WISEMAPPING_DB_URL}"
  export SPRING_DATASOURCE_USERNAME="${WISEMAPPING_DB_USER:-wisemapping}"
  export SPRING_DATASOURCE_PASSWORD="${WISEMAPPING_DB_PASSWORD:-}"
  # Flyway owns the schema. Upstream's PostgreSQL file also lets Hibernate compare the column types,
  # and that check rejects the CHAR columns that upstream's own migrations create.
  export SPRING_JPA_HIBERNATE_DDL_AUTO="${SPRING_JPA_HIBERNATE_DDL_AUTO:-none}"
else
  echo "WISEMAPPING_DB_URL not set, using embedded in-memory HSQLDB (data is lost on restart)" >&2
fi

# nginx serves the frontend on 8080 and proxies /api to the Java API on 8081
nginx -c /etc/nginx/nginx.conf -g 'daemon off;' &

# -XX:-UseBASE64Intrinsics is the upstream Java4Shell mitigation; UNVERIFIED whether still needed on 27.0.1.1
# shellcheck disable=SC2086
exec java -XX:-UseBASE64Intrinsics ${JAVA_OPTS:-} \
  -Dserver.port=8081 \
  -Dspring.config.additional-location="${DB_CONFIG}optional:file:/config/" \
  -jar /app/wisemapping-api.jar
