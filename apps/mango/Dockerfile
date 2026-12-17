FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

# Mango publishes no arm64 binary (only an object file), so this image is amd64 only.
RUN echo "*** Installing Mango ***" && \
  { [ "${TARGETARCH}" = "amd64" ] || { echo "mango publishes no arm64 binary" >&2; exit 1; }; } && \
  curl -fsSL -o /app/mango \
    "https://github.com/getmango/Mango/releases/download/v${VERSION}/mango" && \
  chmod 0755 /app/mango && \
  chown apps:apps /app/mango && \
  mkdir -p /usr/share/licenses/mango && \
  curl -fsSL -o /usr/share/licenses/mango/LICENSE \
    "https://raw.githubusercontent.com/getmango/Mango/v${VERSION}/LICENSE"

USER apps
COPY --chmod=0755 . /

EXPOSE 9000

VOLUME /config
VOLUME /data
