# UNVERIFIED: pin a digest once ghcr.io/trueforge-org/steamcmd is published.
ARG VERSION=20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

COPY --chmod=0755 . /

EXPOSE 27015/udp 27015/tcp
VOLUME /config

USER apps
