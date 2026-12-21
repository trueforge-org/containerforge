
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# environment settings
ENV \
  HOME=/config \
  NETDATA_LISTENER_PORT=19999

# Checksums come from the upstream sha256sums.txt published next to the release assets.
# Root is needed for the installer; plugins that need root will lose metrics under USER apps (blocker, see plan section 10).
RUN \
  echo "**** install netdata ****" && \
  case "$TARGETARCH" in \
    amd64) NETDATA_ARCH=x86_64 ;; \
    arm64) NETDATA_ARCH=aarch64 ;; \
    *) echo "unsupported architecture: $TARGETARCH" && exit 1;; \
  esac && \
  curl -fsSL -o /tmp/netdata.gz.run \
    "https://github.com/netdata/netdata/releases/download/${VERSION}/netdata-${NETDATA_ARCH}-latest.gz.run" && \
  curl -fsSL -o /tmp/netdata.sha256sums.txt \
    "https://github.com/netdata/netdata/releases/download/${VERSION}/sha256sums.txt" && \
  (cd /tmp && grep -E " \*?\./netdata-${NETDATA_ARCH}-latest\.gz\.run\$" netdata.sha256sums.txt | awk '{print $1 "  netdata.gz.run"}' | sha256sum -c -) && \
  chmod +x /tmp/netdata.gz.run && \
  # Extract the payload only. The installer refuses to run with --target/--keep, and the payload is hard-wired to the /opt/netdata prefix (wrappers and shebangs), so it cannot be relocated to /app.
  /tmp/netdata.gz.run --accept --noexec --target /opt/netdata && \
  chown -R apps:apps /opt/netdata && chmod -R 755 /opt/netdata && \
  echo "**** cleanup ****" && \
  rm -f /tmp/netdata.gz.run

USER apps
COPY --chmod=0755 . /


EXPOSE 19999

VOLUME /config

WORKDIR /config
