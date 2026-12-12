FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

USER root

# noVNC is static web files. websockify (pure Python, PyPI) serves them with --web.
RUN echo "*** Installing noVNC ${VERSION} ***" && \
  mkdir -p /app/novnc /usr/share/licenses/novnc && \
  curl -fL -o /tmp/novnc.tar.gz \
    "https://api.github.com/repos/novnc/noVNC/tarball/v${VERSION}" && \
  tar xzf /tmp/novnc.tar.gz -C /app/novnc --strip-components=1 && \
  install -m 0644 /app/novnc/LICENSE.txt /usr/share/licenses/novnc/LICENSE.txt && \
  /app/venv/bin/python -m pip install --no-cache-dir "websockify==0.13.0" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/novnc.tar.gz

ENV \
  HOME=/config \
  REMOTE_HOST=localhost \
  REMOTE_PORT=5900

USER apps
COPY --chmod=0755 . /

EXPOSE 6080

VOLUME /config
