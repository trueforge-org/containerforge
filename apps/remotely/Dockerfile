FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS buildstage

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
    # Neutralise LibMan: the scoped client libraries it restores from unpkg are \
    # not needed for the server to serve its HTTP API, and unpkg restore fails \
    # consistently (not flakily) on this tag. An empty libraries list lets the \
    # Microsoft.Web.LibraryManager.Build restore step succeed. \
    echo '{"version":"1.0","defaultProvider":"cdnjs","libraries":[]}' \
      > /tmp/remotely-src/Server/libman.json && \
    for i in 1 2 3; do \
      env -u VERSION dotnet publish /tmp/remotely-src/Server/Server.csproj \
        -c Release -r linux-arm64 --self-contained true -o /app && break; \
      [ "$i" = 3 ] && exit 1; \
      echo "dotnet publish failed, retry $i"; sleep 10; \
    done && \
    rm -rf /tmp/remotely-src; \
  fi

RUN chown -R apps:apps /app && \
  chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

# Both build paths publish self-contained, so the runtime stage needs no .NET install.
ENV \
  ASPNETCORE_ENVIRONMENT=Production \
  ASPNETCORE_HTTP_PORTS=5000 \
  HOME=/config \
  DOTNET_CLI_TELEMETRY_OPTOUT=1

COPY --from=buildstage /app /app

USER apps
COPY --chmod=0755 . /

EXPOSE 5000

VOLUME /config

WORKDIR /app
