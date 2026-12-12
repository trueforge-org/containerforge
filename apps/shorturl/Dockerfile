# Ubuntu base as used by apps/pwndrop (Go built in a build stage, copied into the runtime stage).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG CHECKSUM

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      build-essential \
      golang-go \
 && rm -rf /var/lib/apt/lists/*

# Caches go to /tmp. v0.1.0 predates Go modules (no go.mod) and its vendor/ directory only holds
# empty submodule folders, and `go get` no longer works in GOPATH mode. Build in module mode instead:
# generate a go.mod, resolve the dependencies, embed the static files with `rice` and compile.
ENV GOPATH=/tmp/go \
    GOCACHE=/tmp/go-build \
    GOFLAGS=-mod=mod \
    CGO_ENABLED=0 \
    PATH=/tmp/go/bin:${PATH}

RUN set -eux; \
    mkdir -p /tmp/src /tmp/dl; \
    curl -fsSL -o /tmp/dl/shorturl.tar.gz \
      "https://git.mills.io/prologic/shorturl/archive/${VERSION}.tar.gz"; \
    echo "${CHECKSUM}  /tmp/dl/shorturl.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/dl/shorturl.tar.gz -C /tmp/src --strip-components=1; \
    cd /tmp/src; \
    rm -rf vendor; \
    go mod init github.com/prologic/shorturl; \
    go mod tidy; \
    go install github.com/GeertJohan/go.rice/rice@v1.0.3; \
    rice embed-go; \
    go build -tags "netgo static_build" -installsuffix netgo -ldflags "-w" -o shorturl .; \
    mkdir -p /app/shorturl; \
    cp shorturl /app/shorturl/shorturl; \
    rm -rf /tmp/dl /tmp/src /tmp/go /tmp/go-build

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

USER root

COPY --from=build /app/shorturl /app/shorturl
RUN chown -R root:root /app/shorturl \
 && chmod -R 755 /app/shorturl

USER apps
COPY --chmod=0755 . /

ENV HOME=/config

EXPOSE 8000
VOLUME /config
WORKDIR /config
