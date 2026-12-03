FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV INSTALL_PORT=8080 \
    SITE_ADDR=0.0.0.0:8080 \
    LANGUAGE=en_US

# Verified against the checksums.txt published with the upstream release.
RUN \
  echo "**** install answer ****" && \
  V="${VERSION#v}" && \
  F="apache-answer-${V}-bin-linux-${TARGETARCH}.tar.gz" && \
  X="/usr/local/src/answer" && \
  mkdir -p /app /usr/share/licenses/answer "${X}" && \
  curl -fsSL -o "/tmp/${F}" "https://github.com/apache/answer/releases/download/v${V}/${F}" && \
  curl -fsSL -o /tmp/checksums.txt "https://github.com/apache/answer/releases/download/v${V}/checksums.txt" && \
  (cd /tmp && grep " ${F}\$" checksums.txt | sha256sum -c -) && \
  tar xzf "/tmp/${F}" -C "${X}" --strip-components=1 --no-same-owner --no-same-permissions --no-xattrs --no-acls --no-selinux --transform 's#\(^\|/\)licenses/#\1licenses_#' && \
  install -m 0755 "${X}/answer" /app/answer && \
  cp "${X}"/LICENSE "${X}"/NOTICE "${X}"/licenses_* /usr/share/licenses/answer/ && \
  chown -R root:root /app && \
  rm -rf "${X}" /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
WORKDIR /config
VOLUME /config

USER apps
