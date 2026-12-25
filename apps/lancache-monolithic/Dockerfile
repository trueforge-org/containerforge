# Upstream: https://github.com/lancachenet/monolithic
# The build takes upstream's nginx config at VERSION. start.sh does what upstream's entrypoint hooks do, without root.

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a AS source

ARG VERSION
ARG CACHE_DOMAINS_REF

USER root

RUN set -eux; \
    git clone -q https://github.com/lancachenet/monolithic.git /src/monolithic; \
    git -C /src/monolithic checkout -q "${VERSION}"; \
    git clone -q https://github.com/uklans/cache-domains.git /src/cachedomains; \
    git -C /src/cachedomains checkout -q "${CACHE_DOMAINS_REF}"; \
    rm -rf /src/cachedomains/.git; \
    mkdir -p /out; \
    mv /src/monolithic/overlay/etc/nginx /out/nginx; \
    mv /src/cachedomains /out/cachedomains

COPY --chmod=0755 scripts/generate-maps.sh /generate-maps.sh
RUN /generate-maps.sh /out/cachedomains > /out/nginx/conf.d/30_maps.conf

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

# set version label
ARG VERSION

USER root

# upstream uses nginx-full, which has these modules
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libnginx-mod-http-echo \
        libnginx-mod-stream; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p /data/cache /data/logs; \
    chown -R apps:apps /data

COPY --from=source --chmod=a+rX /out/ /app/lancache/

ENV GENERICCACHE_VERSION=2 \
    CACHE_MODE=monolithic \
    CACHE_INDEX_SIZE=500m \
    CACHE_DISK_SIZE=1000g \
    MIN_FREE_DISK=10g \
    CACHE_MAX_AGE=3560d \
    CACHE_SLICE_SIZE=1m \
    UPSTREAM_DNS="8.8.8.8 8.8.4.4" \
    NGINX_WORKER_PROCESSES=auto \
    NGINX_LOG_FORMAT=cachelog

EXPOSE 80 443 8080

STOPSIGNAL SIGQUIT

USER apps
COPY --chmod=0755 . /

VOLUME ["/data/cache", "/data/logs"]

CMD ["/start.sh"]
