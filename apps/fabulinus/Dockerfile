# Upstream (TitanML Takeoff community server, closed distribution) is only published as a
# Docker Hub image (amd64, python 3.8 + pip packages), so the runtime is copied out of it.
FROM tytn/fabulinus:latest-cpu@sha256:f8b30eaa5b61d6085fc715f40619733846927c2266a3e20523e93fb58afeef38 AS upstream

FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION

USER root

# Runtime libraries needed by the python 3.8 build copied from the upstream image
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        libssl3t64 \
        libffi8 \
        libsqlite3-0 \
        libbz2-1.0 \
        liblzma5 \
        libreadline8t64 \
        libexpat1 \
        zlib1g \
        libgomp1; \
    rm -rf /var/lib/apt/lists/*

# python 3.8 interpreter and all installed pip packages
COPY --from=upstream /usr/local /usr/local
# the Takeoff server application
COPY --from=upstream /code/app /app/app

# The server hardcodes /code/app and /code/models: keep /app read-only and point models at /config
RUN set -eux; \
    ldconfig; \
    ln -s /app /code; \
    ln -s /config/models /app/models; \
    chown -R root:root /app; \
    chmod -R a+rX /app

ENV HOME=/config \
    HF_HOME=/tmp/huggingface \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH=/usr/local/bin:$PATH

WORKDIR /app

USER apps
COPY --chmod=0755 . /

VOLUME /config

EXPOSE 8080
