# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
ARG SHA256
# The www.urbanterror.info download page only serves an HTML page with a session key link, so the pinned full release zip from the official mirror is used instead.
ARG DL_URL=https://mirror2.urbanterror.info/UrbanTerror434_full.zip

USER root

# The server binary is x86_64 only (image-all lists linux/amd64 only). Fail early on other architectures.
RUN test "${TARGETARCH}" = "amd64"

# UNVERIFIED: curl and ca-certificates are assumed to come from the base image. Check with apt-cacher or dpkg -l.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libsdl2-2.0-0 \
        unzip && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Download the game, verify it against the pinned sha256, and extract it to /app.
# /app is read-only at runtime, so start.sh copies the server config into /config and never writes here.
# The zip holds a single UrbanTerror43/ folder, which becomes /app. Windows, macOS and 32-bit binaries are skipped.
RUN curl -fL -o /tmp/UrbanTerror.zip "${DL_URL}" && \
    echo "${SHA256}  /tmp/UrbanTerror.zip" | sha256sum -c - && \
    unzip -q /tmp/UrbanTerror.zip -d /tmp/urt \
        -x "UrbanTerror43/*.exe" "UrbanTerror43/*.i386" "UrbanTerror43/Quake3-UrT.app/*" "UrbanTerror43/Quake3-UrT.x86_64" && \
    mv /tmp/urt/UrbanTerror43 /app && \
    rm -rf /tmp/UrbanTerror.zip /tmp/urt && \
    chown -R root:root /app && \
    chmod -R go-w /app && \
    chmod 0755 /app/Quake3-UrT-Ded.x86_64

ENV GAME_PORT=27960 \
    CONFIG_NAME=server.cfg \
    START_PARAMS="" \
    HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 27960/udp
VOLUME /config

CMD ["/start.sh"]
