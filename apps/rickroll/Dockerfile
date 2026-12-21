# Stage 1: fetch the video from the upstream release
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS video

ARG VIDEO_NAME=video.mp4

USER root
RUN set -eux; \
    curl -fsSLo /video.mp4 "https://github.com/modem7/docker-rickroll/releases/download/video-assets-v1/${VIDEO_NAME}";

# Stage 2: static page on the ContainerForge nginx base
FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

# Pinned commit of modem7/docker-rickroll (no product version exists)
ARG VERSION

USER root

COPY --from=video --chown=568:568 /video.mp4 /usr/share/nginx/html/video.mp4

RUN set -eux; \
    mkdir -p /usr/share/licenses/rickroll; \
    curl -fsSLo /usr/share/licenses/rickroll/LICENSE "https://raw.githubusercontent.com/modem7/docker-rickroll/${VERSION}/LICENCE.txt"; \
    chown -R 568:568 /usr/share/nginx/html

USER apps
COPY --chmod=0755 . /

WORKDIR /usr/share/nginx/html
EXPOSE 8080
VOLUME /config
