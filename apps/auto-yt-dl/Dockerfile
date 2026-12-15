# Source: the original xXGuhuXx/auto-yt-dl repo is gone (404). This builds the GPL-3.0 fork
# CDeLeon94/auto-yt-dl (branch "latest") pinned to one commit. See plan.md "Fix attempt".
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
ARG COMMIT
ARG FLASK_VERSION
ARG PYTUBE_VERSION

USER root
WORKDIR /app

# Upstream publishes no checksum, so the download is pinned to COMMIT only.
RUN set -eux; \
    curl -fsSL -o /tmp/src.tar.gz "https://github.com/CDeLeon94/auto-yt-dl/archive/${COMMIT}.tar.gz"; \
    mkdir /tmp/src; \
    tar -xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1; \
    cp -r /tmp/src/app.py /tmp/src/main.py /tmp/src/pytubDef /tmp/src/static /tmp/src/templates /app/; \
    mkdir -p /usr/share/licenses/auto-yt-dl; \
    cp /tmp/src/LICENSE /usr/share/licenses/auto-yt-dl/LICENSE; \
    pip install --no-cache-dir "Flask==${FLASK_VERSION}" "pytube==${PYTUBE_VERSION}"; \
    chown -R root:root /app; \
    chmod -R a+rX /app; \
    rm -rf /tmp/* /var/tmp/* /root/.cache

USER apps
COPY --chmod=0755 . /

# The app uses paths relative to its working directory (data/ and Downloads/), so it runs from /config.
WORKDIR /config
VOLUME ["/config"]

EXPOSE 5000

CMD ["/start.sh"]
