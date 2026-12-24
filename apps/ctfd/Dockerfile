FROM ghcr.io/trueforge-org/python:3.14.8@sha256:f099b700b824b7760cb846418f84a2c14c2f04992320506ab3ca5b79d3ac1232

ARG VERSION
# Commit of the 3.8.9 tag. Upstream publishes no checksum for the source archive, so the clone is checked against this commit.
ARG CTFD_COMMIT=5f345fbaa424e6a22b51addf7f27430927879ae2
USER root

# UNVERIFIED: the base is expected to be Debian/Ubuntu with apt, and to ship /app/venv (plan.md section 3). Check both on the first build.
RUN echo "*** Fetching CTFd ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends git && \
  git -c advice.detachedHead=false clone --depth 1 --branch "${VERSION}" \
    https://github.com/CTFd/CTFd.git /tmp/CTFd && \
  test "$(git -C /tmp/CTFd rev-parse HEAD)" = "${CTFD_COMMIT}" && \
  rm -rf /tmp/CTFd/.git && \
  mkdir -p /app && \
  mv /tmp/CTFd /app/CTFd && \
  apt-get purge -y --auto-remove git && \
  rm -rf /var/lib/apt/lists/*

# Dependencies are installed into /app/venv at build time, which is allowed. Nothing is written there at runtime.
# UNVERIFIED: build-essential, libffi-dev and libssl-dev are needed only if a pinned package has no wheel for Python 3.14. Not added.
RUN echo "*** Installing CTFd Python dependencies ***" && \
  /app/venv/bin/python -m pip install --no-cache-dir -r /app/CTFd/requirements.txt && \
  for req in /app/CTFd/CTFd/plugins/*/requirements.txt; do \
    if [ -f "${req}" ]; then \
      /app/venv/bin/python -m pip install --no-cache-dir -r "${req}"; \
    fi; \
  done && \
  # CTFd pins werkzeug 2.2.3, which uses ast.Str (removed in Python 3.12). 2.3.8 uses ast.Constant.
  /app/venv/bin/python -m pip install --no-cache-dir "werkzeug==2.3.8" && \
  # CTFd's filesystem cache defaults to /app/CTFd/.data, which is read-only at runtime. start.sh creates the target under /tmp.
  ln -s /tmp/ctfd-data /app/CTFd/.data && \
  # CTFd's default SQLite database is /app/CTFd/CTFd/ctfd.db. Point it at /config so the data persists.
  ln -s /config/ctfd.db /app/CTFd/CTFd/ctfd.db && \
  chown -R root:root /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config
