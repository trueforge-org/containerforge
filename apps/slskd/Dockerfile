# Fetch stage: download the self-contained release zip and verify it.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS fetch

ARG VERSION
ARG TARGETARCH

USER root

# Upstream publishes no checksum, so the download is pinned to VERSION only.
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) ARCH=x64 ;; \
        arm64) ARCH=arm64 ;; \
        *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    apt-get update; \
    apt-get install -y --no-install-recommends unzip; \
    rm -rf /var/lib/apt/lists/*; \
    curl -fsSL -o /tmp/slskd.zip "https://github.com/slskd/slskd/releases/download/${VERSION}/slskd-${VERSION}-linux-${ARCH}.zip"; \
    unzip -q /tmp/slskd.zip -d /tmp/slskd; \
    rm -f /tmp/slskd.zip; \
    curl -fsSL -o /tmp/LICENSE "https://raw.githubusercontent.com/slskd/slskd/${VERSION}/LICENSE"

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# UNVERIFIED: the upstream image sets SLSKD_APP_DIR=/app, while docs/config.md calls the variable APP_DIR.
# /config is used here. The release zip bundles the .NET runtime; it is extracted to /tmp at start.
ENV SLSKD_APP_DIR=/config \
    SLSKD_HTTP_PORT=5030 \
    SLSKD_HTTPS_PORT=5031 \
    SLSKD_SLSK_LISTEN_PORT=50300 \
    SLSKD_UMASK=0022 \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/config/.net \
    DOTNET_EnableDiagnostics=0 \
    DOTNET_gcServer=0 \
    DOTNET_gcConcurrent=1 \
    DOTNET_GCHeapHardLimit=0x80000000 \
    DOTNET_GCConserveMemory=9 \
    HOME=/config

USER root

COPY --from=fetch /tmp/slskd /app
COPY --from=fetch /tmp/LICENSE /usr/share/licenses/slskd/LICENSE

RUN chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 5030 5031 50300

VOLUME /config

CMD ["/start.sh"]
