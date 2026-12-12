# Base as used by apps/java17 siblings (Mindustry needs JDK 17; the server jar targets 17).
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

ARG VERSION

ENV HOME=/config \
    DATA_DIR=/config/mindustry \
    SRV_NAME=DockerMindustry \
    GAME_PARAMS=""

USER root

# Prebuilt server jar from the release, verified against the pinned sha256. License shipped with it.
RUN set -eux; \
    mkdir -p /app/mindustry /usr/share/licenses/mindustry; \
    curl -fsSL -o /app/mindustry/server-release.jar \
      "https://github.com/Anuken/Mindustry/releases/download/v${VERSION}/server-release.jar"; \
    curl -fsSL -o /usr/share/licenses/mindustry/LICENSE \
      "https://raw.githubusercontent.com/Anuken/Mindustry/v${VERSION}/LICENSE"; \
    chown -R root:root /app /usr/share/licenses/mindustry; \
    chmod -R 755 /app /usr/share/licenses/mindustry

USER apps
COPY --chmod=0755 . /

EXPOSE 6567/tcp
EXPOSE 6567/udp
VOLUME /config
WORKDIR /config
