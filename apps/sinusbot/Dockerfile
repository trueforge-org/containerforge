# The TeamSpeak client needs libxml2.so.2, which Ubuntu 26.04 replaced with an incompatible libxml2.so.16.
FROM docker.io/library/debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS libxml2
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends libxml2; \
    rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

# The vendor tarball is a closed-source amd64 binary. Refuse any other arch.
# UNVERIFIED: no checksum is published for the tarball, so none is checked here.
RUN set -eux; \
    if [ "${TARGETARCH}" != "amd64" ]; then \
        echo "sinusbot is amd64 only (got ${TARGETARCH})" >&2; \
        exit 1; \
    fi

# Upstream generates en_US.UTF-8. C.UTF-8 is used instead. UNVERIFIED that the bot needs en_US.
ENV HOME=/tmp/home \
    DENO_DIR=/tmp/deno \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

# Upstream's package list. Xvfb is the display the TeamSpeak client runs on.
# Text-to-speech and x11vnc are left out.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        bzip2 \
        ca-certificates \
        curl \
        libasound2t64 \
        libatomic1 \
        libegl1 \
        libevent-2.1-7t64 \
        libgl1 \
        libglib2.0-0 \
        libice6 \
        liblcms2-2 \
        libnss3 \
        libpci3 \
        libsm6 \
        libxcb-icccm4 \
        libxcb-image0 \
        libxcb-keysyms1 \
        libxcb-randr0 \
        libxcb-render-util0 \
        libxcb-shape0 \
        libxcb-xinerama0 \
        libxcb-xkb1 \
        libxcomposite1 \
        libxcursor1 \
        libxdamage1 \
        libxext6 \
        libxi6 \
        libxkbcommon-x11-0 \
        libxkbcommon0 \
        libxrandr2 \
        libxslt1.1 \
        libxtst6 \
        procps \
        python3 \
        unzip \
        xvfb; \
    rm -rf /var/lib/apt/lists/*

# Tarball at a fixed vendor URL. Extracted under /app, which is read-only at runtime.
# Upstream install.sh renames scripts -> default_scripts and symlinks data, config and private.dat.
# The same symlinks are made here, pointing into /config, so the state lives on the volume.
RUN set -eux; \
    mkdir -p /app/sinusbot; \
    curl -fsSL -o /tmp/sinusbot.tar.bz2 \
        "https://michael.frie.se/sinusbot-${VERSION}-amd64.tar.bz2"; \
    tar -xjf /tmp/sinusbot.tar.bz2 -C /app/sinusbot; \
    rm -f /tmp/sinusbot.tar.bz2; \
    cd /app/sinusbot; \
    if [ -d scripts ]; then mv scripts default_scripts; fi; \
    ln -sfn /config/data /app/sinusbot/data; \
    ln -sfn /config/scripts /app/sinusbot/scripts; \
    ln -sfn /config/config.ini /app/sinusbot/config.ini; \
    ln -sfn /config/data/private.dat /app/sinusbot/private.dat; \
    chmod -R a+rX /app/sinusbot; \
    rm -rf /tmp/*

# yt-dlp plays links from YouTube and other sites. It needs python3, and Deno to solve YouTube's JavaScript checks.
ARG YTDLP_VERSION
ARG DENO_VERSION
RUN set -eux; \
    mkdir /tmp/dl; \
    cd /tmp/dl; \
    curl -fsSLO "https://github.com/yt-dlp/yt-dlp/releases/download/${YTDLP_VERSION}/yt-dlp"; \
    curl -fsSLO "https://github.com/yt-dlp/yt-dlp/releases/download/${YTDLP_VERSION}/SHA2-256SUMS"; \
    grep ' yt-dlp$' SHA2-256SUMS | sha256sum -c -; \
    curl -fsSLO "https://github.com/denoland/deno/releases/download/v${DENO_VERSION}/deno-x86_64-unknown-linux-gnu.zip"; \
    curl -fsSLO "https://github.com/denoland/deno/releases/download/v${DENO_VERSION}/deno-x86_64-unknown-linux-gnu.zip.sha256sum"; \
    sha256sum -c deno-x86_64-unknown-linux-gnu.zip.sha256sum; \
    install -m 0755 yt-dlp /usr/local/bin/yt-dlp; \
    unzip -q deno-x86_64-unknown-linux-gnu.zip -d /usr/local/bin; \
    chmod 0755 /usr/local/bin/deno; \
    echo 'YoutubeDLPath = "/usr/local/bin/yt-dlp"' >> /app/sinusbot/config.ini.dist; \
    rm -rf /tmp/*

# TeamSpeak 3 client the bot drives. The path matches TS3Path in config.ini.dist.
# The bot refuses to start without its plugin in the client ("Library not found"). The GLX library is removed as upstream does.
# The installer asks for the licence on stdin, so it is fed "y" with --noexec to skip its install step.
ARG TS3_VERSION=3.6.2
USER root

RUN set -eux; \
    curl -fsSL -o /tmp/ts3.run \
        "https://files.teamspeak-services.com/releases/client/${TS3_VERSION}/TeamSpeak3-Client-linux_amd64-${TS3_VERSION}.run"; \
    echo y > /tmp/ts3.answer; \
    sh /tmp/ts3.run --noexec --target /opt/sinusbot/TeamSpeak3-Client-linux_amd64 < /tmp/ts3.answer > /dev/null; \
    test -x /opt/sinusbot/TeamSpeak3-Client-linux_amd64/ts3client_linux_amd64; \
    mkdir -p /opt/sinusbot/TeamSpeak3-Client-linux_amd64/plugins; \
    cp /app/sinusbot/plugin/libsoundbot_plugin.so /opt/sinusbot/TeamSpeak3-Client-linux_amd64/plugins/; \
    rm -f /opt/sinusbot/TeamSpeak3-Client-linux_amd64/xcbglintegrations/libqxcb-glx-integration.so; \
    chmod -R a+rX /opt/sinusbot; \
    rm -rf /tmp/*

# Placed in the client's own folder, so nothing else in the image uses it.
COPY --from=libxml2 --chmod=0755 /usr/lib/x86_64-linux-gnu/libxml2.so.2 /opt/sinusbot/TeamSpeak3-Client-linux_amd64/

USER apps
COPY --chmod=0755 . /

EXPOSE 8087
VOLUME /config

WORKDIR /app/sinusbot
