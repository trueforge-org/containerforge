FROM docker.io/ixsystems/truecommand:3.3.0@sha256:35a6bb629397c70b4fa79426df5bdd548d5bc0c283bbf592e4394ba3b54c8761 AS vendor

# Closed-source vendor payload: TrueCommand Middleware (Go binary, amd64 only).
# The vendor image ships /usr/bin/truecommand-mw and its default config in /etc/middleware.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH

USER root

RUN test "${TARGETARCH}" = "amd64" || { echo "TrueCommand Middleware is amd64 only" >&2; exit 1; }

# TrueCommand Middleware writes its state to /data (persisted via /config) and logs to /data/log.
# Keep /app empty for downstream consumers; everything lives in /config or /tmp.
COPY --from=vendor /usr/bin/truecommand-mw /usr/bin/truecommand-mw
COPY --from=vendor /etc/middleware /etc/middleware

ENV \
  HOME=/config \
  TC_CONFIG_FILE_PATH=/etc/middleware/config.yaml

# /data is the vendor's data dir (declared VOLUME /data in the upstream image, empty).
# Replace it with a symlink to /config so middleware state and logs persist across restarts.
# Done at build time (root, writable rootfs); at runtime /config is a writable volume.
RUN rm -rf /data && \
    ln -s /config /data && \
    mkdir -p /tmp/truecommand

USER apps
COPY --chmod=0755 . /

EXPOSE 80 50135

VOLUME /config

CMD ["/start.sh"]
