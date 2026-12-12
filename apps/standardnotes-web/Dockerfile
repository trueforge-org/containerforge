FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS builder

ARG VERSION
ARG NODE_VERSION=22.14.0
ARG TARGETARCH
WORKDIR /tmp
ENV HOME=/tmp \
    npm_config_ignore_engines=true \
    npm_config_cache=/tmp/.npm \
    COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    PATH=/opt/node/bin:$PATH
USER root

# The base image ships no Node. Node 22 (.nvmrc) is installed from the upstream tarball, checked against SHASUMS256.txt.
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    xz-utils \
    python3 \
    make \
    g++ && \
  rm -rf /var/lib/apt/lists/* && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  cd /tmp && \
  curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" && \
  curl -fsSLO "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt" && \
  grep -F "  node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" SHASUMS256.txt | sha256sum -c - && \
  mkdir -p /opt/node && \
  tar -xJf "node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.xz" -C /opt/node --strip-components=1 && \
  rm -f /tmp/node-v* /tmp/SHASUMS256.txt

ADD https://github.com/standardnotes/app.git#@standardnotes/web@${VERSION} /tmp/src

WORKDIR /tmp/src
# Yarn 3.2.1 passes "-c core.autocrlf=false" as one argument, which git 2.5x rejects as an invalid key, so split it.
# The git dependencies are packed by yarn classic, whose engine check rejects Node 22 for decrypt, so it is ignored.
RUN sed -i 's/"-c core.autocrlf=false"/"-c","core.autocrlf=false"/g' .yarn/releases/yarn-3.2.1.cjs \
    && corepack enable \
    && corepack prepare yarn@3.2.1 --activate \
    && yarn install --immutable \
    && yarn build:web

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

USER root
COPY --from=builder --chown=568:568 /tmp/src/packages/web/dist/ /usr/share/nginx/html

# Copy configuration files into container
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config

USER apps
COPY --chmod=0755 . /
WORKDIR /usr/share/nginx/html
