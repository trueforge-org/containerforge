FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

# set version label
ARG VERSION
ARG PACKAGE_VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
  TZ=Etc/UTC

# pin the Ubuntu archive package to PACKAGE_VERSION and fail if VERSION does not match it
RUN apt-get update && \
  apt-get install -y --no-install-recommends "filezilla=${PACKAGE_VERSION}" xvfb && \
  dpkg -s filezilla | grep -q "^Version: ${VERSION}-" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN mkdir -p /usr/share/licenses/filezilla && \
  cp /usr/share/doc/filezilla/copyright /usr/share/licenses/filezilla/LICENSE

USER apps
COPY --chmod=0755 . /

VOLUME /config
WORKDIR /config
