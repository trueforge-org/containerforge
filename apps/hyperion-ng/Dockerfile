FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  XDG_CACHE_HOME=/tmp/.cache

# UNVERIFIED: runtime libraries (Qt, libusb, libssl, libcec, libv4l, libx11/xcb, libdrm, glib, pulse)
# must be mapped from the `Depends:` field of the .deb (`dpkg-deb -I`) and added with
# apt-get install --no-install-recommends. Not added yet; check with `ldd /app/hyperion/bin/hyperiond`.

RUN echo "*** Installing Hyperion ${VERSION} ***" && \
  curl -fsSL -o /tmp/hyperion.tar.gz \
    "https://github.com/hyperion-project/hyperion.ng/releases/download/${VERSION}/Hyperion-${VERSION}-Linux-${TARGETARCH}.tar.gz" && \
  mkdir -p /app/hyperion && \
  tar xzf /tmp/hyperion.tar.gz -C /app/hyperion && \
  ln -sf /app/hyperion/bin/hyperiond /usr/local/bin/hyperiond && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -f /tmp/hyperion.tar.gz

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 8090 19444 19400

VOLUME /config
