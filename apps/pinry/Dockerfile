# Initial draft from plan.md. UNVERIFIED items are marked inline.

# Frontend build (pinry-spa) needs node. The python base has no node or corepack, so this stage uses the ubuntu base.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS frontend
ARG VERSION
USER root
ENV PNPM_HOME=/tmp/pnpm \
    PATH=/tmp/pnpm:$PATH

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    nodejs \
    npm \
 && rm -rf /var/lib/apt/lists/*

# The tag archive is the pin. No release assets or published checksum exist (UNVERIFIED: record the sha256 at first build).
RUN mkdir -p /tmp/src \
 && curl -fsSL -o /tmp/pinry.tar.gz "https://github.com/pinry/pinry/archive/refs/tags/v${VERSION}.tar.gz" \
 && tar xzf /tmp/pinry.tar.gz -C /tmp/src --strip-components=1 \
 && rm -f /tmp/pinry.tar.gz

# pinry-spa/package.json has no packageManager field. pinry-spa/pnpm-lock.yaml is lockfileVersion 9.0, which pnpm 9 writes.
# vue.config.js sets no outputDir, so the build output is the vue-cli default dist/.
RUN npm install -g pnpm@9 \
 && cd /tmp/src/pinry-spa \
 && pnpm install --frozen-lockfile \
 && pnpm build

# Final stage: Python runtime from the ContainerForge python base (venv at /app/venv).
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6
ARG VERSION
USER root
WORKDIR /app

COPY --from=frontend /tmp/src /app/pinry

# nginx serves the website, the static files and the uploads, and proxies the API and the admin to gunicorn.
RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx \
 && rm -rf /var/lib/apt/lists/*

# pillow 11.3.0 and rpds-py 0.30.0 have no cp315 wheels and fail to build on this base. Move only these exact pins to the
# first releases with cp315 wheels, so a newer upstream pin is used as is.
RUN sed -i \
    -e 's/^pillow==11\.3\.0/pillow==12.3.0/' \
    -e 's/^rpds-py==0\.30\.0/rpds-py==2026.5.1/' \
    /app/pinry/requirements.txt \
 && PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir -r /app/pinry/requirements.txt \
 && chown -R root:root /app && chmod -R 755 /app \
 && rm -rf /tmp/*

# Without DJANGO_SETTINGS_MODULE, manage.py falls back to pinry.settings.development, which needs the dev-only
# django_extensions package and DEBUG=True. Use the upstream docker settings module instead (as Dockerfile.autobuild does).
# pinry.settings.docker imports pinry/settings/local_settings.py, which is written here: sqlite and media under /config,
# matching the paths start.sh creates. The SECRET_KEY placeholder is read from the environment by pinry.settings.docker.
RUN printf '%s\n' \
    "import os" \
    "DEBUG = False" \
    "MEDIA_ROOT = '/config/media'" \
    "DATABASES = {'default': {'ENGINE': 'django.db.backends.sqlite3', 'NAME': '/config/db/pinry.sqlite3'}}" \
    > /app/pinry/pinry/settings/local_settings.py \
 && grep -q "/config/db/pinry.sqlite3" /app/pinry/pinry/settings/local_settings.py

# Collect the admin and API static files into STATIC_ROOT (/app/pinry/static), which nginx serves as /static/.
RUN SECRET_KEY=build-only DJANGO_SETTINGS_MODULE=pinry.settings.docker \
    /app/venv/bin/python /app/pinry/manage.py collectstatic --noinput

ENV DJANGO_SETTINGS_MODULE=pinry.settings.docker \
    PYTHONPATH=/app/pinry \
    PATH=/app/venv/bin:$PATH

USER apps
COPY --chmod=0755 . /

WORKDIR /app/pinry
EXPOSE 8000
VOLUME /config
