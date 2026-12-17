FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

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
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

USER root

COPY --from=build /out/gatus-sidecar /app/gatus-sidecar
# UNVERIFIED: LICENSE is assumed to be in the repo root
COPY --from=build /src/LICENSE /usr/share/licenses/gatus/LICENSE

RUN chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

CMD ["/start.sh"]
