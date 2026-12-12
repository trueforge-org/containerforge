FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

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
