# The universal image replaces the end-of-support pwpush-ephemeral image. Ephemeral behaviour is SQLite
# with /config not persisted, selected by settings.yaml defaults.
ARG VERSION=2.17.4

FROM docker.io/library/ruby:4.0.10-slim-trixie@sha256:a8dbaa17068941812c9eeee3cfccf8ee4e46ca862eb70edf12659bc261b49f57 AS ruby

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION

USER root

COPY --from=ruby /usr/local /usr/local

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential pkg-config git curl ca-certificates \
        libpq-dev libmariadb-dev libsqlite3-dev libyaml-dev libffi-dev libssl-dev \
        nodejs npm && \
    rm -rf /var/lib/apt/lists/*

RUN rm -f /usr/local/bin/yarn /usr/local/bin/yarnpkg && \
    npm install -g yarn@1.22.22 && \
    yarn --version && \
    rm -rf /root/.npm

RUN mkdir -p /app/passwordpusher && \
    curl -fsSL "https://github.com/pglombardo/PasswordPusher/archive/refs/tags/v${VERSION}.tar.gz" \
      | tar xz -C /app/passwordpusher --strip-components=1

WORKDIR /app/passwordpusher

ENV RAILS_ENV=production \
    BUNDLE_DEPLOYMENT=true \
    BUNDLE_WITHOUT=development:test \
    BUNDLE_PATH=vendor/bundle \
    HOME=/tmp \
    TMPDIR=/tmp

RUN bundle install && \
    yarn install --frozen-lockfile && \
    SECRET_KEY_BASE_DUMMY=1 bundle exec rails assets:precompile && \
    rm -rf tmp/cache tmp/pids tmp/sockets log/* node_modules .github test containers && \
    rm -rf vendor/bundle/ruby/*/cache && \
    rm -rf storage tmp log && \
    ln -s /config/storage storage && \
    ln -s /tmp/pwpush/tmp tmp && \
    ln -s /tmp/pwpush/log log

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION

USER root

COPY --from=ruby /usr/local /usr/local

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libpq5 libmariadb3 libsqlite3-0 libyaml-0-2 libffi8 libssl3t64 libgdbm6t64 libgmp10 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /app/passwordpusher /app/passwordpusher

RUN mkdir -p /usr/share/licenses/passwordpusher && \
    cp /app/passwordpusher/LICENSE /usr/share/licenses/passwordpusher/LICENSE

ENV RAILS_ENV=production \
    RACK_ENV=production \
    RAILS_LOG_TO_STDOUT=true \
    HTTP_PORT=8080 \
    TARGET_PORT=5100 \
    SOLID_QUEUE_SUPERVISOR_MODE=async \
    HOME=/tmp \
    TMPDIR=/tmp \
    BUNDLE_APP_CONFIG=/tmp/bundle \
    BUNDLE_DEPLOYMENT=true \
    BUNDLE_WITHOUT=development:test \
    BUNDLE_PATH=vendor/bundle

WORKDIR /app/passwordpusher

USER apps
COPY --chmod=0755 . /

EXPOSE 8080 5100

VOLUME /config

CMD ["/start.sh"]
