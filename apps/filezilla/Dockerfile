FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

# set version label
ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config \
  TZ=Etc/UTC

# pin the Ubuntu archive package to the bake VERSION and fail if it drifts
RUN apt-get update && \
  apt-get install -y --no-install-recommends filezilla=${VERSION}-1 xvfb && \
  dpkg -s filezilla | grep -q "^Version: ${VERSION}-" && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN mkdir -p /usr/share/licenses/filezilla && \
  cp /usr/share/doc/filezilla/copyright /usr/share/licenses/filezilla/LICENSE

USER apps
COPY --chmod=0755 . /

VOLUME /config
WORKDIR /config
