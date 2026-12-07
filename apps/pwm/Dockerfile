FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:efdc903d9ce0436b6207bc5a4e732d24a27231851975c999770fd8709a8316b8

# set version label
ARG VERSION
# Tomcat 9 release and its SHA-512 are set in docker-bake.hcl (checked against archive.apache.org).
ARG TOMCAT_VERSION
ARG TOMCAT_SHA512
USER root

RUN \
  echo "**** fetch pwm ****" && \
  mkdir -p /app/tomcat /tmp/pwm && \
  tag="$(printf '%s' "${VERSION}" | tr '.' '_')" && \
  curl -fL -o /tmp/pwm/pwm.war \
    "https://github.com/pwm-project/pwm/releases/download/v${tag}/pwm-${VERSION}.war" && \
  # UNVERIFIED: upstream publishes no checksum for the WAR. Record its SHA-256 at first build (plan section 10).
  echo "**** fetch and verify tomcat ****" && \
  curl -fL -o /tmp/pwm/tomcat.tar.gz \
    "https://archive.apache.org/dist/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" && \
  echo "${TOMCAT_SHA512}  /tmp/pwm/tomcat.tar.gz" | sha512sum -c - && \
  tar xzf /tmp/pwm/tomcat.tar.gz -C /app/tomcat --strip-components=1 && \
  echo "**** deploy pwm at / ****" && \
  # Deployed as ROOT (context /) instead of pwm, matching upstream's ROOT/server.xml edit. The chart's path is /, so no context change.
  rm -rf /app/tomcat/webapps/* && \
  mkdir -p /app/tomcat/webapps/ROOT && \
  unzip -q /tmp/pwm/pwm.war -d /app/tomcat/webapps/ROOT && \
  echo "**** move tomcat writable dirs to /tmp ****" && \
  rm -rf /app/tomcat/logs /app/tomcat/work /app/tomcat/temp && \
  mkdir -p /app/tomcat/conf/Catalina/localhost && \
  ln -s /tmp/tomcat/logs /app/tomcat/logs && \
  ln -s /tmp/tomcat/work /app/tomcat/work && \
  ln -s /tmp/tomcat/temp /app/tomcat/temp && \
  chown -R apps:apps /app/tomcat && \
  chmod -R 755 /app/tomcat && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/* && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

# Tomcat and PWM paths; PWM configuration is persisted under /config.
ENV CATALINA_HOME=/app/tomcat \
    CATALINA_TMPDIR=/tmp \
    PWM_HOME=/app/tomcat/webapps/ROOT \
    PWM_APPLICATIONPATH=/config/pwm \
    JAVA_OPTS="-Djava.io.tmpdir=/tmp"

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8080
VOLUME /config

WORKDIR /config
