FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

ARG VERSION
USER root

# UNVERIFIED: openjdk-17-jdk-headless must exist in the 26.04 archive; pin it when checked.
# Build happens here because the java17 base ships only a JRE.
RUN echo "*** Installing build tools ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends git openjdk-17-jdk-headless && \
  rm -rf /var/lib/apt/lists/*

# UNVERIFIED: repo ships a Gradle wrapper; upstream Dockerfile used `gradle build`.
RUN echo "*** Building simply-shorten ${VERSION} ***" && \
  git clone --depth 1 --branch "${VERSION}" https://gitlab.com/draganczukp/simply-shorten /tmp/src && \
  cd /tmp/src && \
  ./gradlew fatJar --no-daemon

FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:33408942deec30ea2f4f5c626cc17c06d370407a876c7fa21b011e7a5df9638c

ARG VERSION
USER root

ENV HOME=/config \
  username="CHANGEME_USER" \
  password="CHANGEME_PASSWORD"

RUN echo "*** Installing simply-shorten ***" && \
  mkdir -p /app /usr/share/licenses/simply-shorten && \
  chown -R apps:apps /app && chmod -R 755 /app

COPY --from=build /tmp/src/build/libs/*.jar /app/application.jar
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/simply-shorten/LICENSE

RUN chown -R apps:apps /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 4567

VOLUME /config
WORKDIR /config
