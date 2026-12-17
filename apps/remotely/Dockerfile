FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7 AS buildstage

ARG VERSION
ARG TARGETARCH
USER root

# amd64: prebuilt release zip. arm64: no release asset, so build from source at the same tag.
# Ubuntu 26.04 only ships .NET 10 in apt, so .NET 8 (which Remotely targets) is installed
# from Microsoft at build time via the dotnet-install script.
RUN echo "*** Installing build packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    unzip \
    git \
    curl && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing dotnet 8 SDK (arm64 only; amd64 uses the prebuilt release zip) ***" && \
  if [ "$TARGETARCH" = "arm64" ]; then \
    curl -sL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
    chmod +x /tmp/dotnet-install.sh && \
    /tmp/dotnet-install.sh --channel 8.0 --install-dir /usr/share/dotnet && \
    rm -f /tmp/dotnet-install.sh; \
  fi

ENV DOTNET_ROOT=/usr/share/dotnet
ENV PATH=/usr/share/dotnet:$PATH

RUN echo "*** Installing Remotely ***" && \
  if [ "$TARGETARCH" = "amd64" ]; then \
    curl -fL -o \
      /tmp/remotely.zip \
      "https://github.com/immense/Remotely/releases/download/${VERSION}/Remotely_Server_Linux-x64.zip" && \
    mkdir -p /app && \
    unzip -q /tmp/remotely.zip -d /app && \
    rm /tmp/remotely.zip; \
  else \
    git clone --depth 1 --branch "${VERSION}" https://github.com/immense/Remotely /tmp/remotely-src && \
    # The wwwroot/lib files are already committed upstream, so skip libman restore (needs network to unpkg).
    sed -i '/Microsoft.Web.LibraryManager.Build/d' /tmp/remotely-src/Server/Server.csproj && \
    dotnet publish /tmp/remotely-src/Server/Server.csproj \
      -c Release -r linux-arm64 --self-contained false -o /app \
      -p:Version="${VERSION#v}" -p:InformationalVersion="${VERSION#v}" && \
    rm -rf /tmp/remotely-src; \
  fi

# LICENSE
RUN mkdir -p /usr/share/licenses/remotely && \
  (test -f /app/LICENSE && cp /app/LICENSE /usr/share/licenses/remotely/LICENSE || \
    curl -fL -o /usr/share/licenses/remotely/LICENSE \
      "https://raw.githubusercontent.com/immense/Remotely/${VERSION}/LICENSE") && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
USER root

# Remotely targets net8.0 and is framework-dependent; Ubuntu 26.04 only ships .NET 10 in apt,
# so install the aspnetcore 8 runtime from Microsoft at build time.
RUN curl -sL -o /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && \
  chmod +x /tmp/dotnet-install.sh && \
  /tmp/dotnet-install.sh --channel 8.0 --runtime aspnetcore --install-dir /usr/share/dotnet && \
  rm -f /tmp/dotnet-install.sh

ENV \
  ASPNETCORE_ENVIRONMENT=Production \
  ASPNETCORE_HTTP_PORTS=5000 \
  HOME=/config \
  DOTNET_CLI_TELEMETRY_OPTOUT=1 \
  DOTNET_ROOT=/usr/share/dotnet \
  PATH=/usr/share/dotnet:$PATH

COPY --from=buildstage /app /app
COPY --from=buildstage /usr/share/licenses/remotely /usr/share/licenses/remotely

USER apps
COPY --chmod=0755 . /

EXPOSE 5000

VOLUME /config

WORKDIR /app
