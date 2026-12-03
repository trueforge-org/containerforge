FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

ARG VERSION
USER root

# The original bierdok/pixapop repository is gone and targets PHP 7 / Symfony 4.2.
# Build the v1.2 sources of the live gladiopeace/pixapop copy and port the PHP side to
# Symfony 7.4 so it runs on the PHP 8.5 shipped by the base image (see build/).
COPY build/ /build/

RUN \
  echo "**** install build packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    composer \
    php8.5-cli \
    php8.5-imagick \
    php8.5-mbstring \
    php8.5-xml \
    php8.5-zip \
    unzip && \
  echo "**** install pixapop ****" && \
  mkdir -p /app/www && \
  curl -fL -o /tmp/pixapop.tar.gz \
    "https://github.com/gladiopeace/pixapop/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xf /tmp/pixapop.tar.gz -C /app/www --strip-components=1 && \
  cd /app/www && \
  echo "**** port to Symfony 7.4 / PHP 8.5 ****" && \
  rm -rf config src templates composer.json composer.lock symfony.lock .env public/index.php && \
  cp -a /build/. /app/www/ && \
  export COMPOSER_HOME=/tmp/composer COMPOSER_CACHE_DIR=/tmp/composer-cache COMPOSER_ALLOW_SUPERUSER=1 && \
  composer update --no-dev --optimize-autoloader --no-interaction --no-progress && \
  echo "**** build frontend ****" && \
  export YARN_CACHE_FOLDER=/tmp/yarn-cache NODE_OPTIONS=--openssl-legacy-provider NODE_ENV=production && \
  yarn install --frozen-lockfile --production=false --non-interactive && \
  yarn build && \
  rm -rf node_modules assets webpack.config.js package.json yarn.lock postcss.config.js \
    screenshots README.md LICENSE .gitignore && \
  ln -sfn /tmp/pixapop/media /app/www/public/media

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    php8.5-cli \
    php8.5-imagick \
    php8.5-mbstring \
    php8.5-xml && \
  mkdir -p /photos && \
  chown apps:apps /photos && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/* && \
  apt-get clean && rm -rf /var/lib/apt/lists/*

COPY --from=build /app/www /app/www

ENV APP_ENV=prod \
    APP_PHOTO_DIR=/photos \
    PHP_CLI_SERVER_WORKERS=4

# add local files
COPY --chmod=0755 . /
RUN rm -rf /build

USER apps

EXPOSE 80
VOLUME /config /photos

WORKDIR /config
