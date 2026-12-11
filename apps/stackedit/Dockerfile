# Build stage: the v5 editor is built from the tagged source with the base's Node and npm.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS builder

ARG VERSION

USER root
ENV HOME=/tmp
WORKDIR /tmp/src

# Upstream pins two dependencies that cannot be installed on the base's Node:
# - "midi" is a git dependency (github.com/paulrosen/MIDI.js) whose repository no longer exists. It is only used by
#   the abcjs MIDI player, which StackEdit does not import (it imports abcjs/src/api/abc_tunebook_svg only).
#   It is replaced by an empty local package through an npm override.
# - node-sass 4.9.3 has no support for current Node. It is replaced by dart-sass under the same name, which
#   sass-loader accepts through the node-sass API.
# Webpack 2 hashes with md4, which current Node only provides through the legacy OpenSSL provider.
RUN curl -fsSL "https://github.com/benweet/stackedit/archive/refs/tags/v${VERSION}.tar.gz" | tar xz -C /tmp/src --strip-components=1 && \
    mkdir -p /tmp/midi-stub && \
    printf '{"name":"midi","version":"0.0.0"}\n' > /tmp/midi-stub/package.json && \
    npm pkg set overrides.midi=file:/tmp/midi-stub devDependencies.node-sass=npm:sass@1.32.13 && \
    npm install --unsafe-perm && \
    NODE_OPTIONS=--openssl-legacy-provider NODE_ENV=production npm run build

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:3a862278083a33d9ff969e987ee3a6ab24d2b928c35df07b2e69fa6f5d4e6cc1

USER root
# dist/ is assetsRoot in config/index.js.
COPY --from=builder --chown=568:568 /tmp/src/dist/ /usr/share/nginx/html

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
WORKDIR /usr/share/nginx/html
CMD ["/start.sh"]
