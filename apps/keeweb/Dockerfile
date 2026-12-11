FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

ARG VERSION

USER root
WORKDIR /tmp

# Fetch the prebuilt web release, verify it against the upstream checksum,
# and place it in the nginx web root. The architecture-independent zip serves amd64 and arm64.
RUN set -eux; \
    cd /tmp; \
    curl -fsSLO "https://github.com/keeweb/keeweb/releases/download/v${VERSION}/KeeWeb-${VERSION}.html.zip"; \
    curl -fsSLo Verify.sha256 "https://github.com/keeweb/keeweb/releases/download/v${VERSION}/Verify.sha256"; \
    grep " \*KeeWeb-${VERSION}.html.zip\$" Verify.sha256 | sha256sum -c -; \
    rm -rf /usr/share/nginx/html/*; \
    unzip -q "KeeWeb-${VERSION}.html.zip" -d /usr/share/nginx/html; \
    mkdir -p /usr/share/licenses/keeweb; \
    curl -fsSLo /usr/share/licenses/keeweb/LICENSE "https://raw.githubusercontent.com/keeweb/keeweb/v${VERSION}/LICENSE"; \
    chown -R 568:568 /usr/share/nginx/html; \
    find /usr/share/nginx/html -type d -exec chmod 755 {} +; \
    find /usr/share/nginx/html -type f -exec chmod 644 {} +; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /
EXPOSE 8080
VOLUME /config
WORKDIR /usr/share/nginx/html
