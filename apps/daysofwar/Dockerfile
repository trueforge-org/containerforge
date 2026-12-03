FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

USER root
# This image replaces /start.sh, and the base steamcmd wrapper calls /start.sh,
# so keep the base script under another name for start.sh to call.
RUN cp /start.sh /usr/local/bin/steamcmd-base.sh && \
    chmod 0755 /usr/local/bin/steamcmd-base.sh

COPY --chmod=0755 . /

EXPOSE 7777/udp 27015/udp
VOLUME /config

USER apps
