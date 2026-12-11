# build stage: UI (Node 22). The trueforge ubuntu base ships node, so node: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS frontend

ARG VERSION
WORKDIR /frontend-build

USER root
RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends curl && \
  curl -fL -o \
    /tmp/slash.tar.gz \
    "https://github.com/yourselfhosted/slash/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xf \
    /tmp/slash.tar.gz -C \
    /frontend-build --strip-components=1 && \
  rm -f /tmp/slash.tar.gz && \
  rm -rf /var/lib/apt/lists/*

WORKDIR /frontend-build/frontend/web
RUN npm install -g --force corepack@latest && \
  corepack enable && \
  corepack prepare pnpm --activate && \
  pnpm i --frozen-lockfile && \
  pnpm build
# build stage: backend (Go). The trueforge ubuntu base ships go and git, so golang: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS backend

ARG VERSION
ARG TARGETARCH
USER root
WORKDIR /backend-build

RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends curl && \
  curl -fL -o \
    /tmp/slash.tar.gz \
    "https://github.com/yourselfhosted/slash/archive/refs/tags/v${VERSION}.tar.gz" && \
  tar xf \
    /tmp/slash.tar.gz -C \
    /backend-build --strip-components=1 && \
  rm -f /tmp/slash.tar.gz && \
  rm -rf /var/lib/apt/lists/*

COPY --from=frontend /frontend-build/frontend/web/dist /backend-build/server/route/frontend/dist

ENV GOCACHE=/tmp/go-cache

RUN \
  mkdir -p /out && \
  CGO_ENABLED=0 GOOS=linux GOARCH="${TARGETARCH}" \
    go build -trimpath -ldflags="-s -w" -o /out/slash ./bin/slash/main.go

# runtime stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
USER root

COPY --from=backend /out/slash /app/slash/slash
COPY --from=backend /backend-build/LICENSE /usr/share/licenses/slash/LICENSE

RUN \
  echo "**** prepare paths ****" && \
  chmod 0755 /app/slash/slash && \
  mkdir -p /var/opt && \
  ln -s /config/slash /var/opt/slash

# copy local files
USER apps
COPY --chmod=0755 . /

ENV TZ=UTC \
    SLASH_MODE=prod \
    SLASH_PORT=5231

# ports and volumes
EXPOSE 5231
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
