FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG NPVR_SHA256

USER root

# UNVERIFIED: package names on Ubuntu 26.04 (libcurl4t64, libssl3t64, libmediainfo0v5, libdvbv5-0, dtv-scan-tables).
# Drop the DVB packages if only network tuners are supported.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        acl \
        ca-certificates \
        curl \
        dtv-scan-tables \
        dvb-tools \
        ffmpeg \
        libcurl4t64 \
        libdvbv5-0 \
        libgdiplus \
        libicu78 \
        libmediainfo0v5 \
        libssl3t64 \
        mediainfo \
        unzip \
    && rm -rf /var/lib/apt/lists/* /tmp/*

# The aspnetcore-runtime-8.0 apt package is not in the Ubuntu 26.04 archive, so the .NET 8 ASP.NET Core
# runtime comes from Microsoft's dotnet-install.sh (same approach as apps/webgrabplus). The script
# publishes no checksum, so this download is not checksum-verified. The runtime is linked into /usr/bin
# so that `dotnet` is on PATH for start.sh and the container tests.
RUN curl -fsSL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
    chmod +x /tmp/dotnet-install.sh && \
    /tmp/dotnet-install.sh -c 8.0 --runtime aspnetcore --install-dir /usr/share/dotnet && \
    ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet && \
    rm -f /tmp/dotnet-install.sh && \
    rm -rf /tmp/*

# The zip URL has no version and changes with each upstream release. NPVR_SHA256 must be bumped by hand.
RUN curl -fL -o /tmp/NPVR.zip "http://nextpvr.com/stable/linux/NPVR.zip" && \
    echo "${NPVR_SHA256}  /tmp/NPVR.zip" | sha256sum -c - && \
    install -d /app/nextpvr && \
    unzip -q /tmp/NPVR.zip -d /app/nextpvr && \
    rm -f /tmp/NPVR.zip && \
    install -D /app/nextpvr/LICENSE.txt /usr/share/licenses/nextpvr/LICENSE.txt

ENV HOME=/config \
    DOTNET_CLI_HOME=/tmp/dotnet \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet-bundle \
    DOTNET_EnableDiagnostics=0

USER apps
COPY --chmod=0755 . /

EXPOSE 8866
EXPOSE 16891/udp

VOLUME /config

CMD ["/start.sh"]
