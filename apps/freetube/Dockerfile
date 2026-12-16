FROM ghcr.io/trueforge-org/kasmvnc:1.5.2@sha256:1231d42b0d4185c21547af4294425a36d62c0be0112adc193c82b0a3eb38a79a

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# title
ENV TITLE=FreeTube

RUN \
    echo "**** add icon ****" && \
    curl -o /kclient/public/icon.png https://raw.githubusercontent.com/linuxserver/docker-templates/master/linuxserver.io/img/freetube-logo.png && \
    echo "**** install packages ****" && \
    URL=$(curl -sL "https://api.github.com/repos/FreeTubeApp/FreeTube/releases/${VERSION}" \
        | jq -r --arg arch "${TARGETARCH}.deb" '.assets[] | select(.name | endswith($arch)) | .browser_download_url') && \
    curl -o /tmp/freetube.deb -L "${URL}" && \
    apt-get update && \
    apt-get install -y --no-install-recommends /tmp/freetube.deb && \
    echo "**** cleanup ****" && \
    apt-get autoclean && \
    rm -rf /config/.cache /var/lib/apt/lists/* /var/tmp/* /tmp/*

# keep the kasmvnc base start script under a new name so our start.sh can chain to it (needs root)
RUN mv /start.sh /usr/local/bin/kasmvnc-start.sh

# add local files (root/ defaults land at /, then app context)
USER apps
COPY --chmod=0755 ./root/ /
COPY --chmod=0755 . /


# ports and volumes
EXPOSE 3000 3001

VOLUME /config

WORKDIR /config
