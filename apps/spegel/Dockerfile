FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH

USER root

# Prebuilt static Go binary from the release. Checksums are from spegel_0.8.2_checksums.txt.
# Only amd64 and arm64 are pinned. 32-bit arm is not enabled.
# The tarball holds the binary at `spegel_linux_${TARGETARCH}/spegel` (checked on amd64 with `tar -tzv`); arm64 is assumed to follow the same goreleaser layout.
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) sha256=c925ba212cee2091d2ea522306812442aed48310375d1c1acbd80ed432bd1c8e ;; \
      arm64) sha256=0c3eefb5b77c9745f1291ca4f16169634c1fdae6e4028f025ff360c4bf821805 ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/spegel.tar.gz \
      "https://github.com/spegel-org/spegel/releases/download/v${VERSION}/spegel_${VERSION}_linux_${TARGETARCH}.tar.gz"; \
    echo "${sha256}  /tmp/spegel.tar.gz" | sha256sum -c -; \
    mkdir -p /app; \
    tar -xzf /tmp/spegel.tar.gz -C /app --strip-components=1 "spegel_linux_${TARGETARCH}/spegel"; \
    chmod 0755 /app/spegel; \
    rm -f /tmp/spegel.tar.gz

# UNVERIFIED: the release tarball ships a LICENSE. Copy it to /usr/share/licenses/spegel/ once confirmed.

ENV TMPDIR=/tmp

# Binary stays owned by root and is read-only at runtime.
RUN set -eux; \
    chown -R root:root /app; \
    chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

# No ports are exposed yet: the spegel registry and metrics ports were not confirmed from the CLI flags or docs.
# Host access (containerd socket, content path, registry config path) is a deployment concern, not part of the image.
ENTRYPOINT ["/start.sh"]
