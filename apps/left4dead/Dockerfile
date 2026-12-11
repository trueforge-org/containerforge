# UNVERIFIED digest: pin with `docker buildx imagetools inspect` once the published tag is checked.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27015/udp

VOLUME /config
