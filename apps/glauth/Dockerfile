FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing GLAuth ***" && \
  case "${TARGETARCH}" in \
    amd64) ;; \
    arm64) ;; \
    *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  mkdir -p /usr/share/licenses/glauth && \
  curl -fsSL -o /app/glauth \
    "https://github.com/glauth/glauth/releases/download/GLAuth-v${VERSION}/glauth-linux-${TARGETARCH}" && \
  curl -fsSL -o /usr/share/licenses/glauth/LICENSE \
    "https://raw.githubusercontent.com/glauth/glauth/GLAuth-v${VERSION}/LICENSE" && \
  chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 3893 5555

VOLUME /config
