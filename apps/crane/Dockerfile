FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

RUN \
  echo "**** install crane ****" && \
  case "${TARGETARCH}" in \
    amd64) GOARCH_ASSET=x86_64 ;; \
    arm64) GOARCH_ASSET=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  base="https://github.com/google/go-containerregistry/releases/download/v${VERSION}" && \
  mkdir -p /tmp/crane && \
  curl -fsSL -o "/tmp/go-containerregistry_Linux_${GOARCH_ASSET}.tar.gz" \
    "${base}/go-containerregistry_Linux_${GOARCH_ASSET}.tar.gz" && \
  curl -fsSL -o /tmp/checksums.txt \
    "${base}/checksums.txt" && \
  cd /tmp && \
  grep -F "  go-containerregistry_Linux_${GOARCH_ASSET}.tar.gz" checksums.txt > /tmp/checksum-line.txt && \
  sha256sum -c /tmp/checksum-line.txt && \
  tar xzf "/tmp/go-containerregistry_Linux_${GOARCH_ASSET}.tar.gz" -C /tmp/crane && \
  install -m 0755 /tmp/crane/crane /usr/local/bin/crane && \
  mkdir -p /usr/share/licenses/crane && \
  cp /tmp/crane/LICENSE /usr/share/licenses/crane/ && \
  rm -rf /tmp/*

# add local files
USER apps
COPY --chmod=0755 . /

WORKDIR /config

VOLUME /config
