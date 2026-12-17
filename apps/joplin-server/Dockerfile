FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
USER root

# Node for yarn/build, python3 for native modules (node-canvas).
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates curl gnupg \
      python3 python3-venv python3-pip \
      libcairo2-dev libpango1.0-dev libjpeg-dev libgif-dev librsvg2-dev && \
    rm -rf /var/lib/apt/lists/* && \
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y --no-install-recommends nodejs && \
    rm -rf /var/lib/apt/lists/*

RUN echo "*** Fetching Joplin Server ${VERSION} source ***" && \
  mkdir -p /tmp/joplin && \
  curl -fsSL "https://github.com/laurent22/joplin/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar xz -C /tmp/joplin --strip-components=1 && \
  sed -i '/onenote-converter/d' /tmp/joplin/packages/lib/package.json && \
  sed -i 's/"postinstall": ".*"/"postinstall": ""/' /tmp/joplin/package.json /tmp/joplin/packages/*/package.json

RUN echo "*** Installing dependencies ***" && \
  cd /tmp/joplin && \
  corepack enable && \
  yarn config set cacheFolder /tmp/yarn-cache && \
  yarn install --inline-builds && \
  # Compile the workspace packages the server imports at runtime, in dependency order
  # (@joplin/utils → @joplin/renderer → @joplin/lib → @joplin/server), since the release
  # tarball ships TypeScript sources only and no prebuilt dist.
  cd /tmp/joplin/packages/utils && yarn tsc && \
  cd /tmp/joplin/packages/renderer && yarn tsc && \
  cd /tmp/joplin/packages/lib && yarn tsc && \
  cd /tmp/joplin/packages/server && yarn tsc && \
  cd /tmp/joplin && \
  yarn workspaces focus --production --all

RUN echo "*** Staging runtime tree ***" && \
  mkdir -p /app/joplin && \
  cp -a /tmp/joplin/. /app/joplin/ && \
  rm -rf /tmp/joplin /tmp/yarn-cache

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

# Node for running the compiled server; runtime libraries for node-canvas.
RUN echo "*** Installing runtime libraries and Node.js ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates curl gnupg \
    libcairo2 libpango-1.0-0 libjpeg-turbo8 libgif7 librsvg2-2 && \
  rm -rf /var/lib/apt/lists/* && \
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
  apt-get install -y --no-install-recommends nodejs && \
  rm -rf /var/lib/apt/lists/*

COPY --from=build --chown=apps:apps /app/joplin /app/joplin

ENV NODE_ENV=production \
    SQLITE_DATABASE=/config/db.sqlite

USER apps
COPY --chmod=0755 . /

CMD ["/start.sh"]

EXPOSE 22300

VOLUME /config

WORKDIR /app/joplin/packages/server
