# steamcmd tag 20180105-5build1 is not published in GHCR; use the published 20180105 tag (same digest as 20180105.0.0)
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

USER root

# The COPY below replaces /start.sh, which the base /usr/local/bin/steamcmd wrapper execs.
# Keep the base SteamCMD wrapper under a different name so the install step can still call it.
RUN cp /start.sh /usr/local/share/steamcmd/steamcmd-init.sh && \
  chmod 0755 /usr/local/share/steamcmd/steamcmd-init.sh && \
  chown apps:apps /usr/local/share/steamcmd/steamcmd-init.sh

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 27102/udp
EXPOSE 27131/udp

VOLUME /config
