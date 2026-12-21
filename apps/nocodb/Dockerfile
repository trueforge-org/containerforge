ARG VERSION

# Since 2026.06.1 NocoDB publishes no Noco-linux-* binaries, only its docker image.
# The image is Alpine (musl), so only the built app (bundle, GUI, package.json and lockfile)
# is taken from it, and the production dependencies are installed again for glibc below.
FROM nocodb/nocodb:${VERSION} AS upstream

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
ARG TARGETARCH
USER root

ENV npm_config_cache=/tmp/npm-cache \
    PNPM_HOME=/tmp/pnpm \
    PATH=/tmp/pnpm:$PATH

COPY --from=upstream /usr/src/app/package.json /usr/src/app/pnpm-lock.yaml /usr/src/app/pnpm-workspace.yaml /usr/src/app/.npmrc /app/
COPY --from=upstream /usr/src/app/.patches /app/.patches

WORKDIR /app
RUN echo "*** Installing NocoDB ${VERSION} production dependencies for glibc ***" && \
  case "${TARGETARCH}" in \
    amd64) NODE_CPU=x64 ;; \
    arm64) NODE_CPU=arm64 ;; \
    *) echo "unsupported arch ${TARGETARCH}" && exit 1 ;; \
  esac && \
  grep -q "\"version\": \"${VERSION}\"" package.json && \
  node -e 'const fs=require("fs");const p=JSON.parse(fs.readFileSync("package.json"));p.pnpm.supportedArchitectures={os:["linux"],cpu:[process.argv[1]],libc:["glibc"]};fs.writeFileSync("package.json",JSON.stringify(p,null,2)+"\n")' "${NODE_CPU}" && \
  npm install -g --prefix /tmp/pnpm-cli pnpm@10 && \
  /tmp/pnpm-cli/bin/pnpm install --prod --frozen-lockfile --store-dir /tmp/pnpm-store && \
  rm -rf /tmp/pnpm-cli /tmp/pnpm-store /tmp/npm-cache

COPY --from=upstream /usr/src/app/docker /app/docker

RUN echo "*** Fetching license ***" && \
  mkdir -p /usr/share/licenses/nocodb && \
  curl -fsSL -o \
    /usr/share/licenses/nocodb/LICENSE.md \
    "https://raw.githubusercontent.com/nocodb/nocodb/${VERSION}/LICENSE.md"

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

USER root

ENV \
  HOME=/config \
  NODE_ENV=production \
  PORT=8080 \
  NC_APP_DATA_DIR=/config \
  NC_TOOL_DIR=/config/tool

COPY --from=build /app /app
COPY --from=build /usr/share/licenses/nocodb /usr/share/licenses/nocodb

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
