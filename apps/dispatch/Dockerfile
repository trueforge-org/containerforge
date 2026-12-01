FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a

ARG VERSION
ARG TARGETARCH

USER root

ENV HOME=/config

# Static Go binary from the upstream release. The release checksums.txt is verified at build time.
RUN case "${TARGETARCH}" in amd64) ARCH=x64 ;; arm64) ARCH=arm64 ;; *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; esac && \
    VER="${VERSION#v}" && \
    curl -fsSL -o /tmp/dispatch.tar.gz "https://github.com/khlieng/dispatch/releases/download/${VERSION}/dispatch_${VER}_linux_${ARCH}.tar.gz" && \
    curl -fsSL -o /tmp/checksums.txt "https://github.com/khlieng/dispatch/releases/download/${VERSION}/checksums.txt" && \
    (cd /tmp && grep " dispatch_${VER}_linux_${ARCH}.tar.gz\$" checksums.txt | sed 's#  .*#  dispatch.tar.gz#' | sha256sum -c -) && \
    tar xzf /tmp/dispatch.tar.gz -C /app dispatch && \
    chown -R apps:apps /app && chmod -R 755 /app && \
    rm /tmp/dispatch.tar.gz /tmp/checksums.txt

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
