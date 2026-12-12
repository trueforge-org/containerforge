# Upstream linuxserver/nntp2nntp (WTFPL) is Python 2 only and its setup.py needs distutils, which Python 3.15 no longer
# ships. scripts/nntp2nntp.py is a Python 3 port of the 0.3 nntp2nntp.py (the proxy), so only its dependencies are
# installed here. nntppost.py is not shipped: it needs twisted.news, which Twisted removed.
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

# Ported source version, matches VERSION in docker-bake.hcl
ARG VERSION

USER root

# Dependency versions were run against the ported script on Python 3.15.
RUN /app/venv/bin/python -m pip install --no-cache-dir \
      "twisted==26.10.0" "pyopenssl==26.5.1" "service_identity==26.1.0"

USER apps
COPY --chmod=0755 . /

EXPOSE 1563

VOLUME /config

CMD [""]
