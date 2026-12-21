FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH

USER root

ENV HOME=/config \
    TMPDIR=/tmp

# The vendor binary is x86-64 glibc only.
RUN test "${TARGETARCH}" = "amd64" || { echo "twonky-server: amd64 only" >&2; exit 1; }

# ffmpeg from apt replaces the static build the upstream image copied in. cgi-bin/ffmpeg.location points at /usr/bin/ffmpeg.
# The vendor serves the zip over plain http, so the pinned sha256 is the integrity check.
# The Terms PDFs ship in the zip. twonky.license is not copied, because it may be a purchased license key (UNVERIFIED).
RUN apt-get update && \
    apt-get install -y --no-install-recommends ffmpeg && \
    mkdir -p /app/twonky /usr/share/licenses/twonky-server && \
    curl -fsSL -o /tmp/twonky.zip "http://download.twonky.com/${VERSION}/twonky-x86-64-glibc-2.22-${VERSION}.zip" && \
    unzip -q /tmp/twonky.zip -d /app/twonky && \
    cp /app/twonky/NOTICES-Server.txt /usr/share/licenses/twonky-server/ && \
    cp /app/twonky/*.pdf /usr/share/licenses/twonky-server/ && \
    chmod 0755 /app/twonky/twonkyserver /app/twonky/twonkystarter && \
    chown -R root:root /app && chmod -R a+rX /app && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 9000/tcp 1900/udp
VOLUME /config
WORKDIR /config
CMD ["/start.sh"]
