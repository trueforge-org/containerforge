# Digest taken from the sibling apps/adguardhome-sync (ubuntu:26.04). The plan's 19cb2ce... digest is not in the repo.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# UNVERIFIED: no upstream checksum exists. Record the SHA-256 of each .deb in the PR.
RUN case "${TARGETARCH}" in amd64|arm64) ;; *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; esac && \
  curl -fL -o /tmp/mymedia.deb \
    "https://bizmodeller.s3.amazonaws.com/MyMediaForAlexa/${VERSION}/linux/mymedia_${VERSION}-1_${TARGETARCH}.deb" && \
  dpkg -x /tmp/mymedia.deb /tmp/mymedia-root && \
  mkdir -p /app/mymediaforalexa /usr/share/licenses/mymediaforalexa && \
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
