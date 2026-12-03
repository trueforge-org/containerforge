ARG VERSION=20180105-5build1
# steamcmd tag 20180105-5build1 is not published in GHCR; use the published 20180105 tag (same digest as 20180105.0.0)
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:cc4726c133e71f2936e8d31000cb55d810e76d3c3ab47e0044e8ac12c1cbb1ff

ARG VERSION

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/scripts/survivethenights-start.sh"]
