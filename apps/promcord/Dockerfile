# build stage: compile the shaded jar from source (upstream publishes no release or image)
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
USER root

RUN \
  echo "**** install jdk and maven ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    maven \
    openjdk-17-jdk-headless && \
  echo "**** fetch promcord ****" && \
  mkdir -p /tmp/src && \
  curl -fL -o /tmp/promcord.tar.gz \
    "https://github.com/nimarion/promcord/archive/${VERSION}.tar.gz" && \
  tar xzf /tmp/promcord.tar.gz -C /tmp/src --strip-components=1 && \
  echo "**** build ****" && \
  cd /tmp/src && \
  echo "**** jcenter is gone and JDA 4.2.0_247 was never mirrored: use the JDA repo and the nearest published 4.2.0 build ****" && \
  sed -i \
    -e 's#<id>jcenter</id>#<id>dv8tion</id>#' \
    -e 's#<name>jcenter-bintray</name>#<name>dv8tion</name>#' \
    -e 's#https://jcenter.bintray.com#https://m2.dv8tion.net/releases#' \
    -e 's#<version>4.2.0_247</version>#<version>4.2.0_249</version>#' \
    pom.xml && \
  grep -q '4.2.0_249' pom.xml && \
  mvn -B -DskipTests -Dmaven.repo.local=/tmp/m2 package && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# runtime stage
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:fb251092593e17fc75357e395a07cc61eadb5d584437a63adf20b7f326b87af3

# set version label
ARG VERSION
USER root

COPY --from=build /tmp/src/target/promcord-*-SNAPSHOT-shaded.jar /app/promcord/promcord.jar
RUN chown -R apps:apps /app/promcord && \
  chmod -R 755 /app/promcord

# copy local files
USER apps
COPY --chmod=0755 . /

# volumes (no ports: the bot is a Discord gateway client)
VOLUME /config

WORKDIR /config
