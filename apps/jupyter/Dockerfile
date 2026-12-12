FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
ARG JUPYTERLAB_VERSION

ENV JUPYTER_PORT=8888

USER root

# Install notebook and JupyterLab into the base venv at build time; caches stay in /tmp.
# Upstream base-notebook also installs pandoc, fonts-liberation and run-one. Not ported (see PR notes).
RUN set -eux; \
    pip install uv; \
    UV_CACHE_DIR=/tmp/uv-cache uv pip install --python /app/venv/bin/python \
        "notebook==${VERSION}" \
        "jupyterlab==${JUPYTERLAB_VERSION}"; \
    pip uninstall --yes uv; \
    rm -rf /tmp/* /root/.cache; \
    /app/venv/bin/python -m pip check

# UNVERIFIED: dist-info licenses path for the pinned notebook release
RUN set -eux; \
    mkdir -p /usr/share/licenses/jupyter; \
    cp /app/venv/lib/python*/site-packages/notebook-*.dist-info/licenses/* /usr/share/licenses/jupyter/

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 8888

CMD [""]
