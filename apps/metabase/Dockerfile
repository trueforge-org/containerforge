FROM ghcr.io/trueforge-org/java25:25.0.1@sha256:e02c02aba0089de05f9edda42f47f6c082aa46a0f3c25bd8b5e743034048a021

# set version label
ARG VERSION
USER root

# environment settings (as upstream bin/docker/Dockerfile)
ENV FC_LANG="en-US" \
  LC_CTYPE="en_US.UTF-8"

RUN \
  echo "**** install metabase ****" && \
  mkdir -p /app /usr/share/licenses/metabase && \
  curl -fL -o /app/metabase.jar \
    "https://downloads.metabase.com/v${VERSION}/metabase.jar" && \
  curl -fL -o /usr/share/licenses/metabase/LICENSE-AGPL.txt \
    "https://raw.githubusercontent.com/metabase/metabase/v${VERSION}/LICENSE-AGPL.txt" && \
  echo "**** link plugins dir to persistent storage ****" && \
  ln -sfn /config/plugins /plugins && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/*

# add local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 3000
VOLUME /config
WORKDIR /config
