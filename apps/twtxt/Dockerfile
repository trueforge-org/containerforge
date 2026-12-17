# The trueforge ubuntu base ships go and git, so golang: is not needed.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7 AS build

ARG VERSION
ARG CHECKSUM
USER root

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN curl -fsSL -o /tmp/src.tar.gz "https://git.mills.io/yarnsocial/yarn/archive/${VERSION}.tar.gz" \
    && mkdir -p /src \
    && tar -xzf /tmp/src.tar.gz -C /src --strip-components 1 \
    && rm -f /tmp/src.tar.gz

WORKDIR /src
RUN apt-get update && \
  apt-get install -y --no-install-recommends make && \
  rm -rf /var/lib/apt/lists/*
RUN make deps \
    && make server VERSION="${VERSION}" COMMIT=HEAD

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:c203eb4936fc9b9305906e23eb832cac9d78d6e8c944c44d35f857dd7aca4aa7

COPY --from=build --chmod=0755 /src/yarnd /app/yarnd

USER apps
COPY --chmod=0755 . /

EXPOSE 8000

VOLUME /config

CMD ["/start.sh"]
