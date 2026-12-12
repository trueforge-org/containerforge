FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  DOTNET_CLI_HOME=/tmp \
  DOTNET_CLI_TELEMETRY_OPTOUT=1 \
  DOTNET_ROOT=/usr/local/share/dotnet \
  NUGET_PACKAGES=/tmp/nuget \
  PATH=/usr/local/share/dotnet:${PATH}

# The 26.04 archive has no dotnet-sdk-9.0, so the .NET 9 SDK comes from the official install script (as apps/webgrabplus does).
RUN apt-get update && \
  apt-get install -y --no-install-recommends libicu78 nodejs npm curl ca-certificates && \
  rm -rf /var/lib/apt/lists/* && \
  curl -fsSL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
  chmod +x /tmp/dotnet-install.sh && \
  /tmp/dotnet-install.sh -c 9.0 --install-dir /usr/local/share/dotnet && \
  rm -f /tmp/dotnet-install.sh

# No upstream checksum is published. The source is pinned by tag over HTTPS.
RUN curl -fsSL -o /tmp/src.tar.gz \
    "https://github.com/carlreid/StreamMaster/archive/refs/tags/${VERSION}.tar.gz" && \
  mkdir -p /tmp/src && \
  tar xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1 && \
  rm -f /tmp/src.tar.gz

# UNVERIFIED: project paths for the web UI and the API project. The upstream template does not show them.
# Upstream publishes -c Debug. Release is used here and is a deviation to note in the PR.
# dotnet takes x64 or arm64, so TARGETARCH is mapped.
# ARG VERSION is also an env var here, and MSBuild reads it as the package version, which needs x.y.z without the leading v.
RUN export VERSION="${VERSION#v}" && \
  case "${TARGETARCH}" in amd64) DOTNET_ARCH=x64 ;; arm64) DOTNET_ARCH=arm64 ;; *) exit 1 ;; esac && \
  cd /tmp/src/src/StreamMaster.WebUI && npm install && npm run build && \
  mkdir -p /tmp/src/src/StreamMaster.API/wwwroot && \
  cp -r dist/. /tmp/src/src/StreamMaster.API/wwwroot/ && \
  cd /tmp/src && \
  dotnet restore src/StreamMaster.API -a "${DOTNET_ARCH}" && \
  dotnet publish src/StreamMaster.API -c Release -o /tmp/publish /p:UseAppHost=false -a "${DOTNET_ARCH}" --no-restore && \
  install -Dm644 /tmp/src/LICENSE /tmp/publish-licenses/LICENSE

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  DOTNET_RUNNING_IN_CONTAINER=true \
  DOTNET_ROOT=/usr/local/share/dotnet \
  PATH=/usr/local/share/dotnet:${PATH} \
  ASPNETCORE_URLS=http://0.0.0.0:7095 \
  HOME=/tmp

# The 26.04 archive has no aspnetcore-runtime-9.0, so the ASP.NET Core 9 runtime comes from the official install script. ffmpeg is from apt.
RUN apt-get update && \
  apt-get install -y --no-install-recommends libicu78 ffmpeg curl ca-certificates && \
  rm -rf /var/lib/apt/lists/* && \
  curl -fsSL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
  chmod +x /tmp/dotnet-install.sh && \
  /tmp/dotnet-install.sh -c 9.0 --runtime aspnetcore --install-dir /usr/local/share/dotnet && \
  rm -rf /tmp/*

COPY --from=build /tmp/publish /app
COPY --from=build /tmp/publish-licenses/LICENSE /usr/share/licenses/streammaster/LICENSE
RUN chmod -R 755 /app

WORKDIR /app

USER apps
COPY --chmod=0755 . /

EXPOSE 7095

VOLUME /config

STOPSIGNAL SIGINT
