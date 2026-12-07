
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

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
    amd64) TS_ARCH=x64; TS_SHA256=deb9189acbdbd2ee0f0a06fffe15358033859a4ba842b22f79a84bda68600105; \
           DN_RID=linux-x64; DN_SHA512=6a80895a9f43d36ff95ee79103b6006d803d2aae9d82c6df14962e6ad2e7f8843bf31b9440baa9d44a3d931b805698d3944f8a5573dac2f33e339a55cf2cd370 ;; \
    arm64) TS_ARCH=arm64; TS_SHA256=bc97babbff40e4291757b000486a82f9bbc2a0bc1360ec2a4213a84b1b772b98; \
           DN_RID=linux-arm64; DN_SHA512=0606e212e46a7fe4d2a4a11cdb52f2be4a18e68d2bd564a724abecc624a8b347b6d0ce976b94f60b7863277fee74b416d89e8c4a50b74e3addb324ee36489fc9 ;; \
    *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
  esac && \
  echo "**** install .NET 9.0.23 runtime (TShock.Server is framework-dependent on net9.0) ****" && \
  curl -fL -o /tmp/dotnet-runtime.tar.gz \
    "https://builds.dotnet.microsoft.com/dotnet/Runtime/9.0.23/dotnet-runtime-9.0.23-${DN_RID}.tar.gz" && \
  echo "${DN_SHA512}  /tmp/dotnet-runtime.tar.gz" | sha512sum -c - && \
  mkdir -p /usr/local/dotnet && \
  tar xzf /tmp/dotnet-runtime.tar.gz -C /usr/local/dotnet && \
  rm -f /tmp/dotnet-runtime.tar.gz && \
  mkdir -p /tmp/tshock-src && \
  curl -fL -o \
    /tmp/tshock.zip \
    "https://github.com/Pryaxis/TShock/releases/download/v${VERSION}/TShock-${VERSION}-for-Terraria-${TERRARIA_VERSION}-linux-${TS_ARCH}-Release.zip" && \
  echo "${TS_SHA256}  /tmp/tshock.zip" | sha256sum -c - && \
  unzip -q /tmp/tshock.zip -d /tmp/tshock-src && \
  echo "**** unpack the inner tar the release zip wraps ****" && \
  tar -xf /tmp/tshock-src/*.tar -C /tmp/tshock-src && \
  rm -f /tmp/tshock-src/*.tar && \
  echo "**** install licence (the release zip has none; COPYING at the tag is GPL-3.0) ****" && \
  curl -fL -o /tmp/tshock-COPYING \
    "https://raw.githubusercontent.com/Pryaxis/TShock/v${VERSION}/COPYING" && \
  echo "c53a65c2fd561c87eaabf1072ef5dcab8653042bc15308465f52413585eb6271  /tmp/tshock-COPYING" | sha256sum -c - && \
  install -D -m 0644 \
    /tmp/tshock-COPYING \
    /usr/share/licenses/terraria-tshock/LICENSE && \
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
