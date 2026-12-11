FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

ARG VERSION
ARG REVISION
USER root

# The trueforge ubuntu base ships go and git, so the golang: image is not needed.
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
