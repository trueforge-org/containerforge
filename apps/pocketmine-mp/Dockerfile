FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS src

ARG VERSION=5.44.3

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl git \
 && rm -rf /var/lib/apt/lists/* \
 # build/php is a git submodule (pmmp/php-build-scripts) that the GitHub tag tarball omits, so clone the tag with submodules.
 && git clone --depth 1 --branch "${VERSION}" --recurse-submodules \
      https://github.com/pmmp/PocketMine-MP.git /tmp/pocketmine \
 && curl -fsSL -o /tmp/pocketmine/PocketMine-MP.phar \
      "https://github.com/pmmp/PocketMine-MP/releases/download/${VERSION}/PocketMine-MP.phar"


# PHP is compiled from the source tree with the upstream script (build/php/compile.sh).
# amd64 uses the linux64 target; arm64 uses linux64-aarch64. The same compiled PHP runs
# on the ubuntu 26.04 base used by the final stage, not upstream's 22.04.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build-php

ARG TARGETARCH

USER root

# Build dependencies for compiling PHP from source (autoconf, bison, re2c, cmake, etc.),
# plus the dev headers the compile.sh script links against.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential \
      autoconf \
      automake \
      libtool \
      libtool-bin \
      bison \
      re2c \
      cmake \
      pkg-config \
      libxml2-dev \
      libssl-dev \
      libcurl4-openssl-dev \
      git \
      ca-certificates \
      curl \
 && rm -rf /var/lib/apt/lists/*

COPY --from=src /tmp/pocketmine /tmp/pocketmine

# Long compile. Record the time in the PR.
# compile.sh writes its output to /opt/pocketmine/bin, which the final stage copies.
RUN if [ "${TARGETARCH}" = "arm64" ]; then TARGET=-t linux64-aarch64; else TARGET=-t linux64; fi \
 && cd /tmp/pocketmine/build/php \
 && ./compile.sh ${TARGET} -j "$(nproc)" -f -g -P5 \
 && mkdir -p /opt/pocketmine \
 && cp -r bin /opt/pocketmine/bin


FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION=5.44.3

ENV TERM=xterm \
    HOME=/config \
    TMPDIR=/tmp

USER root

COPY --from=build-php /opt/pocketmine/bin /opt/pocketmine/bin
COPY --from=src /tmp/pocketmine/PocketMine-MP.phar /opt/pocketmine/PocketMine-MP.phar
COPY --from=src /tmp/pocketmine/LICENSE /usr/share/licenses/pocketmine-mp/LICENSE

RUN ln -s /opt/pocketmine/bin/php7/bin/php /usr/local/bin/php \
 && chmod -R 755 /opt/pocketmine /usr/share/licenses/pocketmine-mp

WORKDIR /config
VOLUME ["/config"]
EXPOSE 19132/udp

COPY --chmod=0755 . /

USER apps
