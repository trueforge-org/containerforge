FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

# build variables
ARG VERSION
ARG TARGETOS
ARG TARGETARCH
USER root

# The trueforge ubuntu base ships go and git, so golang: is not needed.
RUN \
  echo "**** fetch source code ****" && \
  mkdir -p /tmp/src /tmp/out && \
  curl -fL -o /tmp/generic-device-plugin-src.tar.gz \
    "https://github.com/squat/generic-device-plugin/archive/refs/tags/${VERSION}.tar.gz" && \
  tar xzf /tmp/generic-device-plugin-src.tar.gz -C /tmp/src --strip-components=1

RUN \
  echo "**** compile generic-device-plugin ****" && \
  cd /tmp/src && \
  CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
  GOCACHE=/tmp/gocache GOPATH=/tmp/gopath \
  go build -trimpath \
    -ldflags "-s -w -X github.com/squat/generic-device-plugin/version.Version=${VERSION}" \
    -o /tmp/out/generic-device-plugin .

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
USER root

# add generic-device-plugin
COPY --from=build /tmp/out/generic-device-plugin /app/generic-device-plugin/generic-device-plugin
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/generic-device-plugin/LICENSE

RUN \
  echo "**** set permissions ****" && \
  chown -R apps:apps /app/generic-device-plugin && \
  chmod -R 755 /app/generic-device-plugin

# add local files
USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME /config
