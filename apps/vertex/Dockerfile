FROM ghcr.io/trueforge-org/python:3.15.2

# set version label (commit SHA of vertex-app/vertex)
ARG VERSION
USER root

# environment settings
ENV HOME="/config" \
  TZ="Etc/UTC"

# UNVERIFIED: redis-server and build-essential package names and versions on this base; pin after checking the archive.
# UNVERIFIED: build-essential is needed only if npm ci compiles native modules; purged again in this RUN.
RUN \
  echo "**** install packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    redis-server && \
  echo "**** install vertex ${VERSION} ****" && \
  mkdir -p /app/vertex && \
  curl -fL -o /tmp/vertex.tar.gz \
    "https://github.com/vertex-app/vertex/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/vertex.tar.gz -C /app/vertex --strip-components=1 && \
  cd /app/vertex && \
  echo "**** better-sqlite3 7.5.3 does not build on the base's Node, use 13.2.0 (same API) ****" && \
  npm pkg set dependencies.better-sqlite3=13.2.0 && \
  PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true npm_config_cache=/tmp/npm-cache \
    npm install --omit=dev --no-audit --no-fund && \
  echo "**** point upstream data paths at /config ****" && \
  mv app/config app/config_backup && \
  ln -s /config/data app/data && \
  ln -s /config/db app/db && \
  ln -s /config/config app/config && \
  ln -s /config/logs logs && \
  ln -s /config/torrents torrents && \
  echo "**** cleanup ****" && \
  apt-get purge -y build-essential && \
  apt-get autoremove -y && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/* && \
  chown -R apps:apps /app/vertex && \
  chmod -R 755 /app/vertex

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config
WORKDIR /config
