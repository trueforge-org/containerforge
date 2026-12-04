
# steamcmd is published under the normalized tag 20180105 (not 20180105-5build1).
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION
ENV HOME=/config

USER apps
COPY --chmod=0755 . /

VOLUME /config
