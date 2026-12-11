FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

# set version label
ARG VERSION
USER root

# build stage only: npm and Angular build tooling stay out of the final image
ENV HOME=/tmp \
  NPM_CONFIG_CACHE=/tmp/.npm

# flyway 4.2 loads driver jars through a URLClassLoader cast that fails on Java 9+, so the jars go on the classpath
# from drivers-cp and the directory flyway scans itself stays empty
# node-sass 4.x (pulled in by the Angular 5 CLI tree) cannot compile against the Node in the base image, and the
# app only uses plain CSS, so install scripts are skipped to avoid building node-sass
RUN set -eux; \
  mkdir -p /app/clarkson; \
  curl -fL "https://github.com/linuxserver/Clarkson/archive/refs/tags/v${VERSION}.tar.gz" | \
    tar xz -C /app/clarkson --strip-components=1; \
  cd /app/clarkson; \
  chmod +x ./flyway/flyway; \
  mv ./flyway/drivers ./flyway/drivers-cp; \
  mkdir ./flyway/drivers; \
  sed -i 's#drivers/\*#drivers-cp/*#' ./flyway/flyway; \
  npm install --ignore-scripts; \
  NODE_OPTIONS=--openssl-legacy-provider ./node_modules/@angular/cli/bin/ng build --prod; \
  npm run prune-angular2; \
  npm prune --omit=dev; \
  rm -rf /tmp/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

# flyway needs a Java runtime
RUN apt-get update && \
  apt-get install -y --no-install-recommends openjdk-21-jre-headless && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY --from=build /app/clarkson /app/clarkson
RUN chown -R apps:apps /app/clarkson && \
  chmod -R 755 /app/clarkson

ENV NODE_ENV=production \
  HOME=/tmp \
  NPM_CONFIG_CACHE=/tmp/.npm

USER apps
COPY --chmod=0755 . /

EXPOSE 3000
WORKDIR /app/clarkson
