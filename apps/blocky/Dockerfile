FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH
USER root

ENV BLOCKY_CONFIG_FILE=/config/config.yml

RUN echo "*** Installing Blocky ***" && \
  case "${TARGETARCH}" in \
    amd64) blocky_arch="x86_64" ;; \
    arm64) blocky_arch="arm64" ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  archive="blocky_v${VERSION}_Linux_${blocky_arch}.tar.gz" && \
  curl -fsSL -o "/tmp/${archive}" \
    "https://github.com/0xERR0R/blocky/releases/download/v${VERSION}/${archive}" && \
  curl -fsSL -o /tmp/blocky_checksums.txt \
    "https://github.com/0xERR0R/blocky/releases/download/v${VERSION}/blocky_checksums.txt" && \
  (cd /tmp && grep " ${archive}\$" blocky_checksums.txt | sha256sum -c -) && \
  mkdir -p /tmp/blocky-src /app && \
  tar -xzf "/tmp/${archive}" -C /tmp/blocky-src && \
  install -m 0755 /tmp/blocky-src/blocky /app/blocky && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/blocky-src "/tmp/${archive}" /tmp/blocky_checksums.txt

USER apps
COPY --chmod=0755 . /

EXPOSE 4000 5353/tcp 5353/udp

VOLUME /config

CMD ["/start.sh"]
