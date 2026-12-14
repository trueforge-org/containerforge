FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root
RUN if [ "${TARGETARCH}" != "amd64" ]; then \
      echo "fivem: unsupported architecture ${TARGETARCH}, amd64 only" >&2; \
      exit 1; \
    fi

# Official FiveM Linux server build (fx.tar.xz) from the Cfx artifacts CDN, as linked on
# https://docs.fivem.net/docs/server-download/?platform=legacy&os=linux (build 38781).
ARG FIVEM_URL=https://cfx-downloads.akamaized.net/prod/01a23106-6b53-78ac-9777-6af1653c9844/fx.tar.xz

RUN set -eux; \
    mkdir -p /opt/fivem-runtime; \
    curl -fsSL "${FIVEM_URL}" -o /tmp/fx.tar.xz; \
    tar -xJf /tmp/fx.tar.xz -C /opt/fivem-runtime --no-same-owner \
      --exclude='alpine/root' --exclude='alpine/etc/shadow*' --exclude='alpine/etc/crontabs' \
      --exclude='alpine/var/cache/ldconfig' --exclude='alpine/lib/apk/db/lock'; \
    rm -f /tmp/fx.tar.xz; \
    test -x /opt/fivem-runtime/run.sh

ENV \
  DATA_DIR=/config \
  SERVER_DIR=/config/server \
  TMPDIR=/tmp \
  HOME=/tmp \
  UMASK=002

USER apps
COPY --chmod=0755 . /

EXPOSE 30120/tcp 30120/udp

VOLUME /config

WORKDIR /config
