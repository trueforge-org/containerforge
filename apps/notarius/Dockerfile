FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:33408942deec30ea2f4f5c626cc17c06d370407a876c7fa21b011e7a5df9638c

# set version label
ARG VERSION
ARG TOMCAT_VERSION
ARG TARGETARCH
USER root

ENV CATALINA_HOME=/app/tomcat \
    CATALINA_TMPDIR=/tmp

RUN \
  echo "**** install tomcat ****" && \
  mkdir -p /app/tomcat && \
  curl -fL -o \
    /tmp/tomcat.tar.gz \
    "https://archive.apache.org/dist/tomcat/tomcat-11/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" && \
  curl -fL -o \
    /tmp/tomcat.tar.gz.sha512 \
    "https://archive.apache.org/dist/tomcat/tomcat-11/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz.sha512" && \
  echo "$(cut -d' ' -f1 /tmp/tomcat.tar.gz.sha512)  /tmp/tomcat.tar.gz" | sha512sum -c - && \
  tar xzf \
    /tmp/tomcat.tar.gz -C \
    /app/tomcat --strip-components=1 && \
  echo "**** install licenses ****" && \
  mkdir -p /usr/share/licenses/tomcat /usr/share/licenses/notarius && \
  cp /app/tomcat/LICENSE /usr/share/licenses/tomcat/LICENSE && \
  echo "**** clean tomcat defaults ****" && \
  rm -rf \
    /app/tomcat/webapps/* \
    /app/tomcat/logs \
    /app/tomcat/temp \
    /app/tomcat/work && \
  echo "**** install notarius ****" && \
  mkdir -p /app/notarius && \
  curl -fL -o \
    /tmp/ROOT.war \
    "https://github.com/agusalex/Notarius/releases/download/${VERSION}/ROOT.war" && \
  echo "**** convert javax war to jakarta for tomcat 11 ****" && \
  java -jar /app/tomcat/lib/jakartaee-migration-*-shaded.jar \
    /tmp/ROOT.war /app/notarius/ROOT.war && \
  # UNVERIFIED: LICENSE file name and presence at the release tag
  curl -fL -o \
    /usr/share/licenses/notarius/LICENSE \
    "https://raw.githubusercontent.com/agusalex/Notarius/${VERSION}/LICENSE" && \
  chmod -R 755 /app && \
  echo "**** cleanup ****" && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# add local files
USER apps
COPY --chmod=0755 . /

HEALTHCHECK --start-period=60s --timeout=10s --interval=5s --retries=6 CMD ["/healthcheck.sh"]

# ports and volumes
EXPOSE 8080
VOLUME /config
