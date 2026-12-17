
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TMPDIR=/tmp

RUN echo "*** Installing ClamAV ***" && \
  case "${TARGETARCH}" in \
    amd64) DEB_ARCH=x86_64 ;; \
    arm64) DEB_ARCH=aarch64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/clamav.deb \
    "https://github.com/Cisco-Talos/clamav/releases/download/clamav-${VERSION}/clamav-${VERSION}.linux.${DEB_ARCH}.deb" && \
  apt-get update && \
  apt-get install -y --no-install-recommends /tmp/clamav.deb && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/clamav && \
  curl -fsSL -o /usr/share/licenses/clamav/COPYING.txt \
    "https://raw.githubusercontent.com/Cisco-Talos/clamav/clamav-${VERSION}/COPYING.txt" && \
  echo "*** Cleaning Up ***" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 3310

VOLUME /config

CMD ["/start.sh"]
