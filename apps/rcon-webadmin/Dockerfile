FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

# set version label
ARG VERSION
USER root

# environment settings
# UNVERIFIED: Node.js version provided by this base image (plan section 3)
ENV \
  NODE_ENV=production \
  HOME=/tmp \
  npm_config_cache=/tmp/.npm

# Pure JavaScript app, so one source tarball serves both architectures.
RUN echo "*** Downloading rcon-web-admin ***" && \
  mkdir -p /app/rcon-web-admin && \
  curl -fsSL -o /tmp/rwa.tar.gz \
    "https://github.com/rcon-web-admin/rcon-web-admin/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/rwa.tar.gz -C /app/rcon-web-admin --strip-components=1 && \
  cd /app/rcon-web-admin && \
  echo "*** Installing npm dependencies (uses package-lock.json) ***" && \
  npm ci --omit=dev && \
  echo "*** Installing core widgets (fetched from GitHub master at build time) ***" && \
  node src/main.js install-core-widgets && \
  echo "*** Moving db to seed location and linking it to /config ***" && \
  mkdir -p db && \
  mv db /app/db-seed && \
  ln -s /config/db db && \
  echo "*** Adding license ***" && \
  mkdir -p /usr/share/licenses/rcon-web-admin && \
  cp LICENSE /usr/share/licenses/rcon-web-admin/ && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -rf \
    /tmp/* \
    /root/.npm

# copy local files
USER apps
COPY --chmod=0755 . /

WORKDIR /app/rcon-web-admin

# ports and volumes
EXPOSE 4326 4327
VOLUME /config
