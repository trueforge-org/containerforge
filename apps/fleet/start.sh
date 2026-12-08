#!/usr/bin/env bash

# The jar reads these from the environment, so they never go on the command line.
# Defaults match settings.yaml: the URL points at the mariadb dependency service, and the password is a placeholder.
: "${fleet_database_url:=jdbc:mariadb://mariadb:3306/fleet}"
: "${fleet_database_username:=fleet}"
: "${fleet_database_password:=changeme-fleet-db-password}"
export fleet_database_url fleet_database_username fleet_database_password

mkdir -p /config

exec \
    java \
        -Dfleet.config.base=/config \
        -Djava.io.tmpdir=/tmp \
        -Dlog4j2.formatMsgNoLookups=true \
        -jar /app/fleet/fleet.jar
