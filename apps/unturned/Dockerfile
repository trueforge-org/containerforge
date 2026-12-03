FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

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
