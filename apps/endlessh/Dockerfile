FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION

# Upstream tag 1.1 (skeeto/endlessh). The apt package below is the matching Ubuntu build.
# Bump the package pin by hand together with the VERSION in docker-bake.hcl.
USER root

RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends endlessh=1.1-5.1build1; \
    test "$(dpkg-query -W -f='${Version}' endlessh)" = "1.1-5.1build1"; \
    rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    mkdir -p /usr/share/licenses/endlessh; \
    cp /usr/share/doc/endlessh/copyright /usr/share/licenses/endlessh/

USER apps
COPY --chmod=0755 . /

EXPOSE 2222

CMD [""]
