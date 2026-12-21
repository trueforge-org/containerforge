FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH

USER root

ENV HOME=/config

# bzip2 is not in the ubuntu base. libstdc++6 is probably already present (UNVERIFIED; drop it if dpkg -l shows it).
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends bzip2 libstdc++6; \
    rm -rf /var/lib/apt/lists/*

# amd64 only: the vendor ships no arm64 server build.
RUN set -eux; \
    [ "${TARGETARCH}" = "amd64" ] || { echo "teamspeak3 supports linux/amd64 only" >&2; exit 1; }; \
    curl -fsSL -o /tmp/ts3.tar.bz2 "https://files.teamspeak-services.com/releases/server/${VERSION}/teamspeak3-server_linux_amd64-${VERSION}.tar.bz2"; \
    tar -xjf /tmp/ts3.tar.bz2 -C /app --strip-components=1; \
    mkdir -p /usr/share/licenses/teamspeak3; \
    cp /app/LICENSE /app/3RD_PARTY_LICENSES /usr/share/licenses/teamspeak3/; \
    mv /app/*.so /app/redist/* /usr/local/lib/; \
    rmdir /app/redist; \
    ldconfig; \
    chown -R apps:apps /app; \
    chmod -R 755 /app; \
    rm -f /tmp/ts3.tar.bz2

# Do NOT set TS3SERVER_LICENSE here: the user must accept the license explicitly.

USER apps
COPY --chmod=0755 . /

EXPOSE 9987/udp 10011/tcp 30033/tcp

VOLUME /config

WORKDIR /config
