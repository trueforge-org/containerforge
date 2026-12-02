FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# build variables
ARG VERSION
ARG TARGETARCH
ARG CURL_IMPERSONATE_VERSION=1.5.6
# SHA-512 of libcurl-impersonate-v${CURL_IMPERSONATE_VERSION} archives; the upstream release
# publishes SHA-256 asset digests that match these downloads.
ARG CURL_IMPERSONATE_SHA512_X86_64=27a365d3c72b20863d5ce90528aeca27688783245aa2462c0c7d5461244997a209b79caf5ceec72268797909a8e750a997a755edfa424b52b6c52ab683ecbe3b
ARG CURL_IMPERSONATE_SHA512_AARCH64=ef12d5d0027efa6ff5a6b590854277051a1e02f960fe19073ca7682a97d1fbd2d3d9467d16b0990a007f63f6fe1ef274f4d89baaeaaea4c48584a0f07f73d270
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
    amd64) CI_ARCH="x86_64-linux-gnu"; CI_SHA512="${CURL_IMPERSONATE_SHA512_X86_64}" ;; \
    arm64) CI_ARCH="aarch64-linux-gnu"; CI_SHA512="${CURL_IMPERSONATE_SHA512_AARCH64}" ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o /tmp/curl-impersonate.tar.gz \
    "https://github.com/lexiforest/curl-impersonate/releases/download/v${CURL_IMPERSONATE_VERSION}/libcurl-impersonate-v${CURL_IMPERSONATE_VERSION}.${CI_ARCH}.tar.gz" && \
  echo "${CI_SHA512}  /tmp/curl-impersonate.tar.gz" | sha512sum -c - && \
  mkdir -p /usr/local/lib/curl-impersonate && \
  tar -xzf /tmp/curl-impersonate.tar.gz -C /usr/local/lib/curl-impersonate && \
  patchelf --set-soname libcurl.so.4 /usr/local/lib/curl-impersonate/libcurl-impersonate.so && \
  echo "**** license files ****" && \
  mkdir -p /usr/share/licenses/rss-bridge && \
  cp /app/LICENSE /usr/share/licenses/rss-bridge/ && \
  echo "**** cleanup ****" && \
  apt-get purge -y patchelf && \
  apt-get autoremove -y && \
  apt-get clean && \
  rm -rf /tmp/* /var/lib/apt/lists/* /root/.cache

# rootless layout: /app is read-only at runtime, state lives in /config
RUN \
  chown -R apps:apps /app && \
  ln -sfn /config/config.ini.php /app/config.ini.php && \
  ln -sfn /config/whitelist.txt /app/whitelist.txt

# add local files (nginx and php-fpm configs, start.sh)
USER apps
COPY --chmod=0755 . /

ENV HOME=/tmp \
    LD_PRELOAD=/usr/local/lib/curl-impersonate/libcurl-impersonate.so \
    CURL_IMPERSONATE=chrome131

# ports and volumes
EXPOSE 8080

WORKDIR /app
VOLUME /config
