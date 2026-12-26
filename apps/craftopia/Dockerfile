# UNVERIFIED: the steamcmd base digest is not in the plan. Pin the sha256 digest at build time.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:7e2426adb2b9f287be6d96ec32e218b6669f889214922c888b9028f6173908d8

ARG VERSION
ARG VENDOR

ENV TMPDIR=/tmp

# UNVERIFIED open question (plan section 10): this replaces the base /start.sh,
# which the base /usr/local/bin/steamcmd execs. Rename it if that matters.
COPY --chmod=0755 start.sh /start.sh

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/start.sh"]

VOLUME /config
