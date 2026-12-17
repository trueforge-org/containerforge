
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

# set version label
ARG VERSION
ARG TERRARIA_VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
    DOTNET_ROOT=/usr/local/dotnet \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    PATH=/usr/local/dotnet:${PATH}

RUN \
  echo "**** install runtime tools ****" && \
  (command -v unzip >/dev/null 2>&1 || ( \
    apt-get update && \
    apt-get install -y --no-install-recommends unzip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*)) && \
  echo "**** fetch tshock ${VERSION} for Terraria ${TERRARIA_VERSION} ****" && \
  case "${TARGETARCH}" in \
    amd64) TS_ARCH=x64; DN_RID=linux-x64 ;; \
    arm64) TS_ARCH=arm64; DN_RID=linux-arm64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
  esac && \
  echo "**** install .NET 9.0.23 runtime (TShock.Server is framework-dependent on net9.0) ****" && \
  curl -fL -o /tmp/dotnet-runtime.tar.gz \
    "https://builds.dotnet.microsoft.com/dotnet/Runtime/9.0.23/dotnet-runtime-9.0.23-${DN_RID}.tar.gz" && \
  curl -fL -o /tmp/dotnet-runtime.tar.gz.sha512 \
    "https://builds.dotnet.microsoft.com/dotnet/Runtime/9.0.23/dotnet-runtime-9.0.23-${DN_RID}.tar.gz.sha512" && \
  echo "$(cut -d' ' -f1 /tmp/dotnet-runtime.tar.gz.sha512)  /tmp/dotnet-runtime.tar.gz" | sha512sum -c - && \
  mkdir -p /usr/local/dotnet && \
  tar xzf /tmp/dotnet-runtime.tar.gz -C /usr/local/dotnet && \
  rm -f /tmp/dotnet-runtime.tar.gz /tmp/dotnet-runtime.tar.gz.sha512 && \
  mkdir -p /tmp/tshock-src && \
  curl -fL -o \
    /tmp/tshock.zip \
    "https://github.com/Pryaxis/TShock/releases/download/v${VERSION}/TShock-${VERSION}-for-Terraria-${TERRARIA_VERSION}-linux-${TS_ARCH}-Release.zip" && \
  unzip -q /tmp/tshock.zip -d /tmp/tshock-src && \
  echo "**** unpack the inner tar the release zip wraps ****" && \
  tar -xf /tmp/tshock-src/*.tar -C /tmp/tshock-src && \
  rm -f /tmp/tshock-src/*.tar && \
  echo "**** move server files into place ****" && \
  mv /tmp/tshock-src /app/tshock && \
  chown -R apps:apps /app/tshock && \
  chmod -R 755 /app/tshock && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/*

# add local files
USER apps
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 7777
VOLUME /config

WORKDIR /config
