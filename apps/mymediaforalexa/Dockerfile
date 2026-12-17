# Digest taken from the sibling apps/adguardhome-sync (ubuntu:26.04). The plan's 19cb2ce... digest is not in the repo.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

RUN case "${TARGETARCH}" in amd64|arm64) ;; *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; esac && \
  curl -fL -o /tmp/mymedia.deb \
    "https://bizmodeller.s3.amazonaws.com/MyMediaForAlexa/${VERSION}/linux/mymedia_${VERSION}-1_${TARGETARCH}.deb" && \
  dpkg -x /tmp/mymedia.deb /tmp/mymedia-root && \
  mkdir -p /app/mymediaforalexa && \
  cp -a /tmp/mymedia-root/opt/mymedia/. /app/mymediaforalexa/ && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

# Alexa discovery advertises IP:port, so host ports must match these container ports (vendor docs)
EXPOSE 52051
EXPOSE 52050
VOLUME /config
