FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237
# UNVERIFIED: no digest pin yet. Add the steamcmd image digest once it is confirmed.

ARG VERSION

# Steam app 302550 (Assetto Corsa dedicated server). UNVERIFIED: taken from the TrueCharts chart values, not confirmed on Steam.
ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  GAME_ID=302550 \
  VALIDATE=false

USER apps
COPY --chmod=0755 . /

VOLUME /config
