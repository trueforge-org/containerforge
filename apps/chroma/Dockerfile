FROM ghcr.io/trueforge-org/python:3.14.8@sha256:f099b700b824b7760cb846418f84a2c14c2f04992320506ab3ca5b79d3ac1232

ARG VERSION

USER root

# Prebuilt cp39-abi3 wheels exist for amd64 and arm64, so no compiler is needed.
RUN set -eux; \
    /app/venv/bin/pip install --no-cache-dir "chromadb==${VERSION}" "fastapi==0.115.12" "opentelemetry-instrumentation-fastapi==0.66b3"; \
    test "$(/app/venv/bin/python -c 'import importlib.metadata as m; print(m.version("chromadb"))')" = "${VERSION}"; \
    chown -R root:root /app/venv; \
    chmod -R a+rX /app/venv

ENV IS_PERSISTENT=1 \
    PERSIST_DIRECTORY=/config/chroma \
    CHROMA_HOST_ADDR=0.0.0.0 \
    CHROMA_HOST_PORT=8000 \
    CHROMA_WORKERS=1 \
    CHROMA_TIMEOUT_KEEP_ALIVE=30

USER apps
COPY --chmod=0755 . /

EXPOSE 8000
VOLUME /config
WORKDIR /config

CMD ["/start.sh"]
