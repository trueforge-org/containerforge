# Source stage: upstream publishes no release assets, the application only exists inside its image.
# The source image is amd64 only, so pin the platform to keep arm64 builds working.
# The jar and UI live in /usr/feedless of the source image (app.jar, public/).
# ARG must come before the first FROM so the source stage can use it.
ARG SOURCE_PLATFORM=linux/amd64

# renovate: datasource=docker depName=damoeb/rss-proxy versioning=semver
FROM --platform=$SOURCE_PLATFORM docker.io/damoeb/rss-proxy:2.1.1@sha256:c51cf8bf000822ee73de3d7e02b961f0aa34c18270bdb7f7af081a78df6bf0da AS source

FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:efdc903d9ce0436b6207bc5a4e732d24a27231851975c999770fd8709a8316b8

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TZ=Etc/UTC \
  JAVA_TOOL_OPTIONS="-Xmx256M"

# copy the jar and the static UI from the source stage
COPY --from=source --chown=568:568 /usr/feedless/app.jar /app/rss-proxy.jar
COPY --from=source --chown=568:568 /usr/feedless/public /app/public

RUN \
  echo "**** fix permissions ****" && \
  chown -R apps:apps /app && \
  chmod -R a+rX /app && \
  echo "**** cleanup ****" && \
  rm -rf /tmp/* /var/lib/apt/lists/*

# copy local files
USER apps
COPY --chmod=0755 . /

# ports and volumes
EXPOSE 8080
VOLUME /config
WORKDIR /config
