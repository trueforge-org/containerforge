FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG SCRUFFY_VERSION
USER root
ENV CARGO_HOME=/tmp/cargo

RUN echo "*** Installing Rust toolchain and build dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    cargo \
    rustc \
    pkg-config \
    libssl-dev \
    libcurl4-openssl-dev \
    ca-certificates \
    curl \
    build-essential && \
  rm -rf /var/lib/apt/lists/*

# No checksum is published for source tags. flexo's Cargo.lock is committed, so --locked pins dependencies.
# The tag archive is the source of flexo, and flexo_purge_cache sits at the repository root.
RUN echo "*** Building flexo ${VERSION} ***" && \
  mkdir -p /src/flexo /src/scruffy && \
  curl -fsSL "https://github.com/nroi/flexo/archive/refs/tags/${VERSION}.tar.gz" | tar xz --strip-components=1 -C /src/flexo && \
  cd /src/flexo/flexo && \
  CARGO_TARGET_DIR=/tmp/target-flexo cargo build --release --locked && \
  echo "*** Building scruffy ${SCRUFFY_VERSION} (purges the package cache) ***" && \
  curl -fsSL "https://github.com/nroi/scruffy/archive/refs/tags/${SCRUFFY_VERSION}.tar.gz" | tar xz --strip-components=1 -C /src/scruffy && \
  cd /src/scruffy && \
  CARGO_TARGET_DIR=/tmp/target-scruffy cargo build --release --locked && \
  rm -rf /tmp/cargo

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

USER root

ENV HOME=/config

# Package names on Ubuntu 26.04. Only add what ldd reports missing for the built binaries.
RUN echo "*** Installing flexo runtime dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    libssl3t64 \
    libcurl4t64 && \
  rm -rf /var/lib/apt/lists/*

COPY --chmod=0755 --from=build /tmp/target-flexo/release/flexo /usr/bin/flexo
COPY --chmod=0755 --from=build /tmp/target-scruffy/release/scruffy /usr/bin/scruffy
COPY --chmod=0755 --from=build /src/flexo/flexo_purge_cache /usr/bin/flexo_purge_cache

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 7878

HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 CMD ["/healthcheck.sh"]

VOLUME /config

CMD ["/start.sh"]
