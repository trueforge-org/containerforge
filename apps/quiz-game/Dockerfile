# Build stage: compile the static site with node from the python base
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION

USER root
WORKDIR /app

ENV HOME=/tmp \
    NPM_CONFIG_CACHE=/tmp/npm

# VERSION is a commit SHA of ASKJR/quiz-game (the repo has no releases or tags)
RUN set -eux; \
    curl -fsSL "https://github.com/ASKJR/quiz-game/archive/${VERSION}.tar.gz" | tar -xz -C /app --strip-components=1; \
    npm ci --no-audit --no-fund; \
    npm run build

# Final stage: static files served by the ContainerForge nginx base
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:224cc29e7c011a49522ae753b8b30206277a6059dcccc6a9fa3aa30a5bea9062

USER root
WORKDIR /app

COPY --from=build /app/dist /app/www
RUN chmod -R go=rX /app/www

# Replaces the base default site. The base entrypoint copies it to /config/sites/default.conf with cp -n.
COPY --chmod=0755 . /

USER apps

EXPOSE 8080
VOLUME /config
