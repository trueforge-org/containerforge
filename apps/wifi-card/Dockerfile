
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
USER root

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    YARN_CACHE_FOLDER=/tmp/yarn

RUN \
  echo "**** download source ****" && \
  mkdir -p /tmp/src && \
  curl -fL -o /tmp/wifi-card.tar.gz \
    "https://github.com/bndw/wifi-card/archive/v${VERSION}.tar.gz" && \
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

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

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
