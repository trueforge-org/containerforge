FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7 AS build

ARG VERSION
ARG TARGETARCH
USER root

RUN echo "*** Downloading Grafana OSS ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64|arm64) ;; \
    *) echo "unsupported arch: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  GRAFANA_URL="https://dl.grafana.com/oss/release/grafana_${VERSION}_${TARGETARCH}.deb" && \
  curl -fL -o /tmp/grafana.deb "${GRAFANA_URL}" && \
  echo "$(curl -fsSL "${GRAFANA_URL}.sha256")  /tmp/grafana.deb" | sha256sum -c - && \
  dpkg-deb -x /tmp/grafana.deb /tmp/grafana-root && \
  rm /tmp/grafana.deb

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
USER root

COPY --from=build /tmp/grafana-root/usr/share/grafana /app/grafana
COPY --from=build /tmp/grafana-root/etc/grafana /etc/grafana
COPY --from=build /tmp/grafana-root/usr/share/grafana/conf/sample.ini /etc/grafana/grafana.ini

ENV \
  GF_PATHS_CONFIG=/etc/grafana/grafana.ini \
  GF_PATHS_HOME=/app/grafana \
  GF_PATHS_DATA=/config/data \
  GF_PATHS_LOGS=/config/log \
  GF_PATHS_PLUGINS=/config/plugins \
  GF_PATHS_PROVISIONING=/etc/grafana/provisioning \
  PATH=/app/grafana/bin:$PATH

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config

WORKDIR /config
