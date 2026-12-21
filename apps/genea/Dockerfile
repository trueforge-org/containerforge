FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS builder

ARG VERSION
WORKDIR /tmp
ENV HOME=/tmp
USER root

# The project has no tags or releases, so VERSION is a commit SHA of main (see docker-bake.hcl)
ADD https://github.com/genea-app/genea-app.git#${VERSION} /tmp/src

# Publish only what index.html references: no tests, package files or sample trees
RUN mkdir -p /tmp/dist \
    && cd /tmp/src \
    && cp -a index.html js css components resources modals img favicon.ico /tmp/dist/

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root
COPY --from=builder --chown=568:568 /tmp/dist/ /usr/share/nginx/html
COPY --from=builder /tmp/src/LICENSE /usr/share/licenses/genea/LICENSE

# Copy configuration files into container
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config

USER apps
COPY --chmod=0755 . /
WORKDIR /usr/share/nginx/html
