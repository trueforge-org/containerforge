# Initial draft from drafts/Docker Hub/medium/photo-stream/plan.md. Not built yet.
# Build-once static site: Jekyll runs in the build stage and nginx serves the output.

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build
ARG VERSION
USER root
ENV GEM_HOME=/tmp/gems \
    GEM_PATH=/tmp/gems \
    BUNDLE_PATH=/tmp/bundle \
    BUNDLE_APP_CONFIG=/tmp/bundle-config

RUN echo "**** install ruby and build tools ****" && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        bundler \
        git \
        libvips-dev \
        ruby-full && \
    rm -rf /var/lib/apt/lists/*

RUN echo "**** download photo-stream ****" && \
    mkdir -p /tmp/src && \
    curl -fL "https://github.com/waschinski/photo-stream/archive/refs/tags/${VERSION}.tar.gz" \
        | tar xz -C /tmp/src --strip-components=1
# UNVERIFIED: the tag archive is not checksum-pinned (no release assets). Record a sha256 after the first build.

RUN echo "**** build site ****" && \
    cd /tmp/src && \
    sed -i '/^ruby /d' Gemfile && \
    bundle update --conservative jekyll && \
    bundle exec jekyll build --destination /tmp/site && \
    rm -rf /tmp/gems /tmp/bundle /tmp/bundle-config

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a
ARG VERSION
USER root

COPY --from=build /tmp/site/ /app/site/
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/photo-stream/LICENSE
RUN chown -R apps:apps /app && \
    chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
CMD ["/start.sh"]
