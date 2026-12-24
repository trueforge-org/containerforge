FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6
ARG VERSION
USER root
WORKDIR /app

# The release zip is architecture-neutral, so one download serves amd64 and arm64.
# The checksum is the GitHub release asset digest; refresh it on each VERSION bump.
# Python 3.15 no longer has dataclasses._MISSING_TYPE. The greps fail the build once upstream changes those lines.
RUN set -eux; \
    echo "*** Installing Kapowarr ***"; \
    mkdir -p /app/kapowarr; \
    curl -fsSL -o /tmp/kapowarr.zip "https://github.com/Casvt/Kapowarr/releases/download/V${VERSION}/Kapowarr-release.zip"; \
    /app/venv/bin/python -m zipfile -e /tmp/kapowarr.zip /app/kapowarr; \
    grep -q '^from dataclasses import _MISSING_TYPE, ' /app/kapowarr/backend/internals/settings.py; \
    grep -q '^            _MISSING_TYPE$' /app/kapowarr/backend/internals/settings.py; \
    sed -i -e 's/^from dataclasses import _MISSING_TYPE, /from dataclasses import MISSING, /' \
      -e 's/^            _MISSING_TYPE$/            type(MISSING)/' /app/kapowarr/backend/internals/settings.py; \
    PIP_CACHE_DIR=/tmp/pip /app/venv/bin/pip install -r /app/kapowarr/requirements.txt; \
    mkdir -p /usr/share/licenses/kapowarr; \
    curl -fsSL -o /usr/share/licenses/kapowarr/LICENSE "https://raw.githubusercontent.com/Casvt/Kapowarr/V${VERSION}/LICENSE"; \
    chown -R root:root /app; \
    chmod -R 755 /app; \
    rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 5656
VOLUME /config
