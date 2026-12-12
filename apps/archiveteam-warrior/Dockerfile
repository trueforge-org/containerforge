FROM ghcr.io/trueforge-org/python:3.15.2@sha256:064e0c7d1d04ba647bfd1f91e2bee22b8f8d1ad91e00997f3eae4deea94d2e9d

COPY --from=ghcr.io/astral-sh/uv:0.13.14@sha256:c27ad011934a5ce853963fef628d402706dac38f6621bf9ccdae416e8fb225e8 /uv /uvx /bin/

ARG VERSION
USER root

# Fetch warrior-code2 at the pinned commit and install it into the bundled /app/venv at build time.
# warrior-code2 is a set of VM boot scripts and is not pip-installable; run-warrior3 comes from seesaw-kit,
# which warrior-install.sh installs from the master branch of its git repository.
# seesaw-kit pins Tornado 4.x, whose httputil uses collections.MutableMapping (removed in Python 3.10), so
# seesaw-kit runs from its own Python 3.9 venv at /app/warrior-venv and /app/venv is left as bundled.
# UNVERIFIED: upstream builds on atdr.meo.ws/archiveteam/grab-base (wget-lua binaries, crane), which is not
# reproduced here.
RUN set -eux; \
    export UV_CACHE_DIR=/tmp/uv-cache UV_PYTHON_INSTALL_DIR=/opt/python; \
    apt-get update; \
    apt-get install -y --no-install-recommends git; \
    rm -rf /var/lib/apt/lists/*; \
    git clone --recurse-submodules https://github.com/ArchiveTeam/warrior-code2.git /tmp/warrior-code2; \
    git -C /tmp/warrior-code2 checkout --detach "${VERSION}"; \
    git -C /tmp/warrior-code2 submodule update --init --recursive; \
    cp -a /tmp/warrior-code2 /app/warrior-code2; \
    /bin/uv python install 3.9; \
    /bin/uv venv --python 3.9 /app/warrior-venv; \
    /bin/uv pip install --python /app/warrior-venv/bin/python "git+https://github.com/ArchiveTeam/seesaw-kit.git@master"; \
    install -D -m 0644 /app/warrior-code2/LICENSE /usr/share/licenses/archiveteam-warrior/LICENSE; \
    rm -rf /app/warrior-code2/.git /tmp/warrior-code2 /tmp/uv-cache

ENV HOME=/config \
    PATH=/app/venv/bin:${PATH}

USER apps
COPY --chmod=0755 . /

EXPOSE 8001
VOLUME /config
STOPSIGNAL SIGINT
