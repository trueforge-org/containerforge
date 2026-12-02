# UNVERIFIED: the golang:1.27 tag and digest must be confirmed (go.mod declares go 1.27.0). Pin the digest before merge.
FROM golang:1.27@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS build

ARG VERSION
ARG REVISION

# UNVERIFIED: the release tag is assumed to be plain "0.6.1" with no "v" prefix
RUN git clone --depth 1 --branch "${VERSION}" https://github.com/home-operations/gatus-sidecar.git /src

WORKDIR /src

RUN go mod download && \
    CGO_ENABLED=0 go build -trimpath \
        -ldflags "-s -w -X main.Version=${VERSION} -X main.Gitsha=${REVISION:-unknown}" \
        -o /out/gatus-sidecar ./cmd/gatus-sidecar

# UNVERIFIED: base digest is taken from the plan (Ubuntu 26.04)
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

USER root

COPY --from=build /out/gatus-sidecar /app/gatus-sidecar
# UNVERIFIED: LICENSE is assumed to be in the repo root
COPY --from=build /src/LICENSE /usr/share/licenses/gatus/LICENSE

RUN chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

CMD ["/start.sh"]
