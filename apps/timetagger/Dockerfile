
FROM ghcr.io/trueforge-org/python:3.15.2@sha256:443ed2e5cca6924794123905cb599a265ba830677d9e8391655a171002f4d573

ARG VERSION
USER root

ENV TIMETAGGER_BIND=0.0.0.0:8080 \
  TIMETAGGER_DATADIR=/config/timetagger

RUN echo "*** Installing TimeTagger ***" && \
  if [ ! -x /app/venv/bin/python ]; then python3 -m venv /app/venv; fi && \
  /app/venv/bin/python -m pip install -U --no-cache-dir pip && \
  /app/venv/bin/python -m pip install --no-cache-dir --no-compile \
    "timetagger==${VERSION}" \
    uvicorn \
    uvloop \
    httptools && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /root/.cache /tmp/* /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
