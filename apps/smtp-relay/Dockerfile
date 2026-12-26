
# Replaces the archived ix-ai/smtp image with Debian Exim packaged by Ubuntu.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG PACKAGE_VERSION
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
    exim4-daemon-light=${PACKAGE_VERSION} \
    ca-certificates && \
  echo "**** remove the setuid bit, exim cannot use it without capabilities ****" && \
  chmod u-s /usr/sbin/exim4 && \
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
