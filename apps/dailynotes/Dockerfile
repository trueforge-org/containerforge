
FROM ghcr.io/trueforge-org/python:3.15.2

ARG VERSION

ENV PYTHONUNBUFFERED=1 \
    HOME=/config

USER root

# Source tarball of the tag (no release asset). UNVERIFIED: tag 2026.10.29-00 maps to commit 9d1a3a7e.
RUN echo "*** Installing DailyNotes ${VERSION} ***" && \
  mkdir -p /app && \
  curl -fsSL -o /tmp/dailynotes.tar.gz \
    "https://github.com/djedi/DailyNotes/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/dailynotes.tar.gz -C /app --strip-components=1 && \
  rm -f /tmp/dailynotes.tar.gz

# Python dependencies go into the bundled venv (read-only at runtime).
# psycopg2-binary has no cp315 wheel yet, so pip builds it from source and needs pg_config from libpq-dev.
# Only libpq-dev is purged; libpq5 stays because the built module links against it.
# UNVERIFIED: run.sh needs flask and gunicorn, which are not in requirements.txt; pin them at the build round.
RUN apt-get update && \
  apt-get install -y --no-install-recommends libpq-dev && \
  /app/venv/bin/pip install -U --no-cache-dir -r /app/requirements.txt && \
  /app/venv/bin/pip install -U --no-cache-dir flask gunicorn && \
  apt-get purge -y libpq-dev && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/*

# Client build; npm cache goes to /tmp, never /config
RUN (cd /app/client && \
    npm_config_cache=/tmp/npm npm install --prefer-offline --no-audit --legacy-peer-deps && \
    npm run build) && \
  rm -rf /app/client/node_modules /tmp/npm

# Upstream keeps its database and .env under /app/config; map it to the /config volume
RUN ln -s /config /app/config && \
  mkdir -p /usr/share/licenses/dailynotes && \
  cp /app/LICENSE /usr/share/licenses/dailynotes/LICENSE && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

WORKDIR /app

EXPOSE 8000

VOLUME /config
