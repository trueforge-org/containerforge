FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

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
