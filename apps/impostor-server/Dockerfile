FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH

ENV DOTNET_ROOT=/usr/lib/dotnet \
    DOTNET_EnableDiagnostics=0 \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet-bundle \
    DOTNET_CLI_HOME=/tmp \
    ASPNETCORE_URLS=

USER root
WORKDIR /app

# The runtime package is versioned by .NET (10.0.x), not by VERSION, so it is not pinned to VERSION.
RUN apt-get update && apt-get install -y --no-install-recommends \
        aspnetcore-runtime-10.0 \
    && rm -rf /var/lib/apt/lists/*

# The release tarball has no published checksum, so the download is pinned to VERSION only.
RUN case "${TARGETARCH}" in \
      amd64) ARCH=x64 ;; \
      arm64) ARCH=arm64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && curl -fsSL -o /tmp/impostor.tar.gz "https://github.com/AeonLucid/Impostor/releases/download/v${VERSION}/Impostor-Server_${VERSION}_linux-${ARCH}.tar.gz" \
    && mkdir -p /app /defaults /usr/share/licenses/impostor-server \
    && tar -xzf /tmp/impostor.tar.gz -C /app \
    && mv /app/config.json /defaults/config.json \
    && curl -fsSL -o /usr/share/licenses/impostor-server/LICENSE "https://raw.githubusercontent.com/AeonLucid/Impostor/v${VERSION}/LICENSE" \
    && rm -f /tmp/impostor.tar.gz \
    && chmod 755 /app/Impostor.Server \
    && chown -R root:root /app /defaults /usr/share/licenses/impostor-server \
    && chmod -R 755 /app /defaults

USER apps
COPY --chmod=0755 . /

# UDP carries game traffic; TCP serves HTTP matchmaking on the same port.
EXPOSE 22023/tcp 22023/udp
VOLUME /config
WORKDIR /config
