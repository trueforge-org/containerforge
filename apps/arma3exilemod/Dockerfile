# steamcmd tag 20180105-5build1 is not published in GHCR; use the published 20180105 tag (same digest as 20180105.0.0)
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config \
    STEAM_APP_IDS=233780 \
    STEAM_INSTALL_DIR=/config/arma3exilemod

# Keep the base SteamCMD bootstrap script, because this app replaces /start.sh.
USER root
RUN cp /start.sh /usr/local/bin/steamcmd-base.sh && \
    chmod 0755 /usr/local/bin/steamcmd-base.sh && \
    mkdir -p /config/arma3exilemod && \
    chown -R apps:apps /config

COPY --chmod=0755 start.sh /start.sh
USER apps
COPY --chmod=0755 . /

EXPOSE 2302/udp 2303/udp 2304/udp 2305/udp 2306/udp
VOLUME /config
ENTRYPOINT ["/start.sh"]
