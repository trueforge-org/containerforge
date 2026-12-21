# Build stage: fetch and verify Tomcat, the XWiki WAR, the PostgreSQL JDBC driver and LibreOffice.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9 AS build

ARG VERSION
ARG TARGETARCH
USER root

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends ca-certificates curl unzip; \
    rm -rf /var/lib/apt/lists/*; \
    mkdir -p /tmp/dl /tmp/libreoffice /usr/local/tomcat

RUN set -eux; \
    curl -fSL --retry 5 -o /tmp/dl/tomcat.tar.gz \
        https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.62/bin/apache-tomcat-10.1.62.tar.gz; \
    tar -xzf /tmp/dl/tomcat.tar.gz -C /usr/local/tomcat --strip-components=1; \
    rm -rf /usr/local/tomcat/webapps/* /tmp/dl/tomcat.tar.gz; \
    chmod -R a+rX /usr/local/tomcat

# XWiki WAR (pinned to 18.9.0) and the PostgreSQL JDBC driver.
# The unpacked WAR is kept as a template in webapps-src and copied to /tmp by start.sh on each start.
RUN set -eux; \
    curl -fSL --retry 5 -o /tmp/dl/xwiki.war \
        "https://maven.xwiki.org/releases/org/xwiki/platform/xwiki-platform-distribution-war/${VERSION}/xwiki-platform-distribution-war-${VERSION}.war"; \
    mkdir -p /usr/local/tomcat/webapps-src/ROOT; \
    unzip -q /tmp/dl/xwiki.war -d /usr/local/tomcat/webapps-src/ROOT; \
    rm -f /tmp/dl/xwiki.war; \
    curl -fSL --retry 5 -o /usr/local/tomcat/webapps-src/ROOT/WEB-INF/lib/postgresql-42.7.14.jar \
        https://repo1.maven.org/maven2/org/postgresql/postgresql/42.7.14/postgresql-42.7.14.jar

# LGPL-2.1 license text. UNVERIFIED: pinned to master, not to a commit.
RUN set -eux; \
    curl -fSL --retry 5 -o /tmp/dl/LICENSE \
        https://raw.githubusercontent.com/xwiki/xwiki-docker/master/LICENSE

# LibreOffice 26.2.7 deb bundle for document conversion, selected by architecture.
RUN set -eux; \
    case "${TARGETARCH}" in \
        amd64) \
            LO_URL="https://download.documentfoundation.org/libreoffice/stable/26.2.7/deb/x86_64/LibreOffice_26.2.7_Linux_x86-64_deb.tar.gz" ;; \
        arm64) \
            LO_URL="https://download.documentfoundation.org/libreoffice/stable/26.2.7/deb/aarch64/LibreOffice_26.2.7_Linux_aarch64_deb.tar.gz" ;; \
        *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fSL --retry 5 -o /tmp/dl/libreoffice.tar.gz "${LO_URL}"; \
    tar -xzf /tmp/dl/libreoffice.tar.gz -C /tmp/libreoffice; \
    rm -f /tmp/dl/libreoffice.tar.gz

# Final stage: JRE 25 base, as upstream runs on tomcat:10-jre25.
FROM ghcr.io/trueforge-org/java25:25.0.1@sha256:6e77c5812e299df998a2c65e47fd0c031acd3f500c4c121a071fb6fea3ea3d51

ENV CATALINA_HOME=/usr/local/tomcat \
    CATALINA_TMPDIR=/tmp/xwiki-tmp \
    HOME=/config

USER root

COPY --from=build /usr/local/tomcat /usr/local/tomcat
COPY --from=build /tmp/libreoffice /tmp/libreoffice
COPY --from=build /tmp/dl/LICENSE /usr/share/licenses/xwiki/LICENSE

# UNVERIFIED: package names are from the upstream Dockerfile. If dpkg reports missing
# dependencies for the LibreOffice debs, resolve them with apt-get before retrying.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        curl \
        libcairo2 \
        libcups2 \
        libdbus-glib-1-2 \
        libnss3 \
        libsm6 \
        libx11-xcb1 \
        libxi6 \
        libxinerama1 \
        libxml2-16 \
        libxslt1.1 \
        libxtst6 \
        procps \
        unzip; \
    find /tmp/libreoffice -name '*.deb' -print0 | xargs -0 dpkg -i; \
    ln -fns /opt/libreoffice26.2 /opt/libreoffice; \
    test -x /opt/libreoffice/program/soffice; \
    rm -rf /tmp/libreoffice /var/lib/apt/lists/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080
VOLUME /config
