
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

ARG VERSION
USER root

ENV \
  HOME=/config \
  UV_CACHE_DIR=/tmp/uv \
  PIP_CACHE_DIR=/tmp/pip \
  MPLCONFIGDIR=/tmp/matplotlib \
  UV_PYTHON_INSTALL_DIR=/usr/local/share/uv-python \
  PATH=/app/cq-venv/bin:$PATH

# cadquery 2.2.0b0 needs Python <3.11, so a separate Python 3.10 is installed with uv.
# UNVERIFIED: the GL/X11 package set the OCP wheel needs on this Ubuntu release.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
      libgl1 \
      libglu1-mesa \
      libxrender1 \
      libxext6 \
      libsm6 \
  && rm -rf /var/lib/apt/lists/*

# jupyter-cadquery 3.x declares `cadquery (==master)` under its prod extra, which uv cannot parse
# (every 3.x release has it, so no version cap can avoid it). jupyter-cadquery and cadquery-server
# are therefore installed with --no-deps, and their runtime dependencies are listed explicitly.
# Runtime deps are taken from the cadquery-server 0.4.1 and jupyter-cadquery 3.5.1 metadata.
# aarch64 has no cp310 wheel for nlopt, so it is built from source there and needs cmake, swig and a C++ toolchain.
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends cmake swig g++ make \
  && pip install uv \
  && uv python install 3.10 \
  && uv venv --python 3.10 /app/cq-venv \
  && uv pip install --python /app/cq-venv/bin/python \
    "cadquery==2.2.0b0" "casadi>=3.5.6rc2,<4.0.0" "cadquery-massembly>=0.9.0,<0.10.0" \
    "CairoSVG>=2.5.2,<3.0.0" "Flask>=2.2.2,<3.0.0" "matplotlib>=3.5.3,<4.0.0" "minify-html>=0.10.0,<0.11.0" \
    "cad-viewer-widget~=1.4.0" "cachetools~=5.2.0" "numpy-quaternion==2022.4.1" "webcolors~=1.12" \
  && uv pip install --python /app/cq-venv/bin/python --no-deps "cadquery-server==${VERSION}" "jupyter-cadquery==3.5.1" \
  && pip uninstall --yes uv \
  && apt-get purge -y --auto-remove cmake swig \
  && rm -rf /var/lib/apt/lists/* \
  && rm -rf /root/.cache /tmp/* \
  && chown -R root:root /app/cq-venv && chmod -R 755 /app/cq-venv

COPY --chmod=0755 . /

USER apps

EXPOSE 5000

VOLUME /config
