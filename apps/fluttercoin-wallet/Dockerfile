FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root
RUN \
  echo "*** Installing unzip ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends unzip && \
  rm -rf /var/lib/apt/lists/*

RUN \
  echo "*** Installing Fluttercoin daemon ***" && \
  FLT_VERSION="${VERSION%-flt}" && \
  FLT_VERSION="${FLT_VERSION#v}" && \
  curl -fsSL -o /tmp/fluttercoin.zip \
    "https://github.com/ofeefee/fluttercoin/releases/download/${VERSION}/fluttercoin-64-linux-v${FLT_VERSION}.zip" && \
  mkdir -p /app/fluttercoin/bin && \
  unzip -j /tmp/fluttercoin.zip fluttercoind -d /app/fluttercoin/bin && \
  chmod 0755 /app/fluttercoin/bin/fluttercoind && \
  rm -f /tmp/fluttercoin.zip

ENV HOME=/config

RUN mkdir -p /config && chown apps:apps /config

USER apps
COPY --chmod=0755 . /

EXPOSE 7408 7474
VOLUME /config
