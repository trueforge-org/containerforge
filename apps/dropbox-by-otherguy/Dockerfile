# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

USER root

# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libglib2.0-0 \
        libgl1 \
        libxcb1 \
        libxdamage1 \
        libxext6 \
        libxshmfence1 \
        libxxf86vm1 \
    && rm -rf /var/lib/apt/lists/* /tmp/*

# The Dropbox daemon is proprietary and is NOT part of the image. start.sh downloads it on first start.
RUN install -d /usr/share/licenses/dropbox-by-otherguy && \
    printf '%s\n' "This image does not contain the Dropbox daemon. start.sh downloads it at first start under Dropbox's terms." \
        > /usr/share/licenses/dropbox-by-otherguy/README

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 17500

VOLUME /config

HEALTHCHECK CMD ["/healthcheck.sh"]

CMD ["/start.sh"]
