FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
# UNVERIFIED: no upstream checksum is published; pinned trust-on-first-use from the v5.1.9 zip download
ARG SHLINK_SHA256="097cc3384fef4d92b3ee4c0628e1e3e645becbfb96d630eff20c57c7ca096776"
ARG SHLINK_RUNTIME=rr
# RoadRunner server binary: the shlink zip ships vendor/spiral/roadrunner-cli but no bin/rr
# UNVERIFIED: no checksums file is published; pinned from the GitHub release asset digests (v3.0.1)
ARG RR_VERSION="3.0.1"
ARG RR_SHA256_AMD64="a6156d34a08cfdfba4934e737ed3208b11c6eab666def5c81f1b640ef43568e7"
ARG RR_SHA256_ARM64="c07f8556080b8c995c82ecc5cdf13c60c18d01da966eede848f657810b17dbd3"
ARG TARGETARCH
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    php8.5-cli \
    php8.5-pgsql \
    php8.5-sqlite3 \
    php8.5-intl \
    php8.5-bcmath \
    php8.5-zip \
    php8.5-mbstring \
    php8.5-xml \
    php8.5-curl \
    unzip && \
  echo "**** fetch shlink ****" && \
  curl -fL -o \
    /tmp/shlink.zip \
    "https://github.com/shlinkio/shlink/releases/download/v${VERSION}/shlink${VERSION}_php8.5_dist.zip" && \
  echo "${SHLINK_SHA256}  /tmp/shlink.zip" | sha256sum -c - && \
  mkdir -p /tmp/shlink-extract && \
  unzip -q /tmp/shlink.zip -d /tmp/shlink-extract && \
  mkdir -p /app && \
  mv "/tmp/shlink-extract/shlink${VERSION}_php8.5_dist" /app/shlink && \
  echo "**** fetch roadrunner when the zip does not ship it ****" && \
  if [ "${SHLINK_RUNTIME}" = "rr" ] && [ ! -x /app/shlink/bin/rr ]; then \
    case "${TARGETARCH}" in \
      amd64) rr_sha="${RR_SHA256_AMD64}" ;; \
      arm64) rr_sha="${RR_SHA256_ARM64}" ;; \
      *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -fL -o /tmp/rr.tar.gz \
      "https://github.com/roadrunner-server/roadrunner/releases/download/v${RR_VERSION}/roadrunner-${RR_VERSION}-linux-${TARGETARCH}.tar.gz" && \
    echo "${rr_sha}  /tmp/rr.tar.gz" | sha256sum -c - && \
    tar -xzf /tmp/rr.tar.gz -C /tmp "roadrunner-${RR_VERSION}-linux-${TARGETARCH}/rr" && \
    install -D -m 0755 "/tmp/roadrunner-${RR_VERSION}-linux-${TARGETARCH}/rr" /app/shlink/bin/rr; \
  fi && \
  test -f /app/shlink/vendor/autoload.php && \
  echo "**** link data to config ****" && \
  rm -rf /app/shlink/data && \
  ln -s /config/data /app/shlink/data && \
  echo "**** license ****" && \
  if [ -f /app/shlink/LICENSE ]; then \
    install -D /app/shlink/LICENSE /usr/share/licenses/shlink/LICENSE; \
  fi && \
  echo "**** cleanup ****" && \
  chown -R apps:apps /app/shlink && \
  chmod -R 755 /app/shlink && \
  rm -rf \
    /tmp/* \
    $HOME/.cache \
    $HOME/.composer && \
  rm -rf /var/lib/apt/lists/*

# copy local files
USER apps
COPY --chmod=0755 . /

ENV SHLINK_RUNTIME=${SHLINK_RUNTIME} \
    PORT=8080 \
    TZ=Etc/UTC

# ports and volumes
EXPOSE 8080
VOLUME /config

WORKDIR /app/shlink
