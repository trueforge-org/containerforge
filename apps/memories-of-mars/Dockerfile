
# steamcmd is published under the normalized tag 20180105 (not 20180105-5build1).
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION
ENV HOME=/config

USER apps
COPY --chmod=0755 . /

VOLUME /config
