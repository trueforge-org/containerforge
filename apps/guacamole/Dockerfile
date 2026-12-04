FROM ghcr.io/trueforge-org/java21:21.0.8@sha256:5651f46cebe5a42ff069da176dd7ab50f6b050169493fe06ebc1be2fe81cd15e

# set version label
ARG VERSION
ARG GUACAMOLE_SHA256
ARG TOMCAT_VERSION
ARG TOMCAT_SHA512
USER root

# GUACAMOLE_HOME is persistent under /config. Tomcat runs from /tmp so /app stays read-only.
ENV \
  BAN_ENABLED=true \
  ENABLE_FILE_ENVIRONMENT_PROPERTIES=true \
  GUACAMOLE_HOME=/config/guacamole \
  CATALINA_HOME=/usr/local/tomcat \
  CATALINA_BASE=/tmp/tomcat \
  CATALINA_TMPDIR=/tmp

# Tomcat 9 comes from the upstream tarball: the ubuntu 26.04 archive only ships tomcat10 and tomcat11.
RUN \
  echo "**** install tomcat ${TOMCAT_VERSION} ****" && \
  curl -fL -o \
    /tmp/tomcat.tar.gz \
    "https://dlcdn.apache.org/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" && \
  echo "${TOMCAT_SHA512}  /tmp/tomcat.tar.gz" | sha512sum -c - && \
  mkdir -p /usr/local/tomcat && \
  tar -xzf /tmp/tomcat.tar.gz -C /usr/local/tomcat --strip-components=1 && \
  chmod -R a+rX /usr/local/tomcat && \
  rm -f /tmp/tomcat.tar.gz && \
  echo "**** install guacamole ${VERSION} ****" && \
  mkdir -p /app/guacamole /usr/share/licenses/guacamole && \
  curl -fL -o \
    /tmp/guacamole.war \
    "https://dlcdn.apache.org/guacamole/${VERSION}/binary/guacamole-${VERSION}.war" && \
  echo "${GUACAMOLE_SHA256}  /tmp/guacamole.war" | sha256sum -c - && \
  mv /tmp/guacamole.war /app/guacamole/guacamole.war && \
  curl -fL -o \
    /usr/share/licenses/guacamole/LICENSE \
    "https://raw.githubusercontent.com/apache/guacamole-client/${VERSION}/LICENSE" && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/*

# TODO: the PostgreSQL JDBC driver (42.7.2, upstream bundles it) and the guacamole-auth-jdbc-postgresql extension are not added. Their download URLs are not in the facts yet.

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
