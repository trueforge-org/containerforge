# build stage: compile the shaded jar from source (upstream publishes no release or image)
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692 AS build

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
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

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
