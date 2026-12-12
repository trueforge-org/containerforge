FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

# repo lives in /config/ipfs; caches and scratch go to /tmp
ENV IPFS_PATH=/config/ipfs \
    HOME=/config

# official kubo release tarball, verified against the upstream .sha512 file
RUN echo "*** Installing kubo ***" && \
  V="${VERSION#v}" && \
  file="kubo_v${V}_linux-${TARGETARCH}.tar.gz" && \
  curl -fsSL -o /tmp/kubo.tar.gz "https://github.com/ipfs/kubo/releases/download/v${V}/${file}" && \
  curl -fsSL -o /tmp/kubo.sha512 "https://github.com/ipfs/kubo/releases/download/v${V}/${file}.sha512" && \
  (cd /tmp && sed "s#  .*#  kubo.tar.gz#" kubo.sha512 | sha512sum -c -) && \
  tar xzf /tmp/kubo.tar.gz -C /tmp && \
  install -m 0755 /tmp/kubo/ipfs /app/ipfs && \
  ln -s /app/ipfs /usr/local/bin/ipfs && \
  echo "*** Installing licenses ***" && \
  mkdir -p /usr/share/licenses/ipfs && \
  cp /tmp/kubo/LICENSE* /usr/share/licenses/ipfs/ && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 4001 4001/udp 5001 8080

VOLUME /config

WORKDIR /config
