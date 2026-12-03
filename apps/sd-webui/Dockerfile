FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

ARG VERSION
# Git refs for CLIP and open_clip, the same commits that upstream v1.10.1 pins in modules/launch_utils.py.
ARG CLIP_PKG_REF=d50d76daa670286dd6cacf3bcd80b5e4823fc8e1
ARG OPENCLIP_PKG_REF=bb6e834e9c70d9c27d0dc3ecedeebeaeb1ffad6b
USER root

# /app is read-only at runtime. Caches and HOME go to /tmp, data and outputs to /config.
ENV PYTHONUNBUFFERED=1 \
    PIP_ROOT_USER_ACTION=ignore \
    PIP_CACHE_DIR=/tmp/pip \
    HOME=/tmp/home \
    XDG_CACHE_HOME=/tmp/.cache \
    DATA_DIR=/config/data \
    WEBUI_PORT=7860

# UNVERIFIED: package names. git is needed for the CLIP and open_clip git installs.
# ffmpeg and libgl1 are assumed needed by the pinned requirements. Check on the first build.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        git \
        ffmpeg \
        libgl1 \
        libglib2.0-0; \
    rm -rf /var/lib/apt/lists/*

# Source at build time, from the release tag. Upstream clones five more repos (stablediffusion,
# BLIP, k-diffusion, generative-models, stable-diffusion-webui-assets) into repositories/ at
# pinned refs. Those refs are not in the plan, so they are not added yet (UNVERIFIED gap).
RUN set -eux; \
    mkdir -p /app/stable-diffusion-webui; \
    curl -fsSL -o /tmp/sd-webui.tar.gz \
        "https://github.com/AUTOMATIC1111/stable-diffusion-webui/archive/refs/tags/v${VERSION}.tar.gz"; \
    tar xzf /tmp/sd-webui.tar.gz -C /app/stable-diffusion-webui --strip-components=1; \
    rm -f /tmp/sd-webui.tar.gz

# Python deps go into the base image's /app/venv at build time, never at runtime.
# UNVERIFIED: Python 3.15 compatibility of the pinned torch, xformers and gradio stack.
# xformers is not installed. The upstream gradio routes.py sed patch is dropped: it is tied to
# /usr/local/lib/python3.10 and must be re-checked against the venv's gradio before it is added back.
# Pillow 9.5.0 has no Python 3.15 wheel and its sdist setup.py fails on Python 3.13+ (locals() after exec).
# 10.4.0 is the newest release that gradio 3.41.2 (pillow<11) accepts and it reads its version without exec.
# numpy, scikit-image, safetensors, transformers and pillow-avif-plugin pins have no Python 3.15 wheels and their sdists
# fail to compile (scikit-image 0.21 pythran needs C++17), so they become minimum versions and pip picks 3.15 wheels.
RUN set -eux; \
    sed -i 's/^Pillow==9\.5\.0/Pillow==10.4.0/' /app/stable-diffusion-webui/requirements_versions.txt; \
    sed -i -E 's/^(numpy|scikit-image|safetensors|transformers|pillow-avif-plugin)==/\1>=/' /app/stable-diffusion-webui/requirements_versions.txt; \
    grep -q '^scikit-image>=' /app/stable-diffusion-webui/requirements_versions.txt; \
    grep -q '^Pillow==10\.4\.0' /app/stable-diffusion-webui/requirements_versions.txt; \
    /app/venv/bin/pip install --no-cache-dir -r /app/stable-diffusion-webui/requirements_versions.txt; \
    /app/venv/bin/pip install --no-cache-dir "git+https://github.com/openai/CLIP.git@${CLIP_PKG_REF}"; \
    /app/venv/bin/pip install --no-cache-dir "git+https://github.com/mlfoundations/open_clip.git@${OPENCLIP_PKG_REF}"

RUN set -eux; \
    chmod -R a+rX /app; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 7860
VOLUME /config

WORKDIR /app/stable-diffusion-webui
