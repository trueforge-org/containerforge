FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

# set version label (IOPaint, the maintained successor of lama-cleaner)
ARG VERSION
USER root

# model caches persist in /config on purpose (the chart persists them too); a decision, see the plan
ENV HOME="/config" \
  TORCH_HOME="/config/cache/torch" \
  HF_HOME="/config/cache/huggingface"

RUN \
  echo "**** install runtime libraries for OpenCV ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libgl1 \
    libglib2.0-0t64 && \
  echo "**** install CPU PyTorch ****" && \
  # PyTorch 2.16 removed torch.jit.load and torch.jit.script, which IOPaint needs to load the lama model
  /app/venv/bin/pip install --no-cache-dir \
    "torch<2.16" torchvision \
    --index-url https://download.pytorch.org/whl/cpu && \
  echo "**** install IOPaint ${VERSION} ****" && \
  # IOPaint pins Pillow==9.5.0 and gradio==4.21.0 (which pins numpy 1.x); neither has a wheel for this Python,
  # so pip backtracks into source builds. Install IOPaint without deps and its other requirements with a
  # current Pillow, and skip gradio: it is only imported by the optional `iopaint start-web-config` command.
  /app/venv/bin/pip install --no-cache-dir --no-deps "IOPaint==${VERSION}" && \
  /app/venv/bin/python -c 'import importlib.metadata as m, re; print("\n".join(r for r in (m.requires("IOPaint") or []) if "extra ==" not in r and not re.match(r"(?i)(pillow|gradio)\b", r)))' > /tmp/iopaint-requirements.txt && \
  # IOPaint imports imghdr, which Python removed in 3.13; standard-imghdr is the PyPI backport
  /app/venv/bin/pip install --no-cache-dir -r /tmp/iopaint-requirements.txt "Pillow>=10" standard-imghdr && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* && \
  chown -R root:root /app && \
  chmod -R 755 /app && \
  rm -rf /tmp/*

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8080
VOLUME /config
WORKDIR /config
