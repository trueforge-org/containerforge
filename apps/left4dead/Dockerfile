# UNVERIFIED digest: pin with `docker buildx imagetools inspect` once the published tag is checked.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27015/udp

VOLUME /config
