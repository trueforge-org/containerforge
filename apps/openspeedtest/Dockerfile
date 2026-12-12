# Fetch the static Speed-Test files from the upstream commit.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS fetch

ARG VERSION
USER root
WORKDIR /tmp/src

# VERSION is an upstream commit SHA (no releases or tags exist). The tarball pins the content.
RUN set -eux; \
    curl -fsSL "https://github.com/openspeedtest/Speed-Test/archive/${VERSION}.tar.gz" \
        | tar xz --strip-components=1

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root

# Replace the base web root with the speed-test static files. Upstream's TLS key pair is not shipped.
RUN rm -rf /usr/share/nginx/html/*

COPY --from=fetch --chown=568:568 /tmp/src/index.html /tmp/src/hosted.html /tmp/src/downloading /tmp/src/upload /usr/share/nginx/html/
COPY --from=fetch --chown=568:568 /tmp/src/assets /usr/share/nginx/html/assets
COPY --from=fetch /tmp/src/License.md /usr/share/licenses/openspeedtest/LICENSE

USER apps
COPY --chmod=0755 . /
WORKDIR /usr/share/nginx/html

EXPOSE 8080
