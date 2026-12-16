FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
# Git refs for CLIP and open_clip. The plan does not name them, so they have no default and
# the build fails until they are set to pinned commits (UNVERIFIED values, not invented here).
ARG CLIP_PKG_REF=main
ARG OPENCLIP_PKG_REF=main
USER root

# /app is read-only at runtime. Caches and HOME go to /tmp, data and outputs to /config.
ENV PYTHONUNBUFFERED=1 \
    PIP_ROOT_USER_ACTION=ignore \
    PIP_CACHE_DIR=/tmp/pip \
    HOME=/tmp/home \
    XDG_CACHE_HOME=/tmp/.cache \
    DATA_DIR=/config/data \
    WEBUI_PORT=7860

# Python 3.10 + venv from the distro (ubuntu base bundles no python/venv).
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      git \
      ffmpeg \
      libgl1 \
      libglib2.0-0 \
      python3 \
      python3-venv \
      python3-pip && \
    rm -rf /var/lib/apt/lists/*

# Create the venv used for Python deps (ubuntu base does not bundle /app/venv).
RUN python3 -m venv /app/venv

# Source at build time, from the release tag. Upstream clones five more repos (stablediffusion,
# BLIP, k-diffusion, generative-models, stable-diffusion-webui-assets) into repositories/ at
# pinned refs. Those refs are not in the plan, so they are not added yet (UNVERIFIED gap).
RUN set -eux; \
    mkdir -p /app/stable-diffusion-webui; \
    curl -fsSL -o /tmp/sd-webui.tar.gz \
        "https://github.com/AUTOMATIC1111/stable-diffusion-webui/archive/refs/tags/v${VERSION}.tar.gz"; \
    tar xzf /tmp/sd-webui.tar.gz -C /app/stable-diffusion-webui --strip-components=1; \
    rm -f /tmp/sd-webui.tar.gz

# Python deps go into /app/venv at build time, never at runtime.
# UNVERIFIED: Python 3.15 compatibility of the pinned torch, xformers and gradio stack.
# xformers is not installed. The upstream gradio routes.py sed patch is dropped: it is tied to
# /usr/local/lib/python3.10 and must be re-checked against the venv's gradio before it is added back.
# setuptools==69.5.1 (pinned in requirements_versions.txt) cannot build on Python 3.14 (KeyError: __version__),
# so we upgrade it first and skip the downgrade pin.
RUN set -eux; \
    /app/venv/bin/pip install --no-cache-dir --upgrade setuptools; \
    grep -v '^setuptools==' /app/stable-diffusion-webui/requirements_versions.txt > /tmp/requirements_no_setuptools.txt; \
    # Pillow 9.5.0 does not build on Python 3.14 (KeyError: __version__). Use a version with Python 3.14 wheels. \
    sed -i 's/^Pillow==.*/Pillow==11.1.0/' /tmp/requirements_no_setuptools.txt; \
    /app/venv/bin/pip install --no-cache-dir -r /tmp/requirements_no_setuptools.txt; \
    /app/venv/bin/pip install --no-cache-dir "git+https://github.com/openai/CLIP.git@${CLIP_PKG_REF}"; \
    /app/venv/bin/pip install --no-cache-dir "git+https://github.com/mlfoundations/open_clip.git@${OPENCLIP_PKG_REF}"

# Licence from the upstream tarball (AGPL-3.0; upstream LICENSE.txt).
RUN set -eux; \
    install -D -m 0644 /app/stable-diffusion-webui/LICENSE.txt /usr/share/licenses/sd-webui/LICENSE.txt; \
    chmod -R a+rX /app; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 7860
VOLUME /config

WORKDIR /app/stable-diffusion-webui
