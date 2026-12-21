# Base per plan.md (python kept for the Node runtime). UNVERIFIED: the repo base table lists ubuntu for Node-only apps.
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  NODE_ENV=production

# The release zips contain no LICENSE file (checked for v11.27.0), so no legal file is copied into the image. unzip is installed only if the base lacks it.
RUN set -eu; \
  case "$TARGETARCH" in \
    amd64) zip_name="zwave-js-ui-v${VERSION}-linux.zip"; bin_src="zwave-js-ui-linux" ;; \
    arm64) zip_name="zwave-js-ui-v${VERSION}-linux-arm64.zip"; bin_src="zwave-js-ui" ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac; \
  if ! command -v unzip >/dev/null 2>&1; then \
    apt-get update && \
    apt-get install -y --no-install-recommends unzip && \
    rm -rf /var/lib/apt/lists/*; \
  fi; \
  echo "*** Installing zwave-js-ui ${VERSION} ***"; \
  curl -fL -o /tmp/zwave-js-ui.zip \
    "https://github.com/zwave-js/zwave-js-ui/releases/download/v${VERSION}/${zip_name}"; \
  mkdir -p /app/zwave-js-ui; \
  unzip -q /tmp/zwave-js-ui.zip -d /app/zwave-js-ui; \
  if [ "${bin_src}" != "zwave-js-ui" ]; then \
    mv "/app/zwave-js-ui/${bin_src}" /app/zwave-js-ui/zwave-js-ui; \
  fi; \
  rm -f /tmp/zwave-js-ui.zip

USER apps
COPY --chmod=0755 . /

# 3000 (websocket, chart targetPort) is not added: it is unverified upstream.
EXPOSE 8091

VOLUME /config
