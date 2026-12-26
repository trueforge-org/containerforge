ARG VERSION=20180105-5build1
# steamcmd tag 20180105-5build1 is not published in GHCR; use the published 20180105 tag (same digest as 20180105.0.0)
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/scripts/survivethenights-start.sh"]
