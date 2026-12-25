
# Legacy Firezone 0.7.x omnibus release. The WireGuard/nftables data plane needs root and NET_ADMIN, which
# this rootless image does not have (see plan.md section 10): only the portal can run unprivileged.
ARG ELIXIR_VERSION=1.14.3
ARG OTP_VERSION=25.2.1
# glibc builder (the upstream firezone/elixir builder is alpine/musl and would not run on the ubuntu runtime).
# Tag and digest read from Docker Hub on 2026-11-28; amd64 and arm64 are published.
ARG BUILDER_IMAGE=hexpm/elixir:${ELIXIR_VERSION}-erlang-${OTP_VERSION}-ubuntu-jammy-20260509@sha256:a4ccc904c4e2aeb974a912e8306644c4d43a1d761fb5fbef237b8e9ce7bb51ca

FROM ${BUILDER_IMAGE} AS builder

ARG VERSION
ARG NODE_VERSION
ARG TARGETARCH
ENV MIX_ENV=prod \
    HEX_HOME=/tmp/hex \
    MIX_HOME=/tmp/mix \
    VERSION=${VERSION}

WORKDIR /src

RUN \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    libatomic1 \
    python3 && \
  rm -rf /var/lib/apt/lists/*

# Upstream builds the web assets with Node 18. Its node-sass does not compile with the Node 26 of the base images.
RUN \
  echo "**** install node ${NODE_VERSION} and yarn ****" && \
  case "${TARGETARCH}" in \
    amd64) NODE_ARCH=x64 ;; \
    arm64) NODE_ARCH=arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /tmp/node.tar.gz \
    "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${NODE_ARCH}.tar.gz" && \
  tar xzf /tmp/node.tar.gz -C /usr/local --strip-components=1 --no-same-owner && \
  npm install -g --no-audit --no-fund yarn@1.22.19

RUN \
  echo "**** fetch firezone ${VERSION} ****" && \
  curl -fL "https://github.com/firezone/firezone/archive/refs/tags/${VERSION}.tar.gz" -o /tmp/firezone.tar.gz && \
  tar xzf /tmp/firezone.tar.gz --strip-components=1 -C /src && \
  rm -f /tmp/firezone.tar.gz

RUN \
  echo "**** build release ****" && \
  mix local.hex --force && \
  mix local.rebar --force && \
  mix deps.get --only prod && \
  mkdir -p config && \
  mix deps.compile && \
  cd apps/fz_http/assets && \
  yarn install --frozen-lockfile && \
  yarn deploy && \
  cd .. && \
  mix phx.digest && \
  cd /src && \
  mix compile && \
  mix release

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG TARGETARCH
USER root

RUN \
  echo "**** install runtime packages ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    iproute2 \
    libcap2-bin \
    libncurses6 \
    libstdc++6 \
    nftables \
    openssl && \
  # start.sh uses this copy to pass NET_ADMIN on to Firezone, which runs as a normal user
  cp /usr/bin/setpriv /usr/local/bin/with-net-admin && \
  setcap cap_net_admin=ep /usr/local/bin/with-net-admin && \
  mkdir -p /usr/share/licenses/firezone && \
  rm -rf /var/lib/apt/lists/*

# release from the builder stage, read-only at runtime
COPY --from=builder /src/_build/prod/rel/firezone /app
COPY --from=builder /src/LICENSE /usr/share/licenses/firezone/LICENSE

USER apps
ENV HOME=/config \
    TMPDIR=/tmp \
    RELEASE_TMP=/tmp/release \
    RELEASE_DISTRIBUTION=none \
    ERL_CRASH_DUMP=/tmp/erl_crash.dump \
    PHOENIX_HTTP_PORT=13000

# copy local files
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 13000
EXPOSE 51820/udp
VOLUME /config

WORKDIR /app
