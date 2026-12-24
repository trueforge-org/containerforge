FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build
ARG VERSION
ARG TARGETARCH
USER root

ENV DOTNET_CLI_HOME=/tmp \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1 \
    NUGET_PACKAGES=/tmp/nuget

# The .NET SDK is installed to /tmp for the build only. git and wget are used by upstream's EmulatorJS script.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        libicu78 \
        wget \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh -c 10.0 --install-dir /tmp/dotnet-sdk

# A git clone instead of the tag tarball, because the tarball leaves out the EmulatorJS submodule.
RUN git clone --depth 1 --branch "${VERSION}" https://github.com/gaseous-project/gaseous-server.git /tmp/src

# appsettings.Production.json only adds a second listener on port 80, next to 5198, which a rootless user may not bind.
# .NET uses its own RIDs (x64, not amd64). Self-contained publish, so the runtime is not installed in the final stage.
RUN case "${TARGETARCH}" in \
        amd64) RID=linux-x64 ;; \
        arm64) RID=linux-arm64 ;; \
        *) echo "unsupported ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
 && export PATH=/tmp/dotnet-sdk:$PATH \
 && cd /tmp/src/gaseous-server \
 && dotnet publish gaseous-server.csproj -c Release -r "${RID}" --self-contained true -o /tmp/out \
 && rm /tmp/out/appsettings.Production.json

# Upstream's script checks out the EmulatorJS commit pinned by this release and downloads the matching cores.
# Copied after publish, as upstream does, so publish does not compress the cores.
RUN cd /tmp/src \
 && bash build/scripts/get-ejs-git.sh \
 && rm -rf /tmp/out/wwwroot/emulators/EmulatorJS \
 && cp -r gaseous-server/wwwroot/emulators/EmulatorJS /tmp/out/wwwroot/emulators/ \
 && rm -rf /tmp/out/wwwroot/emulators/EmulatorJS/.git \
 && test -s /tmp/out/wwwroot/emulators/EmulatorJS/data/loader.js \
 && test -s /tmp/out/wwwroot/emulators/EmulatorJS/data/cores/cores.json

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e
USER root

# libicu is needed by the .NET runtime. mariadb-client provides mariadb-dump: the app dumps the database before
# every schema change, also on an empty database, and exits when it can not. ffmpeg converts animated GIFs.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ffmpeg \
        libicu78 \
        mariadb-client \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build --chmod=0755 /tmp/out/ /app/gaseous-server/
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/gaseous-server/LICENSE

ENV INDOCKER=1 \
    HOME=/config

USER apps
COPY --chmod=0755 . /

WORKDIR /app/gaseous-server
EXPOSE 5198
VOLUME ["/config"]
