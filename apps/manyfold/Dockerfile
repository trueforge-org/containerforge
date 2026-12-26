FROM ghcr.io/trueforge-org/ubuntu:26.04

ARG VERSION
USER root

ENV RAILS_ENV="production" \
    NODE_ENV="production" \
    RACK_ENV="production" \
    PORT=3214 \
    RAILS_SERVE_STATIC_FILES=true \
    APP_VERSION=v${VERSION} \
    HOME=/config \
    PIDFILE=/tmp/manyfold/pids/server.pid

RUN \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        file \
        imagemagick \
        jq \
        libassimp-dev \
        libheif-dev \
        libjpeg-dev \
        libwebp-dev \
        libjemalloc-dev \
        libarchive-dev \
        libmariadb3 \
        pciutils \
        postgresql-client \
        ruby \
        ruby-dev \
        bundler \
        nodejs \
        npm && \
    apt-get install -y --no-install-recommends --no-install-suggests \
        build-essential \
        libffi-dev \
        libmariadb-dev \
        libpq-dev \
        libyaml-dev && \
    echo "**** install manyfold ****" && \
    mkdir -p /app/www && \
    (curl -fsSL "https://api.github.com/repos/manyfold3d/manyfold/git/matching-refs/tags/v${VERSION}" | jq -r '.[0].object.sha' > /app/www/GIT_SHA || echo "unknown" > /app/www/GIT_SHA) && \
    curl -s -o \
        /tmp/manyfold.tar.gz -L \
        "https://github.com/manyfold3d/manyfold/archive/v${VERSION}.tar.gz" && \
    tar xf \
        /tmp/manyfold.tar.gz -C \
        /app/www/ --strip-components=1 && \
    cd /app/www && \
    apt-get remove -y --auto-remove yarn >/dev/null 2>&1 || true && \
    rm -f /usr/local/bin/yarn /usr/local/bin/yarnpkg && \
    corepack enable && \
    sed -i 's#"packageManager": "yarn@3[^"]*"#"packageManager": "yarn@4.5.3"#' package.json && \
    corepack prepare yarn@4.5.3 --activate && \
    export HOME=/tmp && \
    git config --global --add safe.directory /app/www && \
    yarn install && \
    gem install foreman && \
    RUBY=$(ruby -e 'print RUBY_VERSION') && \
    sed -i "s/[0-9]\+\.[0-9]\+\.[0-9]\+/${RUBY}/" .ruby-version && \
    bundle config set --local deployment 'true' && \
    bundle config set --local without 'development test' && \
    bundle config force_ruby_platform true && \
    bundle install && \
    touch db/schema.rb && \
    DATABASE_URL="nulldb://user:pass@localhost/db" \
    SECRET_KEY_BASE="placeholder" \
    APP_VERSION=v${VERSION} \
    bundle exec rake assets:precompile && \
    rm db/schema.rb && \
    echo "**** cleanup ****" && \
    yarn cache clean && \
    apt-get purge -y --auto-remove \
        build-essential \
        libffi-dev \
        libmariadb-dev \
        libpq-dev \
        ruby-dev \
        libyaml-dev && \
    apt-get clean && \
    rm -rf \
        /var/lib/apt/lists/* \
        $HOME/.bundle/cache \
        $HOME/.cache \
        $HOME/.npm \
        $HOME/.yarn \
        /app/www/node_modules/ \
        /app/www/tmp/cache/ \
        /app/www/vendor/bundle/ruby/3.3.0/cache/* \
        /tmp/* && \
    # /app is read-only at runtime: writable runtime dirs live under /tmp.
    rm -rf /app/www/log /app/www/tmp && \
    ln -s /tmp/manyfold/log /app/www/log && \
    ln -s /tmp/manyfold/tmp /app/www/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 3214

WORKDIR /config
VOLUME /config

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --start-interval=5s --retries=3 \
    CMD ["/healthcheck.sh"]
