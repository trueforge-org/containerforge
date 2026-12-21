FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TZ=Etc/UTC

# Runtime libraries the prebuilt binary links against. Python is not included (UNVERIFIED need, see plan).
RUN echo "*** Installing runtime libraries ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libcurl3t64-gnutls \
    libmosquitto1 \
    libsqlite3-0 \
    libusb-0.1-4 \
    zlib1g && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing Domoticz ***" && \
  case "${TARGETARCH}" in \
    amd64) arch=x86_64 ;; \
    arm64) arch=aarch64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/domoticz.tgz \
    "https://github.com/domoticz/domoticz/releases/download/${VERSION}/domoticz_linux_${arch}.tgz" && \
  curl -fsSL -o /tmp/domoticz.tgz.sha256sum \
    "https://github.com/domoticz/domoticz/releases/download/${VERSION}/domoticz_linux_${arch}.tgz.sha256sum" && \
  echo "$(awk '{print $1}' /tmp/domoticz.tgz.sha256sum)  /tmp/domoticz.tgz" | sha256sum -c - && \
  tar xzf /tmp/domoticz.tgz -C /app/ && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -f /tmp/domoticz.tgz /tmp/domoticz.tgz.sha256sum

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
