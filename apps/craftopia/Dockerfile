# UNVERIFIED: the steamcmd base digest is not in the plan. Pin the sha256 digest at build time.
FROM ghcr.io/trueforge-org/steamcmd:20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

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
