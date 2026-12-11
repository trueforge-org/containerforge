FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:afb2fb56a8057f19a39b184f6b30cbe123d03735b1acbb5a3307b27d1d75d12a

# set version label
ARG VERSION
ARG TARGETARCH
USER root

# UNVERIFIED: pin the apt goaccess version after checking `apt-cache policy goaccess` against VERSION (v1.12)
RUN \
  echo "**** install goaccess ****" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    goaccess && \
  echo "**** cleanup ****" && \
  apt-get clean && \
  rm -rf \
    /tmp/* \
    /var/lib/apt/lists/*

# UNVERIFIED: the Debian/Ubuntu copyright file is expected to carry the MIT text
RUN \
  install -d /usr/share/licenses/goaccess && \
  cp /usr/share/doc/goaccess/copyright /usr/share/licenses/goaccess/LICENSE && \
  install -d -o apps -g apps /config

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 7889
VOLUME /config

WORKDIR /config

CMD ["/start.sh"]
