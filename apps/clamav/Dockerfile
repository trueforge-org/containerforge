
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
# sha256 digests of the release assets for the VERSION in docker-bake.hcl, as published by GitHub
ARG CLAMAV_SHA256_AMD64="fff17fb1f8917d1ea1308c9736dabe376077458aba000a5dadcce7193a8c538c"
ARG CLAMAV_SHA256_ARM64="3df976260dd631936f945c7b92e32bf530f43dab05a8a469b3a8cbb5d83b6100"
USER root

ENV \
  HOME=/config \
  TMPDIR=/tmp

# UNVERIFIED: which runtime libraries the vendor .deb needs (apt resolves them, check with dpkg -I)
RUN echo "*** Installing ClamAV ***" && \
  case "${TARGETARCH}" in \
    amd64) DEB_ARCH=x86_64; SHA="${CLAMAV_SHA256_AMD64}" ;; \
    arm64) DEB_ARCH=aarch64; SHA="${CLAMAV_SHA256_ARM64}" ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/clamav.deb \
    "https://github.com/Cisco-Talos/clamav/releases/download/clamav-${VERSION}/clamav-${VERSION}.linux.${DEB_ARCH}.deb" && \
  echo "${SHA}  /tmp/clamav.deb" | sha256sum -c - && \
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
