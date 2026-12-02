# build stage: compile the shaded jar from source (upstream publishes no release or image)
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

ARG VERSION
USER root

# UNVERIFIED: openjdk-17-jdk-headless and maven package names on ubuntu 26.04 (check with apt-cache policy).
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
  mvn -B -DskipTests -Dmaven.repo.local=/tmp/m2 package && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# runtime stage
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

# set version label
ARG VERSION
USER root

COPY --from=build /tmp/src/target/promcord-*-SNAPSHOT-shaded.jar /app/promcord/promcord.jar
COPY --from=build /tmp/src/LICENSE /usr/share/licenses/promcord/LICENSE
RUN chown -R apps:apps /app/promcord && \
  chmod -R 755 /app/promcord

# copy local files
USER apps
COPY --chmod=0755 . /

# volumes (no ports: the bot is a Discord gateway client)
VOLUME /config

WORKDIR /config
