FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

EXPOSE 2302/udp 27016/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
