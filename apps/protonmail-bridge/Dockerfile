# Build stage: produce the bridge CLI binaries for the target architecture
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
ARG TARGETARCH

USER root
WORKDIR /tmp/build

ENV GOCACHE=/tmp/go-cache \
    GOPATH=/tmp/go \
    GOMODCACHE=/tmp/go/pkg/mod

# UNVERIFIED: the golang version packaged for ubuntu 26.04 must satisfy the go.mod of proton-bridge v${VERSION}
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        git \
        gnupg \
        golang \
        libfido2-dev \
        libsecret-1-dev \
        libcbor-dev \
        make && \
    rm -rf /var/lib/apt/lists/*

# amd64: verify the vendor .deb signature and unpack it (no GUI libraries are installed)
# arm64: no prebuilt asset, so build from the tagged source
# UNVERIFIED: output paths inside the .deb and the Makefile targets (upstream image uses bridge, proton-bridge, vault-editor)
RUN set -eux; \
    mkdir -p /tmp/build/out; \
    curl -fsSL -o /tmp/build/LICENSE "https://raw.githubusercontent.com/ProtonMail/proton-bridge/v${VERSION}/LICENSE"; \
    if [ "${TARGETARCH}" = "amd64" ]; then \
      base="https://github.com/ProtonMail/proton-bridge/releases/download/v${VERSION}"; \
      deb="protonmail-bridge_${VERSION}-1_amd64.deb"; \
      curl -fsSL -o /tmp/build/bridge.deb "${base}/${deb}"; \
      curl -fsSL -o /tmp/build/bridge.deb.sig "${base}/${deb}.sig"; \
      curl -fsSL -o /tmp/build/bridge_pubkey.gpg "${base}/bridge_pubkey.gpg"; \
      export GNUPGHOME="$(mktemp -d)"; \
      gpg --batch --import /tmp/build/bridge_pubkey.gpg; \
      gpg --batch --verify /tmp/build/bridge.deb.sig /tmp/build/bridge.deb; \
      dpkg-deb -x /tmp/build/bridge.deb /tmp/build/deb; \
      find /tmp/build/deb -type f \( -name bridge -o -name proton-bridge \) -exec install -m 0755 {} /tmp/build/out/ \; ; \
    else \
      git clone --depth 1 --branch "v${VERSION}" https://github.com/ProtonMail/proton-bridge.git /tmp/build/src; \
      make -C /tmp/build/src build-nogui; \
      make -C /tmp/build/src vault-editor; \
      find /tmp/build/src -maxdepth 3 -type f \( -name bridge -o -name proton-bridge -o -name vault-editor \) -perm -u+x -exec install -m 0755 {} /tmp/build/out/ \; ; \
    fi; \
    rm -rf /tmp/build/deb /tmp/build/src /tmp/go-cache /tmp/go

# Final stage: runtime with the keychain tools the bridge needs
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

USER root

# UNVERIFIED: the package list follows upstream shenxn/protonmail-bridge-docker; socat is needed only if the bridge binds to localhost
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        gnupg \
        libfido2-1 \
        libsecret-1-0 \
        pass \
        socat && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /app/protonmail-bridge /usr/share/licenses/protonmail-bridge
COPY --from=build /tmp/build/out/ /app/protonmail-bridge/
COPY --from=build /tmp/build/LICENSE /usr/share/licenses/protonmail-bridge/LICENSE
RUN chmod -R 755 /app/protonmail-bridge

# The base image pollutes /config with root-owned content (.gnupg mode 700, .wget-hsts, go).
# Docker seeds a named volume from the image's /config at mount time, so those root-owned
# entries would land in the empty /config volume and the apps user could not chmod or write
# into them. Remove them at build time so /config mounts empty and start.sh creates them.
RUN rm -rf /config/.gnupg /config/.wget-hsts /config/go

# Keychain and bridge state live under /config
ENV HOME=/config \
    GNUPGHOME=/config/.gnupg \
    PASSWORD_STORE_DIR=/config/.password-store

USER apps
COPY --chmod=0755 . /

# No EXPOSE yet: the bridge listen ports are UNVERIFIED (see settings.yaml)
VOLUME /config
