FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

# start.sh replaces the base /start.sh. The base /usr/local/bin/steamcmd wrapper still execs /start.sh (see plan section 10).
# The root-owned /start.sh is overwritten by COPY . / below.
EXPOSE 7777/udp 7778/udp 27015/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
