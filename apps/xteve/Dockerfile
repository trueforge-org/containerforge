FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing xTeVe ***" && \
  curl -fsSL -o \
    /tmp/xteve.zip \
    "https://github.com/xteve-project/xTeVe-Downloads/raw/master/xteve_linux_${TARGETARCH}.zip" && \
  unzip -o /tmp/xteve.zip -d /app && \
  chmod 0755 /app/xteve && \
  mkdir -p /usr/share/licenses/xteve && \
  curl -fsSL -o /usr/share/licenses/xteve/LICENSE \
    "https://raw.githubusercontent.com/xteve-project/xTeVe/master/LICENSE" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm /tmp/xteve.zip

USER apps
COPY --chmod=0755 . /

EXPOSE 34400

VOLUME /config
