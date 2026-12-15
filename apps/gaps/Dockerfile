
# java17 base as used by apps/nzbhydra2 (a Java 11 jar runs on a Java 17 JVM)
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

ARG VERSION

ENV HOME=/config \
    ENABLE_SSL=false \
    ENABLE_LOGIN=false \
    BASE_URL=""

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends unzip \
 && rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing gaps ${VERSION} ***" && \
  mkdir -p /app/gaps /tmp/gaps /usr/data && \
  curl -fsSL -o /tmp/gaps/GapsAsJar.zip \
    "https://github.com/JasonHHouse/gaps/releases/download/${VERSION}/GapsAsJar-${VERSION#v}.zip" && \
  unzip -q /tmp/gaps/GapsAsJar.zip -d /tmp/gaps && \
  cp "$(find /tmp/gaps -name 'gaps.jar' | head -n1)" /app/gaps/gaps.jar && \
  rm -rf /tmp/gaps && \
  chown -R apps:apps /app /usr/data && chmod -R 755 /app /usr/data

USER apps
COPY --chmod=0755 . /

WORKDIR /config

HEALTHCHECK CMD ["/healthcheck.sh"]

EXPOSE 8484

VOLUME /config
