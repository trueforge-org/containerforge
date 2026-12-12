# UNVERIFIED: base and digest taken from plan.md section 3 (python 3.15.2).
# Confirm the image provides Node and npm at the expected major version before the first build.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config
ENV NODE_OPTIONS=--dns-result-order=ipv4first

# Install the pinned server package into /app/server at build time (/app is read-only at runtime).
# @scrypted/node-pty builds from source on Node 26 (no prebuild), and its binding.gyp requires node-addon-api,
# which is only a devDependency there, so it is installed explicitly at top level for node-gyp to resolve it.
# UNVERIFIED: ffmpeg or other apt packages are not installed here; add them only if the server needs them.
# UNVERIFIED: the volume symlink target; the upstream server writes ./volume relative to its install dir.
RUN \
  mkdir -p /app/server && \
  npm install --prefix /app/server --cache /tmp/npm-cache --no-audit --no-fund "@scrypted/server@${VERSION}" "node-addon-api@8.3.1" && \
  INSTALLED="$(node -p "require('/app/server/node_modules/@scrypted/server/package.json').version")" && \
  if [ "${INSTALLED}" != "${VERSION}" ]; then echo "version mismatch: ${INSTALLED} != ${VERSION}" >&2; exit 1; fi && \
  ln -s /config/volume /app/server/volume && \
  rm -rf /tmp/npm-cache /tmp/*

COPY --chmod=0755 . /

USER apps

VOLUME /config
