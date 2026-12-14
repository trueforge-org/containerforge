FROM docker.io/library/golang:1.27.5-trixie@sha256:0927a69e8e51ee2a7c8a9eebd81faf0dc9b363f3192a7e84f8c9b41635565f3c AS build

ARG VERSION
ARG TARGETARCH
ARG TARGETOS=linux
USER root

ENV GOCACHE=/tmp/go-cache \
    GOMODCACHE=/tmp/go-mod

RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src /out && \
  curl -fL -o /tmp/src.tar.gz \
    "https://github.com/kubernetes-csi/external-snapshotter/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/src.tar.gz -C /tmp/src --strip-components=1 && \
  rm -f /tmp/src.tar.gz

RUN \
  echo "**** compile snapshot-controller ****" && \
  cd /tmp/src && \
  CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -ldflags="-s -w" \
    -o /out/snapshot-controller ./cmd/snapshot-controller

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# add snapshot-controller binary
COPY --from=build --chmod=0755 /out/snapshot-controller /app/snapshot-controller/snapshot-controller

RUN \
  chown -R apps:apps /app/snapshot-controller && \
  chmod -R 755 /app/snapshot-controller

ENV HOME=/tmp

# add local files
USER apps
COPY --chmod=0755 . /

# ports
EXPOSE 8080
