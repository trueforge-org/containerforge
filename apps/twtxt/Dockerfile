FROM golang:1.27@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS build

ARG VERSION
ARG CHECKSUM

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN curl -fsSL -o /tmp/src.tar.gz "https://git.mills.io/yarnsocial/yarn/archive/${VERSION}.tar.gz" \
    && echo "${CHECKSUM}  /tmp/src.tar.gz" | sha256sum -c - \
    && mkdir -p /src \
    && tar -xzf /tmp/src.tar.gz -C /src --strip-components 1 \
    && rm -f /tmp/src.tar.gz

WORKDIR /src
RUN make deps \
    && make server VERSION="${VERSION}" COMMIT=HEAD

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

COPY --from=build --chmod=0755 /src/yarnd /app/yarnd

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config

CMD ["/start.sh"]
