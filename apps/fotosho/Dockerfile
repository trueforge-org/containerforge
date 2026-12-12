
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH

ENV NPM_CONFIG_CACHE=/tmp/npm-cache \
    NODE_ENV=production \
    LOG_LEVEL=INFO

USER root

# source build: client is built in place, server deps installed for production
RUN echo "**** install fotosho ****" && \
  mkdir -p /app/fotosho && \
  curl -fL -o /tmp/fotosho.tar.gz \
    "https://github.com/advplyr/fotosho/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/fotosho.tar.gz -C /app/fotosho --strip-components=1 && \
  cd /app/fotosho/client && \
  npm install --include=dev && \
  NODE_OPTIONS=--openssl-legacy-provider npm run generate && \
  cd /app/fotosho && \
  npm install --omit=dev && \
  chown -R root:root /app && \
  chmod -R 755 /app && \
  echo "**** cleanup ****" && \
  npm cache clean --force && \
  rm -rf /tmp/* $HOME/.cache /var/lib/apt/lists/*

# run as 568
USER apps
COPY --chmod=0755 . /

# UID 568 cannot bind port 80, so start.sh makes the server listen on 8080 (PORT)
EXPOSE 8080
VOLUME /config
