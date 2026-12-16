FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS builder

# set version label
ARG VERSION
ARG SIMPLE_MODE=true
USER root

# Node major in python is UNVERIFIED against upstream's node:26 build image.
ENV HUSKY=0 \
    NODE_OPTIONS=--max-old-space-size=3072 \
    SIMPLE_MODE=${SIMPLE_MODE} \
    SITE_URL=https://www.bentopdf.com \
    ALLOW_INDEXING=false \
    HOME=/tmp \
    npm_config_cache=/tmp/npm

RUN \
  echo "**** fetch source at tag ****" && \
  mkdir -p /src && \
  curl -fsSL -o /tmp/bentopdf-src.tar.gz \
    "https://github.com/alam00000/bentopdf/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/bentopdf-src.tar.gz -C /src --strip-components=1 && \
  cd /src && \
  echo "**** build static site (no checksum is published upstream) ****" && \
  npm ci && \
  npm run build:with-docs && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  rm -rf \
    /tmp/* \
    /src/node_modules

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

# set version label
ARG VERSION
USER root

COPY --from=builder --chown=568:568 /src/dist/ /usr/share/nginx/html
COPY --from=builder /src/LICENSE /usr/share/licenses/bentopdf/LICENSE

# Copy configuration files into container
COPY --chmod=755 ./ /

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
WORKDIR /usr/share/nginx/html
