FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/tmp

# UNVERIFIED: apt versions are not pinned yet. Pin to the 26.04 archive versions at build time.
RUN echo "*** Installing nginx and PHP ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    nginx \
    php8.5-fpm \
    php-curl \
    php-xml \
    php-zip \
    php-mbstring \
    php-sqlite3 && \
  rm -rf /var/lib/apt/lists/*

# No upstream checksum is published. The archive is pinned by tag over HTTPS.
RUN echo "*** Installing Organizr ${VERSION} ***" && \
  mkdir -p /app/organizr /etc/organizr /tmp/php-sessions && \
  curl -fsSL -o /tmp/organizr.tar.gz \
    "https://github.com/causefx/Organizr/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/organizr.tar.gz -C /app/organizr --strip-components=1 && \
  mv /app/organizr/config /etc/organizr/config-defaults && \
  ln -s /config/config /app/organizr/config && \
  sed -i 's/define(\$nest_prefix\.\$k, \$v, \$anyCase);/define($nest_prefix.$k, $v); if (!defined(strtoupper($nest_prefix.$k))) { define(strtoupper($nest_prefix.$k), $v); }/' /app/organizr/functions.php && \
  grep -q 'define(strtoupper($nest_prefix' /app/organizr/functions.php && \
  chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/organizr.tar.gz
# UNVERIFIED: Organizr license is not confirmed, so no license file is shipped yet.

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
