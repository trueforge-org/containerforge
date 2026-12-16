# Uses the published ghcr.io/trueforge-org/steamcmd tag (20180105-5build1 is not in the registry).
ARG VERSION=20180105.0.0@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27016/udp

ENTRYPOINT ["/start.sh"]
