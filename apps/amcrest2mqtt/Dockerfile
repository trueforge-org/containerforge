FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION

USER root
WORKDIR /app

# Pure-Python dependencies only, so no apt packages are needed.
RUN set -eux; \
    mkdir -p /app/amcrest2mqtt /usr/share/licenses/amcrest2mqtt; \
    curl -fsSL -o /tmp/app.tar.gz "https://github.com/dchesterton/amcrest2mqtt/archive/refs/tags/${VERSION}.tar.gz"; \
    /app/venv/bin/python -c 'import tarfile; t = tarfile.open("/tmp/app.tar.gz"); ms = t.getmembers(); [setattr(m, "name", m.name.split("/", 1)[1] if "/" in m.name else "") for m in ms]; t.extractall("/app/amcrest2mqtt", members=[m for m in ms if m.name], filter="data")'; \
    /app/venv/bin/pip install --no-cache-dir -r /app/amcrest2mqtt/requirements.txt; \
    cp /app/amcrest2mqtt/LICENSE /usr/share/licenses/amcrest2mqtt/LICENSE; \
    chown -R root:root /app/amcrest2mqtt; chmod -R a+rX /app/amcrest2mqtt; \
    rm -rf /tmp/* /root/.cache

USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME /config
