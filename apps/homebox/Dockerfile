FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH

ENV HOME=/config

USER root

# The release tarball is checked against the release checksums.txt.
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) arch=x86_64 ;; \
        arm64) arch=arm64 ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    base="https://github.com/sysadminsmedia/homebox/releases/download/v${VERSION}"; \
    mkdir -p /tmp/homebox-src /app; \
    cd /tmp/homebox-src; \
    curl -fsSLO "${base}/homebox_Linux_${arch}.tar.gz"; \
    curl -fsSLO "${base}/checksums.txt"; \
    grep " homebox_Linux_${arch}.tar.gz\$" checksums.txt | sha256sum -c -; \
    tar -xzf "homebox_Linux_${arch}.tar.gz"; \
    install -m 0755 homebox /app/homebox; \
    chown -R apps:apps /app; \
    cd /; \
    rm -rf /tmp/homebox-src

USER apps
COPY --chmod=0755 . /

EXPOSE 7745
VOLUME /config

ENTRYPOINT ["/start.sh"]
