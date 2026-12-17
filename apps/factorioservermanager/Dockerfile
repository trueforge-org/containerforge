
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

# Factorio server manager is a prebuilt x86_64 binary and Factorio headless is x86_64 only.
# Factorio itself is NOT baked into the image: start.sh downloads it into /config on first start.
ENV HOME=/config

RUN echo "*** Installing Factorio Server Manager ***" && \
  if [ "${TARGETARCH}" != "amd64" ]; then echo "FSM and Factorio are x86_64 only"; exit 1; fi && \
  curl -fsSL -o /tmp/fsm.zip \
    "https://github.com/OpenFactorioServerManager/factorio-server-manager/releases/download/${VERSION}/factorio-server-manager-linux-${VERSION}.zip" && \
  mkdir -p /tmp/fsm-extract /app && \
  unzip -q /tmp/fsm.zip -d /tmp/fsm-extract && \
  mv /tmp/fsm-extract/factorio-server-manager /app/fsm && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/factorioservermanager && \
  curl -fsSL -o /usr/share/licenses/factorioservermanager/LICENSE \
    "https://raw.githubusercontent.com/OpenFactorioServerManager/factorio-server-manager/${VERSION}/LICENSE.md" && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /


EXPOSE 8080
EXPOSE 34197/udp

VOLUME /config

WORKDIR /app/fsm
CMD ["/start.sh"]
