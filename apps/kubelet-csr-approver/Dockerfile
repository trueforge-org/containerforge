FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7 AS builder

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  GOPATH=/tmp/go \
  GOCACHE=/tmp/go-build \
  GOMODCACHE=/tmp/go/pkg/mod \
  GOTOOLCHAIN=local \
  CGO_ENABLED=0

# UNVERIFIED: the ubuntu base provides the Go toolchain (as hishtory-server relies on). go.mod needs go 1.26.0.
RUN go version

RUN curl -fsSL -o /tmp/src.tar.gz "https://github.com/postfinance/kubelet-csr-approver/archive/refs/tags/${VERSION}.tar.gz" && \
    mkdir -p /build/src && \
    tar xzf /tmp/src.tar.gz -C /build/src --strip-components=1

RUN cd /build/src && \
    go mod download && \
    GOOS=linux GOARCH="${TARGETARCH}" go build \
      -trimpath \
      -ldflags "-s -w" \
      -o /out/kubelet-csr-approver \
      ./cmd/kubelet-csr-approver && \
    rm -rf /tmp/*

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

ARG VERSION
USER root

COPY --from=builder /out/kubelet-csr-approver /app/kubelet-csr-approver
COPY --from=builder /build/src/LICENSE /usr/share/licenses/kubelet-csr-approver/LICENSE

RUN chown -R root:root /app && \
    chmod -R 755 /app && \
    mkdir -p /config && \
    chown -R apps:apps /config

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

# metrics (8080) and health probe (8081), from upstream internal/cmd defaults
EXPOSE 8080 8081

VOLUME /config

WORKDIR /config
