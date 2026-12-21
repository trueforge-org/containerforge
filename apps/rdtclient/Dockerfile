
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
USER root

# UNVERIFIED: ASP.NET Core 10.0 runtime for glibc. Upstream only ships a musl tarball. Confirm the package name and availability on ubuntu 26.04 (Microsoft feed or archive). If neither works, stop: the app cannot be built on this base.
# UNVERIFIED: the ASPNETCORE_URLS bind address. Remove it if the app already listens on all interfaces.
ENV \
  HOME=/config \
  XDG_CONFIG_HOME=/config/xdg \
  DOTNET_ROOT=/usr/share/dotnet \
  ASPNETCORE_URLS=http://0.0.0.0:6500

RUN echo "*** Installing unzip ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    unzip && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# Ubuntu ships no .NET 11 packages, so the ASP.NET Core 11.0 runtime comes from Microsoft's installer.
RUN echo "*** Installing ASP.NET Core 11.0 runtime ***" && \
  curl -fsSL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
  bash /tmp/dotnet-install.sh --channel 11.0 --runtime aspnetcore --install-dir /usr/share/dotnet && \
  ln -s /usr/share/dotnet/dotnet /usr/local/bin/dotnet && \
  rm -f /tmp/dotnet-install.sh

# Upstream publishes no checksum for this asset.
# UNVERIFIED: the sha256 below must be self-computed from the first download and pinned before merge.
RUN echo "*** Installing RDT Client v${VERSION} ***" && \
  curl -fsSL -o /tmp/RealDebridClient.zip \
    "https://github.com/rogerfar/rdt-client/releases/download/v${VERSION}/RealDebridClient.zip" && \
  mkdir -p /app && \
  unzip -q /tmp/RealDebridClient.zip -d /app && \
  rm /tmp/RealDebridClient.zip && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  install -d /data && ln -s /config/db /data/db

# UNVERIFIED: the release zip has no LICENSE file, so it is fetched from the tag.
RUN install -d /usr/share/licenses/rdtclient && \
  curl -fsSL -o /usr/share/licenses/rdtclient/LICENSE \
    "https://raw.githubusercontent.com/rogerfar/rdt-client/v${VERSION}/LICENSE"

USER apps
COPY --chmod=0755 . /

EXPOSE 6500

VOLUME /config
