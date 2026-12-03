
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:f01a4295f711d7b14378bedf91fc81b83835ba063493140e22fd08b030ce634a AS build

ARG VERSION
USER root

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    YARN_CACHE_FOLDER=/tmp/yarn

RUN \
  echo "**** download source ****" && \
  mkdir -p /tmp/src && \
  curl -fL -o /tmp/wifi-card.tar.gz \
    "https://github.com/bndw/wifi-card/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/wifi-card.tar.gz -C /tmp/src --strip-components=1 && \
  echo "**** build frontend ****" && \
  cd /tmp/src && \
  npm install -g --force corepack@0.36.0 && \
  corepack enable && \
  yarn install --immutable && \
  yarn prettier --check ./src && \
  yarn build && \
  echo "**** cleanup ****" && \
  (yarn cache clean || true) && \
  rm -rf \
    /tmp/wifi-card.tar.gz

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:3a862278083a33d9ff969e987ee3a6ab24d2b928c35df07b2e69fa6f5d4e6cc1

# set version label
ARG VERSION
USER root

# static build output, read-only for apps
COPY --from=build /tmp/src/dist/ /usr/share/nginx/html/

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
WORKDIR /usr/share/nginx/html
EXPOSE 8080
VOLUME /config
