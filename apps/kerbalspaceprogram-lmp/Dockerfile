
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# No arm64 server build is published upstream, so fail early instead of shipping a broken image.
RUN \
  echo "**** check architecture ****" && \
  if [ "$TARGETARCH" != "amd64" ]; then \
    echo "no arm64 LunaMultiplayer server build is published" && exit 1; \
  fi

ENV \
  HOME=/config \
  DOTNET_CLI_HOME=/tmp \
  DOTNET_CLI_TELEMETRY_OPTOUT=1 \
  DOTNET_NOLOGO=1 \
  DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp \
  DOTNET_ROOT=/usr/lib/dotnet

# The .NET runtime from the Ubuntu 26.04 archive. The LMP 0.29.2 zip is a self-contained net6.0 publish, so start.sh runs its bundled apphost.
RUN \
  echo "**** install packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    aspnetcore-runtime-10.0 \
    unzip && \
  rm -rf /var/lib/apt/lists/*

# No checksum is published for the release zip (UNVERIFIED), so the download is pinned by VERSION only.
RUN \
  echo "**** install lmp server ****" && \
  mkdir -p /app/lmp && \
  curl -fsSL -o /tmp/lmp.zip \
    "https://github.com/LunaMultiplayer/LunaMultiplayer/releases/download/${VERSION}/LunaMultiplayer-Server-linux-x64-Release.zip" && \
  unzip -q /tmp/lmp.zip -d /app/lmp && \
  chmod -R 755 /app/lmp && \
  echo "**** link server write folders to /config ****" && \
  for d in Config Universe Plugins logs; do \
    ln -s "/config/${d}" "/app/lmp/LMPServer-linux-x64/${d}"; \
  done && \
  echo "**** cleanup ****" && \
  rm -f /tmp/lmp.zip
# UNVERIFIED: the licence file in the zip. Upstream is MIT; copy it to /usr/share/licenses/kerbalspaceprogram-lmp/ once confirmed.

USER apps
COPY --chmod=0755 . /


EXPOSE 8800/udp

VOLUME /config

WORKDIR /config
