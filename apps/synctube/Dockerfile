FROM haxe:4.3-alpine3.22@sha256:98ef841bd72a58302092845a99f6f09b7b671ce5d669fd5cbf1483bf758d2a19 AS build

ARG VERSION

# build stage: upstream toolchain (musl alpine); output is arch-neutral JavaScript
RUN apk add --no-cache nodejs npm git ca-certificates wget tar

WORKDIR /src
RUN wget -qO- "https://github.com/RblSb/SyncTube/archive/${VERSION}.tar.gz" | tar -xz --strip-components=1 -C /src
RUN npm ci
RUN haxelib setup /src/haxelib && haxelib install all --always && haxe build-all.hxml
RUN rm -rf /src/.git

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

RUN mkdir -p /app /config && \
  chown -R apps:apps /app /config && \
  chmod -R 755 /app && \
  ln -s /config/user /app/user

# The plan lists public/; confirm against the source tree after the first download.
COPY --from=build --chown=apps:apps /src/build /app/build
COPY --from=build --chown=apps:apps /src/node_modules /app/node_modules
COPY --from=build --chown=apps:apps /src/package.json /app/package.json
COPY --from=build --chown=apps:apps /src/res /app/res
COPY --from=build --chown=apps:apps /src/default-config.json /app/default-config.json

USER apps
COPY --chmod=0755 . /

EXPOSE 4200/tcp

VOLUME /config
