# Build stage: volsync is a Go project; the trueforge ubuntu base ships go and git.
# CGO is enabled so gcc is installed for the cgo-dependent movers.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG RCLONE_VERSION
ARG RCLONE_GIT_HASH
ARG SYNCTHING_VERSION
ARG SYNCTHING_GIT_HASH
ARG DISKRSYNC_VERSION
ARG DISKRSYNC_GIT_HASH

USER root
ENV GOCACHE=/tmp/go-cache \
    GOMODCACHE=/tmp/go-mod \
    GOFLAGS=-mod=readonly \
    CGO_ENABLED=1

RUN apt-get update && \
  apt-get install -y --no-install-recommends build-essential && \
  rm -rf /var/lib/apt/lists/*

WORKDIR /src

# Download the volsync source at the pinned tag (UNVERIFIED: tarball URL pattern and source tree layout)
RUN set -eux; \
    mkdir -p /src/volsync /out/bin; \
    curl -fsSL -o /tmp/volsync.tar.gz "https://github.com/backube/volsync/archive/refs/tags/${VERSION}.tar.gz"; \
    tar -xzf /tmp/volsync.tar.gz -C /src/volsync --strip-components=1; \
    rm -f /tmp/volsync.tar.gz

# Operator (manager). UNVERIFIED: main package path at the tag
RUN set -eux; \
    cd /src/volsync; \
    go build -ldflags "-s -w" -o /out/manager ./cmd

# rclone mover, pinned by tag and commit hash as upstream does
RUN set -eux; \
    git clone --depth 1 --branch "${RCLONE_VERSION}" https://github.com/rclone/rclone.git /src/rclone; \
    test "$(git -C /src/rclone rev-parse HEAD)" = "${RCLONE_GIT_HASH}"; \
    make -C /src/rclone rclone; \
    install -m 0755 /src/rclone/rclone /out/bin/rclone

# syncthing mover, pinned by tag and commit hash
RUN set -eux; \
    git clone --depth 1 --branch "${SYNCTHING_VERSION}" https://github.com/syncthing/syncthing.git /src/syncthing; \
    test "$(git -C /src/syncthing rev-parse HEAD)" = "${SYNCTHING_GIT_HASH}"; \
    cd /src/syncthing; \
    go run build.go -no-upgrade build; \
    install -m 0755 /src/syncthing/syncthing /out/bin/syncthing

# diskrsync, pinned by tag and commit hash. UNVERIFIED: upstream repo URL
RUN set -eux; \
    git clone --depth 1 --branch "${DISKRSYNC_VERSION}" https://github.com/dop251/diskrsync.git /src/diskrsync; \
    test "$(git -C /src/diskrsync rev-parse HEAD)" = "${DISKRSYNC_GIT_HASH}"; \
    cd /src/diskrsync; \
    go build -ldflags "-s -w" -o /out/bin/diskrsync .

# restic mover, built from the copy of restic in the volsync tree. UNVERIFIED: path and build steps at the tag
RUN set -eux; \
    cd /src/volsync/mover-restic/restic; \
    go run build.go --enable-cgo; \
    install -m 0755 ./restic /out/bin/restic

# diskrsync-tcp helper from the volsync tree. UNVERIFIED: path at the tag
RUN set -eux; \
    cd /src/volsync/diskrsync-tcp; \
    go build -ldflags "-s -w" -o /out/bin/diskrsync-tcp .

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ENV SYNCTHING_DATA_TRANSFERMODE=sendreceive

USER root

# Runtime tools used by the movers. UNVERIFIED: Ubuntu package names and whether the base already ships any of them
RUN set -eux; \
    apt-get update; \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        acl \
        findutils \
        openssh-client \
        openssl \
        rsync \
        stunnel4 \
        tar \
    ; \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /out/manager /manager
COPY --from=build /out/bin/ /usr/local/bin/

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/manager"]
CMD ["--health-probe-bind-address=:8081", "--metrics-bind-address=:8443", "--metrics-secure=true", "--metrics-require-rbac=false", "--leader-elect"]
