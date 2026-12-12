
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config

RUN echo "*** Installing VoceChat server ${VERSION} ***" && \
  case "${TARGETARCH}" in \
    amd64) ARCH=x86_64 ;; \
    arm64) ARCH=aarch64 ;; \
    *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/vocechat.zip \
    "https://github.com/Privoce/vocechat-server-rust/releases/download/v${VERSION#v}/vocechat-server-v${VERSION#v}-${ARCH}-unknown-linux-musl.zip" && \
  mkdir -p /app/vocechat /usr/share/licenses/vocechat-server && \
  unzip -q /tmp/vocechat.zip -d /app/vocechat && \
  chmod 0755 /app/vocechat/vocechat-server && \
  printf '%s\n' \
    "VoceChat server (vocechat-server) ${VERSION}" \
    "Source: https://github.com/Privoce/vocechat-server-rust" \
    "No LICENSE file is published upstream. The upstream README describes the Big Time Public License:" \
    "free for personal use with up to 20 registered users, a paid license is required beyond that." \
    > /usr/share/licenses/vocechat-server/README && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -f /tmp/vocechat.zip

USER apps
COPY --chmod=0755 . /

EXPOSE 3000

VOLUME /config

WORKDIR /config
