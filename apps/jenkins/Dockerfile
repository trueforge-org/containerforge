
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:fb251092593e17fc75357e395a07cc61eadb5d584437a63adf20b7f326b87af3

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
