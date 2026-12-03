# build stage: Vue CLI build of the wallet
# node-sass 4 cannot compile here (node-gyp needs python2, and the base only has python3), so it is swapped for dart-sass,
# which sass-loader 8 picks up automatically. webpack 4 needs the legacy OpenSSL provider on Node 17+.
FROM ghcr.io/trueforge-org/python:3.15.2 AS build

ARG VERSION

ENV HOME=/tmp \
    NPM_CONFIG_CACHE=/tmp/npm-cache \
    NPM_CONFIG_UPDATE_NOTIFIER=false

RUN curl -fsSL -o /tmp/nano-wallet.tar.gz \
      "https://github.com/linuxserver/nano-wallet/archive/refs/tags/${VERSION}.tar.gz" \
 && mkdir -p /tmp/src \
 && tar xzf /tmp/nano-wallet.tar.gz -C /tmp/src --strip-components=1 \
 && rm -f /tmp/nano-wallet.tar.gz

WORKDIR /tmp/src
RUN npm pkg delete devDependencies.node-sass \
 && npm pkg set devDependencies.sass=1.32.13 \
 && npm install --no-audit --no-fund \
 && NODE_OPTIONS=--openssl-legacy-provider npm run build

# runtime stage: static files served by nginx
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:3a862278083a33d9ff969e987ee3a6ab24d2b928c35df07b2e69fa6f5d4e6cc1

USER root

RUN mkdir -p /app/nano-wallet /usr/share/licenses/nano-wallet

COPY --from=build /tmp/src/dist/ /app/nano-wallet/
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/nano-wallet/LICENSE

RUN chown -R root:root /app/nano-wallet /usr/share/licenses/nano-wallet \
 && chmod -R 755 /app/nano-wallet /usr/share/licenses/nano-wallet

# run as 568
USER apps
COPY --chmod=0755 . /

ENV HOME=/tmp
EXPOSE 8080
STOPSIGNAL SIGQUIT

CMD ["/start.sh"]
