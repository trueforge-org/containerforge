#!/usr/bin/env bash

mkdir -p /config/database /config/files/images /config/files/imports

exec \
    java \
        -Djava.io.tmpdir=/tmp \
        -jar /app/jelu.jar \
        --spring.config.additional-location=optional:file:/config/
