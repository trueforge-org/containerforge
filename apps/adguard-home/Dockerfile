# Digest taken from the sibling apps/adguardhome-sync (ubuntu:26.04). The plan's 19cb2ce... digest is not in the repo.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# Static Go binary from the upstream release. The sha256 comes from the release's checksums.txt, which is the upstream-published checksum.
RUN case "${TARGETARCH}" in amd64|arm64) ;; *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; esac && \
  curl -fsSL -o /tmp/agh.tar.gz \
    "https://github.com/AdguardTeam/AdGuardHome/releases/download/v${VERSION#v}/AdGuardHome_linux_${TARGETARCH}.tar.gz" && \
  curl -fsSL -o /tmp/checksums.txt \
    "https://github.com/AdguardTeam/AdGuardHome/releases/download/v${VERSION#v}/checksums.txt" && \
  expected="$(awk -v f="./AdGuardHome_linux_${TARGETARCH}.tar.gz" '$2==f {print $1}' /tmp/checksums.txt)" && \
  echo "${expected}  /tmp/agh.tar.gz" | sha256sum -c - && \
  tar xzf /tmp/agh.tar.gz -C /tmp && \
  mkdir -p /app && \
  mv /tmp/AdGuardHome/AdGuardHome /app/AdGuardHome && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -rf /tmp/*

# No setcap: a file capability makes exec fail when the container's bounding set lacks NET_BIND_SERVICE.
USER apps
COPY --chmod=0755 . /

EXPOSE 3000/tcp 5353/tcp 5353/udp
VOLUME /config
