FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

# build variables
ARG VERSION
ARG TARGETARCH
ARG CURL_IMPERSONATE_VERSION=1.5.6
# curl-impersonate publishes no per-asset checksum file, so the download is pinned to VERSION only.
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    nginx \
    patchelf \
    php8.5-cli \
    php8.5-curl \
    php8.5-fpm \
    php8.5-intl \
    php8.5-mbstring \
    php8.5-memcached \
    php8.5-sqlite3 \
    php8.5-xml \
    php8.5-zip && \
  echo "**** fetch rss-bridge source ${VERSION} ****" && \
  mkdir -p /app && \
  curl -fL -o /tmp/rss-bridge.tar.gz \
    "https://github.com/RSS-Bridge/rss-bridge/archive/refs/tags/${VERSION}.tar.gz" && \
  tar -xzf /tmp/rss-bridge.tar.gz -C /app --strip-components=1 && \
  echo "**** install curl-impersonate (chrome131 TLS fingerprint) ****" && \
  case "${TARGETARCH}" in \
    amd64) CI_ARCH="x86_64-linux-gnu" ;; \
    arm64) CI_ARCH="aarch64-linux-gnu" ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o /tmp/curl-impersonate.tar.gz \
    "https://github.com/lexiforest/curl-impersonate/releases/download/v${CURL_IMPERSONATE_VERSION}/libcurl-impersonate-v${CURL_IMPERSONATE_VERSION}.${CI_ARCH}.tar.gz" && \
  mkdir -p /usr/local/lib/curl-impersonate && \
  tar -xzf /tmp/curl-impersonate.tar.gz -C /usr/local/lib/curl-impersonate && \
  patchelf --set-soname libcurl.so.4 /usr/local/lib/curl-impersonate/libcurl-impersonate.so && \
  echo "**** cleanup ****" && \
  apt-get purge -y patchelf && \
  apt-get autoremove -y && \
  apt-get clean && \
  rm -rf /tmp/* /var/lib/apt/lists/* /root/.cache

# rootless layout: /app is read-only at runtime, state lives in /config
RUN \
  chown -R apps:apps /app && \
  rm -rf /app/cache && \
  ln -sfn /config/cache /app/cache && \
  ln -sfn /config/config.ini.php /app/config.ini.php && \
  ln -sfn /config/whitelist.txt /app/whitelist.txt

# add local files (nginx and php-fpm configs, start.sh)
USER apps
COPY --chmod=0755 . /

ENV HOME=/tmp \
    CURL_IMPERSONATE=chrome131

# ports and volumes
EXPOSE 8080

WORKDIR /app
VOLUME /config
