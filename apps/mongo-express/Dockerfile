
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# set version label
ARG VERSION
# The npm tarball has no webpack.config.mjs or yarn.lock, and the app needs the webpack build output
# (build-assets.json), so the build uses the upstream source at the v${VERSION} tag.
# SOURCE_COMMIT is the commit the tag points to; SOURCE_SHA256 is the sha256 of the GitHub archive of that commit.
ARG SOURCE_COMMIT="a674cf11f0f94f1806c250cd24be6dc74c5e533c"
ARG SOURCE_SHA256="d63356afac31001b5cadf996271e3ee6344f1983bfeae70712a3f0f8398953ce"
USER root

# yarn and build caches live in /tmp, never /config or /app
ENV YARN_CACHE_FOLDER=/tmp/yarn-cache \
    CYPRESS_INSTALL_BINARY=0 \
    MONGOMS_DISABLE_POSTINSTALL_DOWNLOAD=1

# UNVERIFIED: the Node version in the python base must be >= 18.18 (upstream engines).
RUN \
  echo "**** fetch mongo-express ${VERSION} source ****" && \
  mkdir -p /app/mongo-express && \
  curl -fL -o /tmp/mongo-express.tar.gz \
    "https://github.com/mongo-express/mongo-express/archive/${SOURCE_COMMIT}.tar.gz" && \
  echo "**** verify source archive ****" && \
  echo "${SOURCE_SHA256}  /tmp/mongo-express.tar.gz" | sha256sum -c - && \
  tar xzf /tmp/mongo-express.tar.gz -C /app/mongo-express --strip-components=1 && \
  cd /app/mongo-express && \
  echo "**** install dependencies and build (webpack writes build-assets.json) ****" && \
  node .yarn/releases/yarn-4.12.0.cjs install && \
  node .yarn/releases/yarn-4.12.0.cjs build && \
  echo "**** keep production dependencies only ****" && \
  node .yarn/releases/yarn-4.12.0.cjs workspaces focus --production && \
  rm -rf \
    /tmp/* \
    $HOME/.cache

# add local files
USER apps
COPY --chmod=0755 . /

# VCAP_APP_HOST matches upstream; the bind host is set in start.sh as well.
ENV PORT=8081 \
    VCAP_APP_HOST=0.0.0.0

EXPOSE 8081
VOLUME /config
WORKDIR /app/mongo-express
