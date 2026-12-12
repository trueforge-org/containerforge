# UNVERIFIED: base digest carried over from plan.md; re-pin before merge.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

# openttd links against libgomp (OpenMP runtime), which the base image does not ship.
RUN apt-get update && \
  apt-get install -y --no-install-recommends libgomp1 && \
  rm -rf /var/lib/apt/lists/*

ENV \
  HOME=/config \
  XDG_DATA_HOME=/config \
  XDG_CACHE_HOME=/tmp

# UNVERIFIED: no arm64 tarball on the release page; the apt openttd route (version must match VERSION) is not implemented, so arm64 fails on purpose.
# xz-utils and curl are expected in the base image (UNVERIFIED), so no apt-get install here.
RUN echo "*** Installing OpenTTD ${VERSION} ***" && \
  if [ "$TARGETARCH" = "amd64" ]; then \
    curl -fL -o /tmp/openttd.tar.xz \
      "https://cdn.openttd.org/openttd-releases/${VERSION}/openttd-${VERSION}-linux-generic-amd64.tar.xz" && \
    mkdir -p /app/openttd && \
    tar -xJf /tmp/openttd.tar.xz -C /app/openttd --strip-components=1 && \
    rm /tmp/openttd.tar.xz && \
    echo "*** Installing license ***" && \
    install -D -m0644 /app/openttd/COPYING.md /usr/share/licenses/openttd/COPYING ; \
  else \
    echo "arm64 build not implemented yet" && exit 1 ; \
  fi

# OpenTTD refuses to start without a base graphics set. Ship opengfx in the image so /app holds everything it needs.
ARG OPENGFX_VERSION="8.0"
RUN curl -fL -o /tmp/opengfx.zip \
      "https://cdn.openttd.org/opengfx-releases/${OPENGFX_VERSION}/opengfx-${OPENGFX_VERSION}-all.zip" && \
    mkdir -p /tmp/opengfx && \
  unzip -q /tmp/opengfx.zip -d /tmp/opengfx && \
  tar -xf /tmp/opengfx/opengfx-${OPENGFX_VERSION}.tar -C /tmp/opengfx && \
  cp /tmp/opengfx/opengfx-${OPENGFX_VERSION}/*.grf /tmp/opengfx/opengfx-${OPENGFX_VERSION}/*.obg /app/openttd/baseset/ && \
  rm -rf /tmp/opengfx /tmp/opengfx.zip

USER apps
COPY --chmod=0755 . /

EXPOSE 3979/tcp
EXPOSE 3979/udp

VOLUME /config
