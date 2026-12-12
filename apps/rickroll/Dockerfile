# Stage 1: fetch the video from the upstream release and verify its sha256
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS video

# The sha256 below only matches video.mp4. Any other VIDEO_NAME needs its own VIDEO_SHA256.
ARG VIDEO_NAME=video.mp4
ARG VIDEO_SHA256=7fe57b3d2f695e13ff7431e094a74960ea4f6b847a0c4472ce5b414d7ca7937e

USER root
RUN set -eux; \
    curl -fsSLo /video.mp4 "https://github.com/modem7/docker-rickroll/releases/download/video-assets-v1/${VIDEO_NAME}"; \
    echo "${VIDEO_SHA256}  /video.mp4" | sha256sum -c -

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
