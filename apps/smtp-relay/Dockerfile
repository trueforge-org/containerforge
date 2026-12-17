
# Replaces the archived ix-ai/smtp image with Debian Exim packaged by Ubuntu.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# environment variables
# 2525 is a deliberate change from the upstream port 25, which a rootless user cannot bind.
ENV PORT=2525 \
    BIND_IP=0.0.0.0 \
    BIND_IP6=::0 \
    HOME=/config

RUN \
  echo "**** install exim ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    exim4-daemon-light=${VERSION}-1ubuntu1.7 \
    ca-certificates && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 2525
VOLUME /config

WORKDIR /config
