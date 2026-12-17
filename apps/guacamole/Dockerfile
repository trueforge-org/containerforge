FROM ghcr.io/trueforge-org/java21:21.0.8@sha256:5651f46cebe5a42ff069da176dd7ab50f6b050169493fe06ebc1be2fe81cd15e

# set version label
ARG VERSION
ARG TOMCAT_VERSION
USER root

# GUACAMOLE_HOME is persistent under /config. Tomcat runs from /tmp so /app stays read-only.
ENV \
  BAN_ENABLED=true \
  ENABLE_FILE_ENVIRONMENT_PROPERTIES=true \
  GUACAMOLE_HOME=/config/guacamole \
  CATALINA_HOME=/usr/local/tomcat \
  CATALINA_BASE=/tmp/tomcat \
  CATALINA_TMPDIR=/tmp

# Tomcat comes from the upstream tarball. Tomcat 11 only runs Jakarta EE webapps, so the javax
# guacamole war and extension are converted at build time with Tomcat's bundled migration tool.
RUN \
  echo "**** install tomcat ${TOMCAT_VERSION} ****" && \
  curl -fL -o \
    /tmp/tomcat.tar.gz \
    "https://dlcdn.apache.org/tomcat/tomcat-11/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" && \
  mkdir -p /usr/local/tomcat && \
  tar -xzf /tmp/tomcat.tar.gz -C /usr/local/tomcat --strip-components=1 && \
  chmod -R a+rX /usr/local/tomcat && \
  rm -f /tmp/tomcat.tar.gz && \
  echo "**** install guacamole ${VERSION} ****" && \
  mkdir -p /app/guacamole /usr/share/licenses/guacamole && \
  curl -fL -o \
    /tmp/guacamole.war \
    "https://dlcdn.apache.org/guacamole/${VERSION}/binary/guacamole-${VERSION}.war" && \
  java -jar /usr/local/tomcat/lib/jakartaee-migration-*-shaded.jar \
    /tmp/guacamole.war /app/guacamole/guacamole.war && \
  curl -fL -o \
    /usr/share/licenses/guacamole/LICENSE \
    "https://raw.githubusercontent.com/apache/guacamole-client/${VERSION}/LICENSE" && \
  echo "**** install guacamole extensions ****" && \
  mkdir -p /app/guacamole/lib /app/guacamole/extensions && \
  curl -fL -o \
    /tmp/auth-jdbc.tar.gz \
    "https://dlcdn.apache.org/guacamole/${VERSION}/binary/guacamole-auth-jdbc-${VERSION}.tar.gz" && \
  tar -xzf /tmp/auth-jdbc.tar.gz -C /tmp --strip-components=1 && \
  java -jar /usr/local/tomcat/lib/jakartaee-migration-*-shaded.jar \
    /tmp/postgresql/guacamole-auth-jdbc-postgresql-${VERSION}.jar \
    /app/guacamole/extensions/guacamole-auth-jdbc-postgresql.jar && \
  curl -fL -o \
    /app/guacamole/lib/postgresql.jar \
    "https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.2/postgresql-42.7.2.jar" && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

HEALTHCHECK --start-period=60s --timeout=10s --interval=5s --retries=6 CMD ["/healthcheck.sh"]

EXPOSE 8080

VOLUME /config
