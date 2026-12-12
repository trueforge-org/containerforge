# Build stage: the upstream UI is built with Node. The base's Node replaces upstream node:16 (end of life).
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION

USER root

# Source tarball of the pinned tag (no release assets; no checksum published, the tag is pinned)
RUN mkdir -p /tmp/src \
 && curl -fsSL "https://github.com/batnoter/batnoter/archive/refs/tags/v${VERSION}.tar.gz" \
      | tar xz -C /tmp/src --strip-components=1 \
 && cd /tmp/src \
 && npm ci \
 && npm run build

# Final stage
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

ARG VERSION

USER root

COPY --from=build /tmp/src/build /app/batnoter/html
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/batnoter/LICENSE

# run as 568
USER apps
COPY --chmod=0755 . /

ENV HOME=/config \
    XDG_CACHE_HOME=/tmp

EXPOSE 8080
VOLUME ["/config"]
WORKDIR /app/batnoter
CMD ["/start.sh"]
