
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

RUN \
  echo "**** install dotnet runtime and ffmpeg ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    aspnetcore-runtime-10.0 \
    dotnet-runtime-10.0 \
    ffmpeg \
    xz-utils && \
  echo "**** fetch fileflows ****" && \
  curl -fL -o /tmp/fileflows.tar.xz https://fileflows.com/downloads/tarxz && \
  mkdir -p /app/fileflows && \
  tar -xJf /tmp/fileflows.tar.xz -C /app/fileflows && \
  grep -q "FileFlows.Server/${VERSION}\." /app/fileflows/Server/FileFlows.Server.deps.json && \
  echo "**** remap writable paths to /config and /tmp ****" && \
  ln -s /config/Data /app/fileflows/Data && \
  rm -f /app/fileflows/server-upgrade.bat /app/fileflows/server-upgrade.sh && \
  ln -s /config/Logs /app/fileflows/Logs && \
  ln -s /config/Plugins /app/fileflows/Plugins && \
  ln -s /config/Templates /app/fileflows/Templates && \
  ln -s /config/ManuallyAdded /app/fileflows/ManuallyAdded && \
  ln -s /tmp/fileflows-temp /app/fileflows/Temp && \
  ln -s /config/DockerMods /app/DockerMods && \
  ln -s /config/common /app/common && \
  ln -s /tmp/startup.log /app/startup.log && \
  echo "**** install licenses ****" && \
  mkdir -p /usr/share/licenses/fileflows && \
  cp /app/fileflows/Server/third-party.txt /usr/share/licenses/fileflows/ && \
  chmod -R a+rX /app/fileflows && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

ENV HOME=/config \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet \
    DOTNET_CLI_HOME=/tmp \
    NUGET_PACKAGES=/tmp/nuget \
    DOTNET_EnableDiagnostics=0 \
    ASPNETCORE_URLS=http://0.0.0.0:19200

# /app stays root-owned and read-only for the runtime user
USER apps
# copy local files
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 19200
VOLUME /config

WORKDIR /app/fileflows/Server
