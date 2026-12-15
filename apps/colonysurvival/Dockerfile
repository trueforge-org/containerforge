# Uses the published ghcr.io/trueforge-org/steamcmd tag (20180105-5build1 is not in the registry).
ARG VERSION=20180105.0.0
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27016/udp

ENTRYPOINT ["/start.sh"]
