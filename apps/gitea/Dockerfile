FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
  GITEA_WORK_DIR=/config/gitea \
  GITEA_CUSTOM=/config/gitea/custom \
  GITEA_APP_INI=/config/gitea/app.ini \
  GITEA_TEMP=/tmp/gitea \
  TMPDIR=/tmp/gitea

RUN echo "*** Installing Gitea ***" && \
  asset="gitea-${VERSION}-linux-${TARGETARCH}" && \
  curl -fsSL -o "/tmp/${asset}" \
    "https://github.com/go-gitea/gitea/releases/download/v${VERSION}/${asset}" && \
  curl -fsSL -o "/tmp/${asset}.sha256" \
    "https://github.com/go-gitea/gitea/releases/download/v${VERSION}/${asset}.sha256" && \
  (cd /tmp && sha256sum -c "${asset}.sha256") && \
  mkdir -p /app/gitea && \
  install -m 0755 "/tmp/${asset}" /app/gitea/gitea && \
  echo "*** Installing license (release binary does not ship LICENSE, so fetch it from the tag) ***" && \
  mkdir -p /usr/share/licenses/gitea && \
  curl -fsSL -o /usr/share/licenses/gitea/LICENSE \
    "https://raw.githubusercontent.com/go-gitea/gitea/v${VERSION}/LICENSE" && \
  echo "*** Cleaning Up ***" && \
  rm -f "/tmp/${asset}" "/tmp/${asset}.sha256"

USER apps
COPY --chmod=0755 . /

EXPOSE 3000 2222

VOLUME /config

CMD ["/start.sh"]
