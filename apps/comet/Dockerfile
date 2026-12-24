FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG TARGETARCH
ARG UV_VERSION=0.11.32
USER root

# lxml (pulled in by mediaflow-proxy) has no prebuilt wheel for this build, so it compiles against libxml2/libxslt headers.
# The same goes for torrent-parse-rank, pydantic-core and orjson, which need Rust. Without cargo in PATH each of them
# installs its own toolchain into one shared folder at the same time, and the build fails at random.
# orjson needs Rust 1.95 or newer, which is newer than Ubuntu's default cargo package.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        cargo-1.97 \
        gcc \
        libc6-dev \
        libxml2-dev \
        libxslt1-dev \
        make \
        rustc-1.97 && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/lib/rust-1.97/bin:${PATH}"

RUN pip install --no-cache-dir "uv==${UV_VERSION}"

RUN curl -fsSL -o /tmp/comet.tar.gz "https://github.com/g0ldyy/comet/archive/refs/tags/v${VERSION}.tar.gz" && \
    mkdir -p /tmp/src && \
    tar xzf /tmp/comet.tar.gz -C /tmp/src --strip-components=1

RUN UV_CACHE_DIR=/tmp/uv-cache \
    UV_PYTHON_DOWNLOADS=never \
    UV_PYTHON="$(command -v python3)" \
    UV_PROJECT_ENVIRONMENT=/app/comet/.venv \
    uv sync --frozen --no-install-project --project /tmp/src && \
    mkdir -p /app/comet && \
    cp -r /tmp/src/comet /app/comet/comet && \
    rm -rf /tmp/* /root/.cache

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION
USER root

COPY --from=build /app/comet /app/comet

# Shared libraries the compiled lxml extension links against at runtime.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libxml2-16 \
        libxslt1.1 && \
    rm -rf /var/lib/apt/lists/*

# Data paths in comet are relative to the working directory (/app/comet), so data/ points at the persistent /config.
RUN chown -R root:root /app && \
    chmod -R 755 /app && \
    ln -s /config/data /app/comet/data

ENV \
  PYTHONDONTWRITEBYTECODE=1 \
  PYTHONUNBUFFERED=1 \
  PYTHONMALLOC=malloc \
  MALLOC_CONF=background_thread:true,dirty_decay_ms:5000,muzzy_decay_ms:0,narenas:2 \
  TZ=UTC \
  PATH=/app/comet/.venv/bin:$PATH \
  HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config

WORKDIR /app/comet
