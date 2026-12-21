# Base: ContainerForge steamcmd (amd64 only, same as the game). Tag = apps/steamcmd VERSION.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

# Steam app 233780 is installed at first start (see start.sh). Game version is not pinned.
# Server ports (chart lists 2302 to 2306 game/query/steam ports; UDP per chart mainudp, see settings.yaml).
EXPOSE 2302/udp 2303/udp 2304/udp 2305/udp 2306/udp

USER apps
COPY --chmod=0755 . /

VOLUME /config
