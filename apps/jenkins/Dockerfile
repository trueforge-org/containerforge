
FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:33408942deec30ea2f4f5c626cc17c06d370407a876c7fa21b011e7a5df9638c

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
