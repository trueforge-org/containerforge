FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION
ARG VENDOR

ENV HOME=/config \
    TMPDIR=/tmp

# Replaces the base /start.sh (plan section 10). Rename if that matters.
COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/start.sh"]

EXPOSE 27015/udp

VOLUME /config
