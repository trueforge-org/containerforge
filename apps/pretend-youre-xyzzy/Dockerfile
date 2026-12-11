
# Build stage: compile the WAR from the upstream source at a pinned commit.
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a AS build

# git commit SHA of ajanata/PretendYoureXyzzy (archived upstream, no releases)
ARG VERSION
ARG MAVEN_VERSION=3.9.6

USER root

# The java17 base ships only a JRE (no javac), so install a JDK for the compile step
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates ca-certificates-java openjdk-17-jdk-headless \
 && rm -rf /var/lib/apt/lists/*

USER apps

RUN mkdir -p /tmp/maven /tmp/src \
 # Maven, verified against the SHA-512 published by Apache
 && curl -fsSL -o /tmp/maven.tgz \
      "https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz" \
 && curl -fsSL -o /tmp/maven.tgz.sha512 \
      "https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz.sha512" \
 && echo "$(awk '{print $1}' /tmp/maven.tgz.sha512)  /tmp/maven.tgz" | sha512sum -c - \
 && tar -xzf /tmp/maven.tgz -C /tmp/maven --strip-components=1 \
 \
 # upstream source at the pinned commit
 && curl -fsSL -o /tmp/src.tgz "https://github.com/ajanata/PretendYoureXyzzy/archive/${VERSION}.tar.gz" \
 && tar -xzf /tmp/src.tgz -C /tmp/src --strip-components=1 \
 && rm -f /tmp/maven.tgz /tmp/maven.tgz.sha512 /tmp/src.tgz

WORKDIR /tmp/src

# same flags as the upstream packaging image's builder stage
RUN cp build.properties.example build.properties \
 && export JAVA_HOME="/usr/lib/jvm/java-17-openjdk-$(dpkg --print-architecture)" \
 && HOME=/tmp PATH="/tmp/maven/bin:${JAVA_HOME}/bin:${PATH}" MAVEN_OPTS="--add-opens java.base/java.util=ALL-UNNAMED --add-opens java.base/java.lang.reflect=ALL-UNNAMED --add-opens java.base/java.text=ALL-UNNAMED --add-opens java.desktop/java.awt.font=ALL-UNNAMED" mvn -B compile war:war \
      -Dhttps.protocols=TLSv1.2 \
      -Dmaven.buildNumber.doCheck=false \
      -Dmaven.buildNumber.doUpdate=false

# Runtime stage
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

# Tomcat 9.0 is the last line on the javax.servlet API that this WAR is compiled against (Tomcat 10 uses jakarta and fails to start the filters)
ARG TOMCAT_VERSION=9.0.86

USER root

RUN mkdir -p /app/tomcat /app/war /tmp/tomcat-dl \
 # Tomcat, verified against the SHA-512 published by Apache
 && curl -fsSL -o /tmp/tomcat-dl/tomcat.tgz \
      "https://archive.apache.org/dist/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz" \
 && curl -fsSL -o /tmp/tomcat-dl/tomcat.tgz.sha512 \
      "https://archive.apache.org/dist/tomcat/tomcat-9/v${TOMCAT_VERSION}/bin/apache-tomcat-${TOMCAT_VERSION}.tar.gz.sha512" \
 && echo "$(awk '{print $1}' /tmp/tomcat-dl/tomcat.tgz.sha512)  /tmp/tomcat-dl/tomcat.tgz" | sha512sum -c - \
 && tar -xzf /tmp/tomcat-dl/tomcat.tgz -C /app/tomcat --strip-components=1 \
 # only ROOT is deployed; drop the bundled sample apps
 && rm -rf /app/tomcat/webapps/* \
 && rm -rf /tmp/tomcat-dl \
 && chown -R root:root /app \
 && chmod -R 755 /app

COPY --from=build /tmp/src/target/ZY.war /app/war/ROOT.war


# run as 568
USER apps
COPY --chmod=0755 . /

WORKDIR /config
VOLUME ["/config"]

EXPOSE 8080/tcp
