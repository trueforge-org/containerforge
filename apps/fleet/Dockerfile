FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:fb251092593e17fc75357e395a07cc61eadb5d584437a63adf20b7f326b87af3

ARG VERSION

ENV fleet_database_driver="org.mariadb.jdbc.Driver" \
    fleet_app_port=8080 \
    fleet_admin_authentication_type=DATABASE

USER root

# UNVERIFIED: the LICENSE file may not exist at the 2.3.3 tag.
RUN mkdir -p /app/fleet /usr/share/licenses/fleet \
 && curl -fsSL -o /app/fleet/fleet.jar \
      "https://github.com/linuxserver/fleet/releases/download/${VERSION}/fleet-${VERSION}.jar" \
 && curl -fsSL -o /usr/share/licenses/fleet/LICENSE \
      "https://raw.githubusercontent.com/linuxserver/fleet/${VERSION}/LICENSE" \
 && chown -R root:root /app/fleet /usr/share/licenses/fleet \
 && chmod -R 755 /app/fleet /usr/share/licenses/fleet \
 && rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 8080
VOLUME /config
