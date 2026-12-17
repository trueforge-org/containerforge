
# Fetch the prebuilt release tarball for the target arch.
# The tarball has one top-level directory (Headlamp-<version>-linux-<arch>/), stripped on extract.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4 AS fetch
ARG VERSION
ARG TARGETARCH
USER root
RUN echo "*** Fetching Headlamp ${VERSION} (${TARGETARCH}) ***" && \
  case "${TARGETARCH}" in \
    amd64) ARCH=x64 ;; \
    arm64) ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fL -o /tmp/headlamp.tar.gz \
    "https://github.com/kubernetes-sigs/headlamp/releases/download/${VERSION}/Headlamp-${VERSION#v}-linux-${ARCH}.tar.gz" && \
  mkdir -p /tmp/hl && \
  tar xzf /tmp/headlamp.tar.gz -C /tmp/hl --strip-components=1 && \
  rm /tmp/headlamp.tar.gz && \
  mkdir -p /tmp/out && \
  cp -a /tmp/hl/resources/headlamp-server /tmp/out/ && \
  cp -a /tmp/hl/resources/frontend /tmp/out/ && \
  rm -rf /tmp/hl

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

USER root

COPY --from=fetch --chmod=0755 /tmp/out/headlamp-server /app/headlamp/headlamp-server
COPY --from=fetch /tmp/out/frontend /app/headlamp/frontend

RUN chown -R apps:apps /app && \
  chmod -R 755 /app

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 4466

VOLUME /config

WORKDIR /app/headlamp
