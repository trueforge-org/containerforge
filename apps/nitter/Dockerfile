# hadolint ignore=DL3007,DL3002
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

ARG VERSION
ARG TARGETARCH

USER root

# libpcre3 is not in ubuntu 26.04 (apt: "Unable to locate package libpcre3"); use PCRE2 as apps/tvheadend does.
# build-essential provides the gcc that the nim C backend needs to compile nimble dependencies.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        xz-utils \
        libsass-dev \
        libpcre2-dev \
    && rm -rf /var/lib/apt/lists/*

# Nim 2.4.2 toolchain. Nim 2.2.6 has no linux_arm64 binary, so both arches use 2.4.2. Checksums are the published .sha256 files.
RUN case "${TARGETARCH}" in \
      amd64) NIM_ARCH=x64; NIM_SHA256=0ee5b16e81852a956d4fddb4aa44b5958c645c992132fa43be45f489573ee325 ;; \
      arm64) NIM_ARCH=arm64; NIM_SHA256=58e86d84e679d003ec04320b2411cd10aefd942132f9eaf6c583012b22be3595 ;; \
      *) echo "unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac && \
    curl -fsSL -o /tmp/nim.tar.xz "https://nim-lang.org/download/nim-2.4.2-linux_${NIM_ARCH}.tar.xz" \
    && echo "${NIM_SHA256}  /tmp/nim.tar.xz" | sha256sum -c - \
    && mkdir -p /opt/nim \
    && tar -xJf /tmp/nim.tar.xz -C /opt/nim --strip-components=1 \
    && rm -f /tmp/nim.tar.xz
ENV PATH="/opt/nim/bin:/root/.nimble/bin:${PATH}"

# UNVERIFIED: the source archive has no published checksum. The commit SHA in VERSION is the pin.
RUN mkdir -p /tmp/src \
    && curl -fsSL -o /tmp/nitter.tar.gz "https://github.com/zedeus/nitter/archive/${VERSION}.tar.gz" \
    && tar -xzf /tmp/nitter.tar.gz -C /tmp/src --strip-components=1 \
    && rm -f /tmp/nitter.tar.gz

WORKDIR /tmp/src
RUN nimble install -y --depsOnly \
    && nimble build -d:danger -d:lto -d:strip --mm:refc \
    && nimble scss \
    && nimble md

# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

# libpcre3 is not in ubuntu 26.04; runtime PCRE2 package.
# hadolint ignore=DL3008,DL3015
RUN apt-get update && \
    apt-get install -y --no-install-recommends libpcre2-8-0 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /tmp/src/nitter /app/nitter/nitter
COPY --from=build /tmp/src/public /app/nitter/public
COPY --from=build /tmp/src/nitter.example.conf /defaults/nitter.conf
# UNVERIFIED: LICENSE file name in the upstream repo root. Check before the build.
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/nitter/LICENSE
RUN chmod -R 755 /app/nitter /defaults

COPY --chmod=0755 start.sh /start.sh

ENV HOME=/config \
    TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config

CMD ["/start.sh"]
