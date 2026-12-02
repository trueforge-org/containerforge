ARG VERSION=20180105-5build1
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/scripts/survivethenights-start.sh"]
