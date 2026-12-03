FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION

USER root

# UNVERIFIED: package list follows apps/bookstack (php8.5 on ubuntu 26.04); confirm php8.5-ldap,
# and which packages are strictly needed. php8.5-memcached is only for CACHE_DRIVER=memcached.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        composer \
        curl \
        nginx \
        php8.5-cli \
        php8.5-curl \
        php8.5-fpm \
        php8.5-ldap \
        php8.5-mbstring \
        php8.5-memcached \
        php8.5-xml \
        php8.5-zip \
        unzip \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# phpLDAPadmin v2 from the source tag (no release assets, no published checksum).
# UNVERIFIED: LICENSE is GPL-2.0 per the repo file, composer.json says MIT (see docker-bake.hcl).
RUN mkdir -p /app/www \
    && curl -fL -o /tmp/pla.tar.gz "https://github.com/leenooks/phpLDAPadmin/archive/refs/tags/${VERSION}.tar.gz" \
    && tar xzf /tmp/pla.tar.gz -C /app/www --strip-components=1 \
    && rm -f /tmp/pla.tar.gz \
    && cd /app/www \
    && COMPOSER_HOME=/tmp/composer composer install --no-dev --optimize-autoloader --no-interaction \
    && mkdir -p /usr/share/licenses/phpldapadmin \
    && cp /app/www/LICENSE /usr/share/licenses/phpldapadmin/ \
    && rm -rf /tmp/composer /tmp/*

# Let the login page render when no LDAP directory is reachable: a failed rootDSE fetch is logged instead of fatal.
# The grep guards fail the build if upstream changes the line, so the patch cannot silently stop applying.
RUN cd /app/www \
    && grep -q 'self::rootDSE();' app/Classes/LDAP/Server.php \
    && sed -i 's/\$this->rootDSE = self::rootDSE();/try { $this->rootDSE = self::rootDSE(); } catch (\\Throwable $e) { Log::warning(sprintf("%s:rootDSE unavailable: %s", self::LOGKEY, $e->getMessage())); }/' app/Classes/LDAP/Server.php \
    && grep -q 'rootDSE unavailable' app/Classes/LDAP/Server.php

# Laravel writes go to /tmp (ephemeral); start.sh creates the targets on every start.
RUN cd /app/www \
    && rm -rf storage/framework/sessions storage/framework/cache storage/framework/views storage/logs bootstrap/cache \
    && mkdir -p storage/framework \
    && ln -s /tmp/pla/sessions storage/framework/sessions \
    && ln -s /tmp/pla/cache storage/framework/cache \
    && ln -s /tmp/pla/views storage/framework/views \
    && ln -s /tmp/pla/logs storage/logs \
    && ln -s /tmp/pla/bootstrap bootstrap/cache

ENV HOME=/config

# Copy configuration files and start.sh into container
COPY --chmod=0755 . /

USER apps

EXPOSE 8080
VOLUME /config

CMD ["/start.sh"]
