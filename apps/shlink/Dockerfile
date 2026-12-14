FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG SHLINK_RUNTIME=rr
# RoadRunner server binary: the shlink zip ships vendor/spiral/roadrunner-cli but no bin/rr
ARG RR_VERSION="3.0.1"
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
  mkdir -p /tmp/shlink-extract && \
  unzip -q /tmp/shlink.zip -d /tmp/shlink-extract && \
  mkdir -p /app && \
  mv "/tmp/shlink-extract/shlink${VERSION}_php8.5_dist" /app/shlink && \
  echo "**** fetch roadrunner when the zip does not ship it ****" && \
  if [ "${SHLINK_RUNTIME}" = "rr" ] && [ ! -x /app/shlink/bin/rr ]; then \
    case "${TARGETARCH}" in \
      amd64) ;; \
      arm64) ;; \
      *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -fL -o /tmp/rr.tar.gz \
      "https://github.com/roadrunner-server/roadrunner/releases/download/v${RR_VERSION}/roadrunner-${RR_VERSION}-linux-${TARGETARCH}.tar.gz" && \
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
