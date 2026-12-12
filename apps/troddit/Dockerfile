FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573 AS build

ARG VERSION
ARG TARGETARCH
USER root

ENV NEXT_TELEMETRY_DISABLED=1 \
    NODE_ENV=production \
    YARN_CACHE_FOLDER=/tmp/yarn

# VERSION is a commit SHA: upstream has no tags or releases.
RUN \
  echo "**** download troddit ${VERSION} ****" && \
  mkdir -p /app/troddit && \
  curl -fsSL -o /tmp/troddit.tar.gz \
    "https://github.com/burhan-syed/troddit/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/troddit.tar.gz -C /app/troddit --strip-components=1 && \
  rm /tmp/troddit.tar.gz

# python:3.15.2 ships Node and Yarn 1.x (/usr/local/bin/yarn), so yarn is not installed again here.
# Upstream's alpine-only apk packages (libc6-compat, g++, make, py3-pip) are not needed on glibc.
# Dev dependencies are needed for `next build`, so install them first, then prune.
RUN \
  echo "**** build troddit ****" && \
  cd /app/troddit && \
  NODE_ENV=development yarn install --frozen-lockfile --network-timeout 600000 && \
  yarn build && \
  yarn install --production --ignore-scripts --prefer-offline && \
  rm -rf /tmp/yarn

FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG TARGETARCH
USER root

ENV NEXT_TELEMETRY_DISABLED=1 \
    NODE_ENV=production \
    PORT=3000

# Standalone server tree, static assets and public files. Root-owned, so /app stays read-only at runtime.
COPY --from=build /app/troddit/.next/standalone /app/troddit/
COPY --from=build /app/troddit/.next/static /app/troddit/.next/static
COPY --from=build /app/troddit/public /app/troddit/public
COPY --from=build /app/troddit/next.config.js /app/troddit/next.config.js
# UNVERIFIED: LICENSE file name at the pinned commit. AGPL-3.0 is from the GitHub API.
COPY --from=build /app/troddit/LICENSE /usr/share/licenses/troddit/LICENSE

# Next writes its image and ISR cache under .next/cache. Point it at /tmp so the rootfs can stay read-only.
RUN \
  ln -s /tmp/next-cache /app/troddit/.next/cache && \
  chown -R root:root /app/troddit && \
  chmod -R 755 /app/troddit

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

WORKDIR /app/troddit
