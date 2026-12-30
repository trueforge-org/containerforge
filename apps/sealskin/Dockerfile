
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root
ENV HOME=/config

# install software
RUN \
  echo "**** install sealskin ****" && \
  case "${TARGETARCH}" in \
    amd64) sealskin_arch="x86_64" ;; \
    arm64) sealskin_arch="aarch64" ;; \
    *) echo "Unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  mkdir -p /app/sealskin && \
  curl -fo \
    /tmp/sealskin.tar.gz -L \
    "https://github.com/selkies-project/sealskin/releases/download/${VERSION}/sealskin-server-v${VERSION}-linux-${sealskin_arch}.tar.gz" && \
  tar xf \
    /tmp/sealskin.tar.gz -C \
    /app/sealskin --strip-components=1 --no-same-owner && \
  mkdir -p /storage && \
  chown apps:apps /storage && \
  echo "**** cleanup ****" && \
  rm -rf \
    $HOME/.cache \
    /tmp/*

COPY --from=ghcr.io/trueforge-org/caddy:2.11.9@sha256:d5fdf1fbe77e454462a963b879311c01307cdb570877471e138006998f81d7d9 /app/caddy /usr/local/bin/caddy

# add local files
USER apps
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 8000 8443
VOLUME /config
VOLUME /storage

WORKDIR /config
