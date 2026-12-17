
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:2cde93313efbb96fd2db4c101daef5d16a4792ce2cf554dd0e3ad3284477753f

ARG VERSION
USER root

ENV \
  JENKINS_HOME=/config \
  JENKINS_UC=https://updates.jenkins.io \
  HOME=/config

RUN echo "*** Installing Jenkins ***" && \
  mkdir -p /app /usr/share/licenses/jenkins && \
  curl -fsSL -o /app/jenkins.war \
    "https://get.jenkins.io/war/${VERSION}/jenkins.war" && \
  curl -fsSL -o /usr/share/licenses/jenkins/LICENSE.txt \
    "https://raw.githubusercontent.com/jenkinsci/jenkins/master/LICENSE.txt" && \
  chown -R root:root /app && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 8080 50000

VOLUME /config
