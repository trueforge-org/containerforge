# The trueforge ubuntu base ships go and git, so golang: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

ARG VERSION
ARG CHECKSUM
USER root

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN curl -fsSL -o /tmp/src.tar.gz "https://git.mills.io/yarnsocial/yarn/archive/${VERSION}.tar.gz" \
    && echo "${CHECKSUM}  /tmp/src.tar.gz" | sha256sum -c - \
    && mkdir -p /src \
    && tar -xzf /tmp/src.tar.gz -C /src --strip-components 1 \
    && rm -f /tmp/src.tar.gz

WORKDIR /src
RUN apt-get update && \
  apt-get install -y --no-install-recommends make && \
  rm -rf /var/lib/apt/lists/*
RUN make deps \
    && make server VERSION="${VERSION}" COMMIT=HEAD

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

COPY --from=build --chmod=0755 /src/yarnd /app/yarnd

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config

CMD ["/start.sh"]
