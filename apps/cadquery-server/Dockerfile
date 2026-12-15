FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

ENV \
  HOME=/config \
  UV_CACHE_DIR=/tmp/uv \
  PIP_CACHE_DIR=/tmp/pip \
  MPLCONFIGDIR=/tmp/matplotlib \
  PATH=/usr/local/python3.10/bin:/app/cq-venv/bin:$PATH

# cadquery 2.2.0b0 needs Python <3.11. Build Python 3.10 from source
# (uv python install 3.10 has no arm64 wheel, and Ubuntu 26.04 ships only 3.14).
RUN set -eux; \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    wget \
    ca-certificates \
    libgl1 \
    libglu1-mesa \
    libxrender1 \
    libxext6 \
    libsm6 \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libffi-dev \
    liblzma-dev \
  && rm -rf /var/lib/apt/lists/* && \
  wget -q -O /tmp/python.tgz "https://www.python.org/ftp/python/3.10.15/Python-3.10.15.tgz" && \
  tar xzf /tmp/python.tgz -C /tmp && \
  cd /tmp/Python-3.10.15 && \
  ./configure --prefix=/usr/local/python3.10 --enable-optimizations --with-ensurepip=install >/dev/null 2>&1 && \
  make -j"$(nproc)" install >/dev/null 2>&1 && \
  cd / && \
  rm -rf /tmp/Python-3.10.15 /tmp/python.tgz && \
  ln -sf /usr/local/python3.10/bin/python3.10 /usr/local/bin/python3.10 && \
  ln -sf /usr/local/python3.10/bin/python3 /usr/local/bin/python3 && \
  ln -sf /usr/local/python3.10/bin/pip3 /usr/local/bin/pip && \

RUN pip install uv \
  && uv venv --python /usr/local/bin/python3.10 /app/cq-venv \
  # jupyter-cadquery>=3.2.2,<4.0.0 (required by cadquery-server) ships invalid
  # metadata (cadquery ==master) that uv's resolver rejects, so install the
  # package without deps and pull in its real runtime dependencies directly.
  && uv pip install --python /app/cq-venv/bin/python --no-deps "cadquery-server[cadquery]==${VERSION}" \
  && uv pip install --python /app/cq-venv/bin/python \
      "cadquery==2.2.0b0" \
      "cadquery-ocp==7.5.3" \
      "numpy<1.24" \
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
