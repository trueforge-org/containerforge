FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

ARG VERSION

USER root

# Static dist from the release zip. curl and unzip come from the ubuntu base.
RUN set -eux; \
    curl -fsSL -o /tmp/fluidd.zip "https://github.com/fluidd-core/fluidd/releases/download/v${VERSION}/fluidd.zip"; \
    mkdir -p /tmp/fluidd-src /usr/share/nginx/html /usr/share/licenses/fluidd; \
    unzip -q /tmp/fluidd.zip -d /tmp/fluidd-src; \
    src=/tmp/fluidd-src; \
    if [ -d /tmp/fluidd-src/dist ]; then src=/tmp/fluidd-src/dist; fi; \
    cp -a "${src}/." /usr/share/nginx/html/; \
    curl -fsSL -o /usr/share/licenses/fluidd/LICENSE "https://raw.githubusercontent.com/fluidd-core/fluidd/v${VERSION}/LICENSE"; \
    rm -rf /tmp/fluidd-src /tmp/fluidd.zip

EXPOSE 8080

USER apps
COPY --chmod=0755 . /
