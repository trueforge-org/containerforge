
# java21 matches upstream JRE 21 (ARG JAVA_VERSION=21 in upstream deployment/Dockerfile)
FROM ghcr.io/trueforge-org/java21:21.0.8@sha256:74ff0a341a39f9d6bb3addb3da3612850bc0771a5cb22ed52f415b87765d43d5

ARG VERSION

ENV HOME=/config

USER root

# nginx serves the static client on 3000 and proxies /api to the backend on 8080
RUN echo "*** Installing nginx ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends nginx && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing plant-it ${VERSION} ***" && \
  mkdir -p /app/plant-it/backend /app/plant-it/frontend/build/web && \
  curl -fsSL -o /app/plant-it/backend/app.jar \
    "https://github.com/MDeLuise/plant-it/releases/download/${VERSION}/server.jar" && \
  curl -fsSL -o /tmp/plant-it-client.tar.gz \
    "https://github.com/MDeLuise/plant-it/releases/download/${VERSION}/client.tar.gz" && \
  tar xzf /tmp/plant-it-client.tar.gz -C /app/plant-it/frontend/build/web && \
  rm -f /tmp/plant-it-client.tar.gz && \
  chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 8080

VOLUME /config
WORKDIR /config
