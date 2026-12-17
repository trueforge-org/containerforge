

FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7
ARG TARGETARCH
ARG VENDOR
ARG VERSION

USER root
WORKDIR /app

# Install dig
RUN apt-get update \
    && apt-get install -y --no-install-recommends dnsutils \
    && rm -rf /var/lib/apt/lists/*

USER apps
COPY --from=ghcr.io/hotio/cloudflareddns:latest@sha256:2d35fa7e24f89d959165b7e3a7ac02bad6d7f3db0cf1ac4b39fe46d61d80352c /app/cloudflare-ddns.sh /app/cloudflare-ddns.sh

# Fix shebang since container does not use s6-overlay
RUN sed -i 's|#!/command/with-contenv bash|#!/usr/bin/env bash|g' /app/cloudflare-ddns.sh

COPY --chmod=0755 . /

WORKDIR /config
