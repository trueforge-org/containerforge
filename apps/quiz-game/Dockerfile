# Build stage: compile the static site with node from the python base
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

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
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root
WORKDIR /app

COPY --from=build /app/dist /app/www
RUN chmod -R go=rX /app/www

# Replaces the base default site. The base entrypoint copies it to /config/sites/default.conf with cp -n.
COPY --chmod=0755 . /

USER apps

EXPOSE 8080
VOLUME /config
