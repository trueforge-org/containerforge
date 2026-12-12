
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

ARG VERSION

# that the chart uses. Python 3.15 is not in the package classifiers (it declares 3.11 to 3.14).
ENV \
  HOME=/config \
  GIT_TERMINAL_PROMPT=0

USER root
WORKDIR /app

RUN set -eux; \
  /app/venv/bin/pip install --no-cache-dir "github-backup==${VERSION}"; \
  mkdir -p /usr/share/licenses/github-backup; \
  curl -fsSL -o /usr/share/licenses/github-backup/LICENSE.txt \
    "https://raw.githubusercontent.com/josegonzalez/python-github-backup/${VERSION}/LICENSE.txt"; \
  chown -R root:root /app; \
  chmod -R 755 /app; \
  rm -rf /root/.cache /tmp/*

USER apps
COPY --chmod=0755 . /

# No EXPOSE: the tool is a one-shot CLI with no listeners.
VOLUME /config
WORKDIR /config
