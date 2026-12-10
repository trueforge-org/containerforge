# UNVERIFIED: base digest carried over from plan.md; re-pin before merge.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
# SHA256 of the amd64 tarball from the OpenTTD release page for VERSION.
ARG OPENTTD_SHA256_AMD64="f49eb25d61b00f8f4d332fee02b530ad75552d1efb8f2bb01e7ca5e6540fe059"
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
    echo "${OPENTTD_SHA256_AMD64}  /tmp/openttd.tar.xz" | sha256sum -c - && \
    mkdir -p /app/openttd && \
    tar -xJf /tmp/openttd.tar.xz -C /app/openttd --strip-components=1 && \
    rm /tmp/openttd.tar.xz && \
    echo "*** Installing license ***" && \
    install -D -m0644 /app/openttd/COPYING.md /usr/share/licenses/openttd/COPYING ; \
  else \
    echo "arm64 build not implemented yet" && exit 1 ; \
  fi

# OpenTTD refuses to start without a base graphics set. Ship opengfx in the image
# (verified against the sha256 published on openttd.org) so /app holds everything it needs.
ARG OPENGFX_VERSION="8.0"
ARG OPENGFX_SHA256="43a0c1dabf39cb865394f3a6cc36d4da5c10ecfaaf55652043104806810903be"
RUN curl -fL -o /tmp/opengfx.zip \
      "https://cdn.openttd.org/opengfx-releases/${OPENGFX_VERSION}/opengfx-${OPENGFX_VERSION}-all.zip" && \
  echo "${OPENGFX_SHA256}  /tmp/opengfx.zip" | sha256sum -c - && \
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
