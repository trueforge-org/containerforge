FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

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
