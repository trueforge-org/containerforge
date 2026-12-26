# Uses the published ghcr.io/trueforge-org/steamcmd tag (20180105-5build1 is not in the registry).
ARG VERSION=20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27016/udp

ENTRYPOINT ["/start.sh"]
