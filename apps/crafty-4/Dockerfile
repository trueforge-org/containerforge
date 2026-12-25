FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ARG VERSION
USER root

# Java runtime for the Minecraft servers Crafty starts. Only JRE 21 is copied here.
# UNVERIFIED: upstream installs JREs 8, 11, 17, 21 and 25, and which ones are needed is not checked.
COPY --from=ghcr.io/trueforge-org/java21:21.0.8@sha256:74ff0a341a39f9d6bb3addb3da3612850bc0771a5cb22ed52f415b87765d43d5 /opt/java/openjdk /opt/java/openjdk
ENV JAVA_HOME=/opt/java/openjdk \
    PATH=/opt/java/openjdk/bin:${PATH}

# Fetch the tagged source and install the Python requirements into the bundled /app/venv at build time only.
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends git; \
    rm -rf /var/lib/apt/lists/*; \
    git clone --depth 1 --branch "v${VERSION}" https://gitlab.com/crafty-controller/crafty-4.git /tmp/crafty-src; \
    cp -a /tmp/crafty-src /app/crafty; \
    /app/venv/bin/pip install --no-cache-dir -r /app/crafty/requirements.txt; \
    mkdir -p /usr/local/share/crafty-4; \
    mv /app/crafty/app/config /usr/local/share/crafty-4/config_original; \
    mv /usr/local/share/crafty-4/config_original/default.json.example /usr/local/share/crafty-4/config_original/default.json; \
    install -D -m 0644 /app/crafty/LICENSE /usr/share/licenses/crafty-4/LICENSE; \
    rm -rf /app/crafty/.git /tmp/crafty-src

ENV HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 8443 8000
VOLUME /config
HEALTHCHECK CMD ["/healthcheck.sh"]
