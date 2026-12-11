FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff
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
