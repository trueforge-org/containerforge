FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:224cc29e7c011a49522ae753b8b30206277a6059dcccc6a9fa3aa30a5bea9062

ARG VERSION

ENV HOME=/config

USER root

# apt-mirror comes from the distro archive, and the package is architecture-independent.
# The Apache2 and cron packages of the upstream image are not installed: nginx (from the base) serves the mirror,
# and start.sh runs the sync loop.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends apt-mirror; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /usr/share/licenses/debian-apt-mirror; \
    cp /usr/share/doc/apt-mirror/copyright /usr/share/licenses/debian-apt-mirror/LICENSE

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config

ENTRYPOINT ["/start.sh"]
