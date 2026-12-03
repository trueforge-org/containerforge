
# UNVERIFIED: no digest pinned for the .NET SDK image yet. Resolve it and pin it before merging.
FROM mcr.microsoft.com/dotnet/sdk:10.0@sha256:046c6df62a10abcd536338aeefa0aba0faa63d028f35250e50ef62feb2a034db AS build

ARG VERSION
ARG TARGETARCH
ENV \
  DOTNET_CLI_HOME=/tmp \
  NUGET_PACKAGES=/tmp/nuget

# arm64 only: amd64 uses the upstream prebuilt zip, so /out stays empty there.
# PlatformTarget=AnyCPU stops the transitive onnxruntime GPU Windows package from copying missing win-arm64 DLLs on linux-arm64.
# ErrorOnDuplicatePublishOutputFiles=false: microsoft.ml.onnxruntime and onnxruntime.gpu.windows both ship the Windows win-x64 onnxruntime.dll (NETSDK1152). Those Windows files are unused on linux and removed below.
# UNVERIFIED: the source archive layout (one top-level folder) and the wasm-tools workload step, copied from the upstream CI.
RUN mkdir -p /out && \
  if [ "${TARGETARCH}" = "arm64" ]; then \
    mkdir -p /src && \
    curl -fsSL "https://github.com/Webreaper/Damselfly/archive/refs/tags/${VERSION}.tar.gz" | tar xz --strip-components=1 -C /src && \
    cd /src && \
    apt-get update && \
    apt-get install -y --no-install-recommends python-is-python3 && \
    rm -rf /var/lib/apt/lists/* && \
    dotnet workload install wasm-tools && \
    dotnet publish Damselfly.Web.Server -r linux-arm64 -f net10.0 -c Release --self-contained true /p:Version=${VERSION} /p:PublishTrimmed=false /p:PlatformTarget=AnyCPU /p:ErrorOnDuplicatePublishOutputFiles=false -o /out && \
    rm -rf /out/runtimes/win-* /out/onnxruntime_providers*.dll; \
  fi

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  ASPNETCORE_URLS=http://0.0.0.0:6363 \
  DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet \
  DOTNET_TieredPGO=1 \
  COMPlus_EnableWriteXorExecute=0

# UNVERIFIED: libgdiplus may not exist in ubuntu 26.04. Drop it if apt cannot find it and the server runs without it.
RUN echo "*** Installing runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    exiftool \
    fontconfig \
    fonts-liberation \
    libgdiplus \
    libgomp1 \
    procps \
    unzip && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build /out/ /app/

# The release zip wraps damselfly-server-linux-${VERSION}.zip, which holds the server binary at its root. Both layers are unpacked into /app. No checksum is published upstream. Pin the zip sha256 once it is computed.
RUN echo "*** Installing Damselfly ${VERSION} ***" && \
  mkdir -p /app && \
  if [ "${TARGETARCH}" = "amd64" ]; then \
    curl -fsSL -o /tmp/damselfly.zip "https://github.com/Webreaper/Damselfly/releases/download/${VERSION}/Server-Dist-linux.zip" && \
    mkdir -p /tmp/damselfly && \
    unzip -q /tmp/damselfly.zip -d /tmp/damselfly && \
    unzip -q "/tmp/damselfly/damselfly-server-linux-${VERSION}.zip" -d /app && \
    rm -rf /tmp/damselfly /tmp/damselfly.zip; \
  fi && \
  chmod +x /app/Damselfly.Web.Server && \
  mkdir -p /config /thumbs /pictures && \
  chown -R apps:apps /app /config /thumbs /pictures

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 6363

VOLUME /config
VOLUME /thumbs
