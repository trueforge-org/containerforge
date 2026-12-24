FROM docker.io/sourcegraph/server:6.12.5040@sha256:57a5802dfb3fbe368a4bf720ef3dc854286344267ce6e2bac80072e51810fee7

ARG VERSION

# Upstream image is root-oriented (uid 100/sourcegraph) and amd64 only. It starts
# its own internal services (postgres, redis, frontend, nginx) via /sbin/tini and
# binds port 7080. Nothing is compiled; the upstream binary is used as-is.
# Override the upstream ENTRYPOINT so start.sh (seeds /config into the upstream
# data dirs) runs under tini before handing off to /server.

ENTRYPOINT ["/sbin/tini", "--"]

# /config is empty at start; start.sh seeds the upstream data dirs from /config
# so state persists across restarts and survives an empty-/config first start.
COPY --chmod=0755 . /

# The upstream server writes config to /etc/sourcegraph and data to
# /var/opt/sourcegraph. /var/run holds ephemeral runtime sockets (postgres);
# symlink it to /config/var/run (writable volume) since --read-only makes
# /var/run unwritable at runtime. /var/lib/nginx/tmp holds nginx temp dirs.
# /root/site-config.json is written by frontend at runtime.
# /var/lib/prometheus holds prometheus TSDB data.
# /var/log holds service logs (prometheus, nginx, etc.).
# /alertmanager is alertmanager's data dir, which it creates at startup.
# Symlink all writable dirs/files into /config so the image works with a
# read-only rootfs and an empty /config at first start. Symlinks are created at
# build time (targets may not exist yet - that's fine). start.sh creates the
# /config subdirs before /server starts, so the symlink targets exist at runtime.
RUN mkdir -p /var/opt /var/lib/nginx /root /var/lib/prometheus /var/log /var/cache && \
    rm -rf /var/lib/nginx/tmp /var/run /var/lib/prometheus /var/log /var/cache /alertmanager && \
    ln -s /config/var/run /var/run && \
    ln -s /config/etc/sourcegraph /etc/sourcegraph && \
    ln -s /config/var/opt/sourcegraph /var/opt/sourcegraph && \
    ln -s /config/var/lib/nginx/tmp /var/lib/nginx/tmp && \
    ln -s /config/site-config.json /root/site-config.json && \
    ln -s /config/var/lib/prometheus /var/lib/prometheus && \
    ln -s /config/var/log /var/log && \
    ln -s /config/var/cache /var/cache && \
    ln -s /config/alertmanager /alertmanager

VOLUME /config

EXPOSE 7080

HEALTHCHECK --start-period=60s CMD ["curl", "-fsS", "-o", "/dev/null", "http://127.0.0.1:7080/healthz"]

CMD ["/start.sh"]
