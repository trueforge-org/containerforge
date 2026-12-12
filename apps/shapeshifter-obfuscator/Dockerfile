FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

# renovate: datasource=git-tags depName=https://github.com/OperatorFoundation/shapeshifter-dispatcher versioning=semver
ARG VERSION=3.0.1
ARG TARGETARCH

USER root

# Go comes from the ubuntu base (same approach as apps/gluetun). UNVERIFIED: the base Go must satisfy the go directive in go.mod at v3.0.1.
# Build caches go to /tmp, never to /config or /app.
ENV GOCACHE=/tmp/go-cache \
    GOPATH=/tmp/go

# Fetch the tagged source and fail the build if the tag does not resolve to the expected commit.
# The commit must be updated together with VERSION (tag v3.0.1 = 401e1869e211f3dfbf627cd5e4d327ad3f91ea67).
RUN set -eux; \
    git clone --depth 1 --branch "v${VERSION}" \
        https://github.com/OperatorFoundation/shapeshifter-dispatcher /src/shapeshifter-dispatcher; \
    test "$(git -C /src/shapeshifter-dispatcher rev-parse HEAD)" = "401e1869e211f3dfbf627cd5e4d327ad3f91ea67"

# v3.0.1 transparent TCP server calls serverHandler with a nil connection when the shadow handshake fails
# (any plain TCP connect, including the readiness probe), and then panics. Skip nil connections. Fail the build if the patch does not apply.
RUN set -eux; \
    f=/src/shapeshifter-dispatcher/modes/transparent_tcp/transparent_tcp.go; \
    sed -i 's|^func serverHandler(name string, remote net.Conn, info \*pt.ServerInfo) {$|&\n\tif remote == nil {\n\t\treturn\n\t}|' "$f"; \
    grep -q '^	if remote == nil {$' "$f"

# UNVERIFIED: main package assumed at the repo root, as the upstream Dockerfile builds it (go build && go install).
# Tag v3.0.1 ships no go.sum, so -mod=mod lets go add the missing checksums for the pinned go.mod versions (verified via GOSUMDB).
RUN set -eux; \
    cd /src/shapeshifter-dispatcher; \
    GOFLAGS=-mod=mod CGO_ENABLED=0 GOARCH="${TARGETARCH}" go build -trimpath -ldflags="-s -w" \
        -o /out/shapeshifter-dispatcher .; \
    rm -rf /tmp/go-cache /tmp/go

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
USER root

ENV \
    HOME=/config

COPY --from=build /out/shapeshifter-dispatcher /app/shapeshifter-dispatcher
COPY --from=build /src/shapeshifter-dispatcher/LICENSE /usr/share/licenses/shapeshifter-obfuscator/LICENSE

RUN chown -R root:root /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

# UNVERIFIED: 2222 comes from upstream EXPOSE and the chart. Must match the listener in start.sh.
EXPOSE 2222

VOLUME /config
