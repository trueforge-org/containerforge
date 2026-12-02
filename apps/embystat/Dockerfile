FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH

ENV HOME=/config \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1

USER root

# download the self-contained upstream build for the target architecture
# NOTE: the sha256 values are local pins (upstream publishes no checksum); re-pin when VERSION changes
# NOTE: unzip exits non-zero on backslash-named entries in the zip, so failures are tolerated
RUN case "${TARGETARCH}" in \
      amd64) asset="EmbyStat-ubuntu-x64-v${VERSION}.zip"; sha="f6c14b1708785b2ef107e935ec7dfc9544b1b6a34ac8f55c291c472654897e51" ;; \
      arm64) asset="EmbyStat-linux-arm-x64-v${VERSION}.zip"; sha="ac10885c02ad2a4fbd26c3211a86b01ae82cb4ca52ac59182e7595a939465dfe" ;; \
      *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/embystat.zip \
      "https://github.com/mregni/EmbyStat/releases/download/${VERSION}/${asset}" \
 && echo "${sha}  /tmp/embystat.zip" | sha256sum -c - \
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
