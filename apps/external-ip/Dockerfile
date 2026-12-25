FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
# renovate: datasource=pypi depName=apprise
ARG APPRISE_VERSION=2.4.0

ENV PATH=/app/venv/bin:$PATH

USER root

# dig (bind9-dnsutils) for the cloudflare, google and opendns providers. bash and curl come from the base.
RUN apt-get update && \
    apt-get install -y --no-install-recommends bind9-dnsutils && \
    rm -rf /var/lib/apt/lists/*

# apprise CLI into the base venv at build time only (/app/venv is read-only at runtime).
RUN /app/venv/bin/pip install --no-cache-dir "apprise==${APPRISE_VERSION}"

# Upstream shell libraries at the pinned commit. Our own start.sh replaces upstream scripts/start.sh.
# Upstream publishes no checksum, so the full commit SHA in the URL is the integrity anchor.
RUN mkdir -p /app/scripts && \
    curl -fsSL -o /tmp/external-ip.tar.gz "https://github.com/xavier-hernandez/docker-external-ip/archive/${VERSION}.tar.gz" && \
    tar xzf /tmp/external-ip.tar.gz -C /tmp && \
    cp -r /tmp/docker-external-ip-*/scripts/lib /app/scripts/lib && \
    sed -i 's/curl -s -k /curl -s /' /app/scripts/lib/ipv4.sh && \
    chown -R apps:apps /app/scripts && chmod -R 755 /app/scripts && \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

VOLUME /config
