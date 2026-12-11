# UNVERIFIED: upstream build dependencies image (photoview/dependencies:trixie) is taken from the upstream
# Dockerfile. Confirm it is public and versioned for this tag, or replace it with package installs
# from the upstream scripts/ helpers.
FROM photoview/dependencies:trixie@sha256:8c3e34eaa10310d7f2026ecee8ad525626dd6d02de8a0bb793b91d54da49b1cf AS dependencies

# UNVERIFIED: the Node major is not pinned by the plan. Upstream uses node:18, which is EOL.
# The trueforge ubuntu base ships node, so node: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS ui
ARG VERSION
ENV UI_PUBLIC_URL=/ \
  npm_config_cache=/tmp/npm
# No checksum is published for the tag archive, so none is verified here.
USER root
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
ADD https://github.com/photoview/photoview/archive/refs/tags/v${VERSION}.tar.gz /tmp/photoview.tar.gz
RUN mkdir -p /src && \
  tar -xzf /tmp/photoview.tar.gz --strip-components=1 -C /src && \
  cd /src/ui && \
  npm ci && \
  npm run build && \
  rm -rf /tmp/photoview.tar.gz /tmp/npm

# Go binaries are built in this stage only. Bookworm matches the upstream v2.4.0 build stage: the
# libheif Go binding pinned by go.mod (v1.15.1) does not compile against trixie's libheif headers.
# The trueforge ubuntu base ships go and git, so golang: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS api
ARG VERSION
USER root
ENV \
  CGO_ENABLED=1 \
  GOCACHE=/tmp/gocache \
  GOMODCACHE=/tmp/gomodcache \
  GOPATH=/tmp/gopath
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    libdlib-dev \
    libblas-dev \
    libatlas-base-dev \
    liblapack-dev \
    libheif-dev \
    libjpeg-dev && \
  rm -rf /var/lib/apt/lists/*
ADD https://github.com/photoview/photoview/archive/refs/tags/v${VERSION}.tar.gz /tmp/photoview.tar.gz
RUN mkdir -p /src /out && \
  tar -xzf /tmp/photoview.tar.gz --strip-components=1 -C /src && \
  ldconfig && \
  cd /src/api && \
  go mod download && \
  # Patch go-face as the upstream Dockerfile does: drop -march=native so the binary runs on other CPUs.
  sed -i 's/-march=native//g' "$(go env GOMODCACHE)"/github.com/!kagami/go-face*/face.go && \
  go build -v -o /out/photoview . && \
  cp -r /src/api/data /out/data && \
  rm -rf /tmp/photoview.tar.gz /tmp/gocache /tmp/gomodcache

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

ENV \
  HOME=/config \
  PHOTOVIEW_LISTEN_IP=0.0.0.0 \
  PHOTOVIEW_LISTEN_PORT=8080 \
  PHOTOVIEW_SERVE_UI=1 \
  PHOTOVIEW_UI_PATH=/app/ui \
  PHOTOVIEW_API_ENDPOINT=/api \
  PHOTOVIEW_FACE_RECOGNITION_MODELS_PATH=/app/data/models \
  PHOTOVIEW_MEDIA_CACHE=/config/cache \
  PHOTOVIEW_SQLITE_PATH=/config/photoview.db

# UNVERIFIED: runtime libraries must match the libraries the api stage links against (see the
# upstream runtime_deps script). The list is not in the plan, so it is not guessed here.
# ffmpeg is the Ubuntu package; upstream ships jellyfin-ffmpeg, which may differ.
RUN echo "*** Installing Photoview runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ffmpeg \
    libblas3 \
    liblapack3 \
    libatlas3-base \
    libgfortran5 && \
  rm -rf /var/lib/apt/lists/*

COPY --from=dependencies /usr/local/lib/ /usr/local/lib/
# dlib and libjpeg are linked from the bookworm api stage at their Debian sonames, which Ubuntu does not ship.
COPY --from=api /usr/lib/*-linux-gnu/libdlib.so.19.24.0 /usr/local/lib/
COPY --from=api /usr/lib/*-linux-gnu/libjpeg.so.62.3.0 /usr/local/lib/
COPY --from=api /out/photoview /app/photoview
COPY --from=api /out/data /app/data
COPY --from=ui /src/ui/dist /app/ui
COPY --from=api /src/LICENSE.txt /usr/share/licenses/photoview/LICENSE.md

RUN echo "*** Finalising ***" && \
  ln -sf libdlib.so.19.24.0 /usr/local/lib/libdlib.so.19.1 && \
  ln -sf libjpeg.so.62.3.0 /usr/local/lib/libjpeg.so.62 && \
  ldconfig && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
