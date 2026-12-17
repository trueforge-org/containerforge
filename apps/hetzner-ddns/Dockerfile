# build stage: static Go binary. BLOCKER: upstream targets dns.hetzner.com, shut down May 2026 (see plan.md section 10).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4 AS build

# VERSION is the upstream commit SHA (no release tags are usable)
ARG VERSION
ARG TARGETARCH
USER root
ENV GOCACHE=/tmp/go-cache \
    GOPATH=/tmp/go \
    CGO_ENABLED=0

WORKDIR /src

RUN \
  mkdir -p \
    /tmp/go-cache \
    /out && \
  curl -fL -o \
    /tmp/hetzner-ddns.tar.gz \
    "https://github.com/kutzilla/docker-hetzner-ddns/archive/${VERSION}.tar.gz" && \
  tar xf \
    /tmp/hetzner-ddns.tar.gz -C \
    /src --strip-components=1 && \
  rm -f /tmp/hetzner-ddns.tar.gz && \
  GOOS=linux GOARCH="${TARGETARCH}" \
    go build -trimpath -ldflags="-s -w" -o /out/hetzner-ddns ./cmd/hetzner-ddns && \
  cp /src/LICENSE.md /out/LICENSE.md

# runtime stage
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

# set version label
ARG VERSION
USER root

COPY --from=build /out/hetzner-ddns /app/hetzner-ddns
COPY --from=build /out/LICENSE.md /usr/share/licenses/hetzner-ddns/LICENSE.md

RUN \
  echo "**** prepare paths ****" && \
  chown -R root:root /app && \
  chmod -R 0755 /app

ENV HOME=/tmp

# copy local files
USER apps
COPY --chmod=0755 . /

# no ports; no state is stored, the volume is declared for sibling consistency
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
