#!/usr/bin/env bash

set -euo pipefail

export GUACAMOLE_HOME="${GUACAMOLE_HOME:-/config/guacamole}"
export CATALINA_BASE="${CATALINA_BASE:-/tmp/tomcat}"

# Seed guacamole.properties, the PostgreSQL JDBC driver and the auth-jdbc-postgresql
# extension only when missing. Never overwrite user state.
mkdir -p "${GUACAMOLE_HOME}/lib" "${GUACAMOLE_HOME}/extensions"
if [[ ! -f "${GUACAMOLE_HOME}/guacamole.properties" ]]; then
  cp /defaults/guacamole.properties "${GUACAMOLE_HOME}/guacamole.properties"
fi
if [[ ! -f "${GUACAMOLE_HOME}/lib/postgresql.jar" ]]; then
  cp /app/guacamole/lib/postgresql.jar "${GUACAMOLE_HOME}/lib/postgresql.jar"
fi
if [[ ! -f "${GUACAMOLE_HOME}/extensions/guacamole-auth-jdbc-postgresql.jar" ]]; then
  cp /app/guacamole/extensions/guacamole-auth-jdbc-postgresql.jar \
    "${GUACAMOLE_HOME}/extensions/guacamole-auth-jdbc-postgresql.jar"
fi

# Tomcat state is rebuilt on each start under /tmp. The war is served at / (ROOT.war).
# The upstream image serves it at /guacamole instead.
rm -rf "${CATALINA_BASE}"
mkdir -p "${CATALINA_BASE}/webapps"
cp -r "${CATALINA_HOME}/conf" "${CATALINA_BASE}/conf"
cp /app/guacamole/guacamole.war "${CATALINA_BASE}/webapps/ROOT.war"

exec "${CATALINA_HOME}/bin/catalina.sh" run
