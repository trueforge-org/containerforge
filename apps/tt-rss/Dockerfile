
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

# Upstream builds on Alpine with PHP 8.5; this uses the Ubuntu php8.5 packages (same layout as apps/bookstack).
RUN echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    postgresql-client \
    rsync \
    php8.5-apcu \
    php8.5-cli \
    php8.5-curl \
    php8.5-fpm \
    php8.5-gd \
    php8.5-intl \
    php8.5-mbstring \
    php8.5-pgsql \
    php8.5-xml \
    php8.5-zip && \
  rm -rf /var/lib/apt/lists/*

# VERSION is a commit SHA (upstream has no releases). UNVERIFIED: archive sha256 is not recorded; add it once the archive is fetched.
RUN echo "**** fetch tt-rss source ****" && \
  mkdir -p /app/tt-rss && \
  curl -fL -o /tmp/tt-rss.tar.gz \
    "https://github.com/tt-rss/tt-rss/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/tt-rss.tar.gz -C /app/tt-rss --strip-components=1 && \
  rm /tmp/tt-rss.tar.gz && \
  echo "**** fetch nginx_xaccel plugin ****" && \
  mkdir -p /app/tt-rss/plugins.local && \
  git clone --depth=1 https://github.com/tt-rss/tt-rss-plugin-nginx-xaccel /app/tt-rss/plugins.local/nginx_xaccel && \
  rm -rf /app/tt-rss/plugins.local/nginx_xaccel/.git

# UNVERIFIED: the plugin is cloned at HEAD as upstream does. Pin a commit before merge.

COPY --chmod=0644 defaults/www.conf /etc/php/8.5/fpm/pool.d/www.conf

# The global error_log defaults to /var/log/php8.5-fpm.log, which the apps user cannot write. Send master logs to stderr.
RUN sed -i \
    -e 's|^;\?error_log =.*|error_log = /proc/self/fd/2|' \
    -e 's|^;\?pid =.*|pid = /tmp/php-fpm.pid|' \
    /etc/php/8.5/fpm/php-fpm.conf

RUN chown -R apps:apps /app && \
  chmod -R 755 /app

ENV \
  SCRIPT_ROOT=/app/tt-rss/.docker/app \
  TTRSS_PHP_EXECUTABLE=/usr/bin/php8.5 \
  TTRSS_PLUGINS="auth_internal, note, nginx_xaccel" \
  TTRSS_DB_HOST=postgresql \
  TTRSS_DB_PORT=5432 \
  HOME=/config \
  TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 9000

VOLUME /config
