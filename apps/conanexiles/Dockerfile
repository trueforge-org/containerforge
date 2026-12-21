FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

ENV HOME=/config \
    XDG_DATA_HOME=/config

# start.sh replaces the base /start.sh. The base /usr/local/bin/steamcmd wrapper still execs /start.sh (see plan section 10).
# The root-owned /start.sh is overwritten by COPY . / below.
EXPOSE 7777/udp 7778/udp 27015/udp
VOLUME /config

USER apps
COPY --chmod=0755 . /
