# Python 3.15 is not supported by the pinned archivebox dependencies (abxpkg, abx-plugins and abx-dl
# require <3.15), so use the 3.14 base that other apps in this repo already use.
FROM ghcr.io/trueforge-org/python:3.14.8@sha256:f099b700b824b7760cb846418f84a2c14c2f04992320506ab3ca5b79d3ac1232

# build variables
ARG VERSION
ARG VENDOR
# sha256 of archivebox-${VERSION}-py3-none-any.whl from the release SHA256SUMS (0.9.77)
ARG WHEEL_SHA256=239267554814b9a6c9c0ba9c3880988238c146b34da7805fcf6461e98de15449

ENV \
    DATA_DIR=/config/data \
    HOME=/tmp \
    XDG_CONFIG_HOME=/config/xdg/config \
    XDG_CACHE_HOME=/tmp/cache \
    TMP_DIR=/tmp/archivebox \
    CONFIG_DIR=/tmp/archivebox/lib \
    ABXPKG_LIB_DIR=/tmp/archivebox/lib \
    PIP_CACHE_DIR=/tmp/pip \
    UV_CACHE_DIR=/tmp/uv \
    PYTHONDONTWRITEBYTECODE=1 \
    TZ=UTC

USER root
WORKDIR /app

# Install the core ArchiveBox package from the release wheel.
# Browser and extractor binaries (Chromium, Node, sonic) are not included yet; see the PR notes.
RUN \
  echo "**** fetch and verify archivebox ${VERSION} ****" && \
  curl -fL -o /tmp/archivebox-${VERSION}-py3-none-any.whl \
    "https://github.com/ArchiveBox/ArchiveBox/releases/download/v${VERSION}/archivebox-${VERSION}-py3-none-any.whl" && \
  echo "${WHEEL_SHA256}  /tmp/archivebox-${VERSION}-py3-none-any.whl" | sha256sum -c - && \
  echo "**** install archivebox ${VERSION} ****" && \
  pip install --no-cache-dir /tmp/archivebox-${VERSION}-py3-none-any.whl && \
  rm -rf /tmp/* /root/.cache

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 5797
VOLUME /config
HEALTHCHECK --start-period=5m CMD ["/healthcheck.sh"]
