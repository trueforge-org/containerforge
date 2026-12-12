# Initial draft from plan.md. UNVERIFIED items are marked inline.

# Frontend build (pinry-spa) needs node. The python base has no node or corepack, so this stage uses the ubuntu base.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS frontend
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
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d
ARG VERSION
USER root
WORKDIR /app

COPY --from=frontend /tmp/src /app/pinry
COPY --from=frontend /tmp/src/pinry-spa/dist /app/pinry/static

# Upstream also installs nginx and pwgen; not carried over unless the runtime needs them (UNVERIFIED).
# requirements.txt is at the repo root (v2.1.15).
# pillow 9.1.1 is an sdist that fails to build on the Python 3.15 base; 13.0.0 is the first release checked with cp315 wheels.
# psycopg2-binary 2.8.6 has no cp315 wheel and needs pg_config to build; 2.9.13 ships cp315 wheels.
# Replace only the pillow and psycopg2-binary entries, including its hashes, with the 13.0.0 hashes from PyPI. All other hashes stay verified.
RUN awk 'BEGIN { skip = 0 } \
      skip && /\\$/ { next } \
      skip { skip = 0; next } \
      /^psycopg2-binary==2\.8\.6/ { \
        print "psycopg2-binary==2.9.13 ; python_version >= \"3.7\" \\"; \
        print "    --hash=sha256:541a487a9ccd72b5e38f37f27b0ce78cb7eb3e336e7b5277d45463010c03a7a8 \\"; \
        print "    --hash=sha256:562fe2a43b30e781848dce63d9080c15414c777c96df348c4342558338cc7bf3 \\"; \
        print "    --hash=sha256:e324ecf60f952d21dd11413b8bbed0951bbd99579a06fd06f28bfc37737cd373"; \
        skip = 1; next } \
      /^pillow==9\.1\.1/ { \
        print "pillow==13.0.0 ; python_version >= \"3.7\" \\"; \
        print "    --hash=sha256:4f8db54177035a2b5f717f94475b74907e12a96dc74f6d487f3966b0a4694071 \\"; \
        print "    --hash=sha256:8f36aa77f74b14a2103622b196402c71330e4e7cf4122ee45c854e9a01e0eecf \\"; \
        print "    --hash=sha256:cdcd1ba258178f7356d74170c9a81ba4eab6a5d55748bc402a5a2a6fe6be3510"; \
        skip = 1; next } \
      { print }' /app/pinry/requirements.txt > /tmp/requirements.txt \
 && mv /tmp/requirements.txt /app/pinry/requirements.txt \
 && grep -q '^pillow==13\.0\.0' /app/pinry/requirements.txt \
 && grep -q '^psycopg2-binary==2\.9\.13' /app/pinry/requirements.txt \
 && ! grep -q '088df396b047477dd1bbc7de6e22f58400dae2f21310d9e2ec2933b2ef7dfa4f' /app/pinry/requirements.txt \
 && PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir -r /app/pinry/requirements.txt \
 && printf '%s\n' 'legacy-cgi==2.6.4 --hash=sha256:7e235ce58bf1e25d1fc9b2d299015e4e2cd37305eccafec1e6bac3fc04b878cd' > /tmp/legacy-cgi.txt \
 && PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir --require-hashes -r /tmp/legacy-cgi.txt \
 && chown -R root:root /app && chmod -R 755 /app \
 && rm -rf /tmp/*

# django-filter 2.4.0 calls pkgutil.find_loader, which was removed in Python 3.14 (this base is 3.15).
# Swap in importlib.util.find_spec for the same rest_framework check, and fail the build if the swap did not apply.
RUN f=/app/venv/lib/python3.15/site-packages/django_filters/__init__.py \
 && sed -i -e 's/^import pkgutil$/import pkgutil, importlib.util/' \
    -e "s/pkgutil\.find_loader('rest_framework')/importlib.util.find_spec('rest_framework')/" "$f" \
 && grep -q "importlib.util.find_spec('rest_framework')" "$f" \
 && ! grep -q 'find_loader' "$f"

# urllib3 1.22 ships a vendored six that fails on Python 3.15 (urllib3.packages.six.moves). markdown 3.1.1 imports
# xml.etree.cElementTree, which Python 3.9 removed. Pin urllib3 1.26.20 (requests 2.27.1 accepts it) and markdown 3.3.7
# with hashes from PyPI, the same way the legacy-cgi pin is installed.
RUN printf '%s\n' 'urllib3==1.26.20 --hash=sha256:0ed14ccfbf1c30a9072c7ca157e4319b70d65f623e91e7b32fadb2853431016e --hash=sha256:40c2dc0c681e47eb8f90e7e27bf6ff7df2e677421fd46756da1161c39ca70d32' 'markdown==3.3.7 --hash=sha256:f5da449a6e1c989a4cea2631aa8ee67caa5a2ef855d551c88f9e309f4634c621 --hash=sha256:cbb516f16218e643d8e0a95b309f77eb118cb138d39a4f27851e6a63581db874' > /tmp/urllib3.txt \
 && PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install --no-cache-dir --require-hashes -r /tmp/urllib3.txt \
 && rm -f /tmp/urllib3.txt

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

ENV DJANGO_SETTINGS_MODULE=pinry.settings.docker \
    PYTHONPATH=/app/pinry \
    PATH=/app/venv/bin:$PATH

USER apps
COPY --chmod=0755 . /

WORKDIR /app/pinry
EXPOSE 8000
VOLUME /config
