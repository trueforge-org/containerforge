FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS buildstage

ARG VERSION
ARG TARGETARCH
USER root

# amd64: prebuilt release zip. It is self-contained (Remotely_Server.runtimeconfig.json lists
# Microsoft.NETCore.App 8.0.7 under includedFrameworks), so no .NET runtime is installed in the image.
# arm64: no release asset, so build from source at the same tag. Ubuntu 26.04 has no .NET 8 packages
# (only 10.0), so the arm64 build uses dotnet-sdk-10.0 to publish the net8.0 app self-contained.
RUN echo "*** Installing build packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    unzip \
    git && \
  if [ "$TARGETARCH" = "arm64" ]; then \
    apt-get install -y --no-install-recommends dotnet-sdk-10.0; \
  fi

RUN echo "*** Installing Remotely ***" && \
  if [ "$TARGETARCH" = "amd64" ]; then \
    curl -fL -o \
      /tmp/remotely.zip \
      "https://github.com/immense/Remotely/releases/download/${VERSION}/Remotely_Server_Linux-x64.zip" && \
    mkdir -p /app && \
    unzip -q /tmp/remotely.zip -d /app && \
    rm /tmp/remotely.zip; \
  else \
    curl -fL -o /tmp/remotely-src.tar.gz \
      "https://github.com/immense/Remotely/archive/refs/tags/${VERSION}.tar.gz" && \
    mkdir -p /tmp/remotely-src && \
    tar -xzf /tmp/remotely-src.tar.gz -C /tmp/remotely-src --strip-components=1 && \
    rm /tmp/remotely-src.tar.gz && \
    env -u VERSION dotnet publish /tmp/remotely-src/Server/Server.csproj \
      -c Release -r linux-arm64 --self-contained true -o /app && \
    rm -rf /tmp/remotely-src; \
  fi

# The release zip has no top-level LICENSE, so it is fetched from the tag
RUN mkdir -p /usr/share/licenses/remotely && \
  (test -f /app/LICENSE && cp /app/LICENSE /usr/share/licenses/remotely/LICENSE || \
    curl -fL -o /usr/share/licenses/remotely/LICENSE \
      "https://raw.githubusercontent.com/immense/Remotely/${VERSION}/LICENSE") && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION

# Both build paths publish self-contained, so the runtime stage needs no .NET install.
ENV \
  ASPNETCORE_ENVIRONMENT=Production \
  ASPNETCORE_HTTP_PORTS=5000 \
  HOME=/config \
  DOTNET_CLI_TELEMETRY_OPTOUT=1

COPY --from=buildstage /app /app
COPY --from=buildstage /usr/share/licenses/remotely /usr/share/licenses/remotely

USER apps
COPY --chmod=0755 . /

EXPOSE 5000

VOLUME /config

WORKDIR /app
