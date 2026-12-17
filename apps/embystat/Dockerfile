FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
ARG TARGETARCH

ENV HOME=/config \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1

USER root

# Upstream publishes no checksum, so the download is pinned to VERSION only.
RUN case "${TARGETARCH}" in \
      amd64) asset="EmbyStat-ubuntu-x64-v${VERSION}.zip" ;; \
      arm64) asset="EmbyStat-linux-arm-x64-v${VERSION}.zip" ;; \
      *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/embystat.zip \
      "https://github.com/mregni/EmbyStat/releases/download/${VERSION}/${asset}" \
 && mkdir -p /app/embystat \
 && (unzip -q /tmp/embystat.zip -d /app/embystat || true) \
 && test -f /app/embystat/EmbyStat \
 && test -f /app/embystat/EmbyStat.runtimeconfig.json \
 && chmod 0755 /app/embystat/EmbyStat \
 \
 # license (MIT per GitHub API; UNVERIFIED that LICENSE exists at the tag)
 && mkdir -p /usr/share/licenses/embystat \
 && curl -fsSL -o /usr/share/licenses/embystat/LICENSE \
      "https://raw.githubusercontent.com/mregni/EmbyStat/${VERSION}/LICENSE" \
 \
 # permissions and cleanup
 && chown -R root:root /app/embystat /usr/share/licenses/embystat \
 && chmod -R 755 /app/embystat \
 && rm -rf /tmp/*

# run as 568
USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 6555
VOLUME ["/config"]
