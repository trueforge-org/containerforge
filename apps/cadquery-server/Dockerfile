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
# hadolint ignore=DL3008
RUN apt-get update && apt-get install -y --no-install-recommends \
      cmake \
      libgl1 \
      libglu1-mesa \
      libxrender1 \
      libxext6 \
      libsm6 \
  && rm -rf /var/lib/apt/lists/*

RUN pip install uv \
  && uv python install 3.10 \
  && uv venv --python 3.10 /app/cq-venv \
  # jupyter-cadquery>=3.2.2,<4.0.0 (required by cadquery-server) ships invalid
  # metadata (cadquery ==master) that uv's resolver rejects, so install the
  # package without deps and pull in its real runtime dependencies directly.
  && uv pip install --python /app/cq-venv/bin/python --no-deps "cadquery-server[cadquery]==${VERSION}" \
  && uv pip install --python /app/cq-venv/bin/python \
      "cadquery==2.2.0b0" \
      # cadquery-ocp 7.5.3 ships no arm64 wheels; 7.9.3.0 is the first release
      # with manylinux aarch64 wheels, so it is required for arm64 builds.
      "cadquery-ocp==7.9.3.0" \
      # nlopt <2.11.0 has no arm64 wheels and its cmake build is incompatible with
      # the cmake 4.x on this base image, so pin 2.11.0 which ships manylinux aarch64
      # wheels. nlopt 2.11.0 requires numpy>=2.
      "nlopt==2.11.0" \
      "numpy>=2" \
      "cadquery-massembly>=0.9.0,<0.10.0" \
      "CairoSVG>=2.5.2,<3.0.0" \
      "minify-html>=0.10.0,<0.11.0" \
      "Flask>=2.2.2,<3.0.0" \
      "casadi>=3.5.6rc2,<4.0.0" \
      "matplotlib>=3.5.3,<4.0.0" \
      "typing_extensions" \
      "path" \
  && pip uninstall --yes uv \
  && rm -rf /root/.cache /tmp/* \
  && chown -R root:root /app/cq-venv && chmod -R 755 /app/cq-venv

COPY --chmod=0755 . /

USER apps

EXPOSE 5000

VOLUME /config
