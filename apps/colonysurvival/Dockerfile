# steamcmd publishes its image under the normalized tag (the build label is VERSION).
ARG VERSION=20180105-5build1
ARG BASE_VERSION=20180105.0.0
FROM ghcr.io/trueforge-org/steamcmd:${BASE_VERSION}@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27016/udp

ENTRYPOINT ["/start.sh"]
