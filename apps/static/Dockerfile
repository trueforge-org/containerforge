FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS buildstage

ARG VERSION

ENV GOCACHE=/tmp/go-cache \
    GOPATH=/tmp/go

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      golang-go git ca-certificates \
 && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch "${VERSION}" https://git.mills.io/prologic/static.git /tmp/static \
 && mkdir -p /app/static \
 && cd /tmp/static \
 && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /app/static/static . \
 && rm -rf /tmp/static

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

USER root

COPY --from=buildstage /app/static/ /app/static/
RUN chmod 0755 /app/static/static

# run as 568
USER apps
COPY --chmod=0755 . /

EXPOSE 8000
WORKDIR /config
VOLUME ["/config"]
CMD ["/start.sh"]
