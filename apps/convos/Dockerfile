FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

# build variables
ARG VERSION
USER root

# UNVERIFIED: exact apt package list for the upstream Alpine apk packages (build-base, perl-dev, ...)
RUN \
  echo "**** install build packages ****" && \
  apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cpanminus \
    curl \
    libperl-dev \
    libssl-dev \
    perl \
    zlib1g-dev && \
  rm -rf /var/lib/apt/lists/*

# UNVERIFIED: no published checksum for the v8.07 tag tarball; pin the commit 63572e5cc48d821e9fe0d85b84dcea4ec837b466 and record the SHA-256 in the PR
RUN \
  echo "**** fetch convos ${VERSION} ****" && \
  mkdir -p /app && \
  curl -fL "https://github.com/convos-chat/convos/archive/refs/tags/v${VERSION}.tar.gz" \
    | tar -xz -C /app --strip-components=1

# The bundled script/cpanm (App::cpanminus 1.7044) calls CPAN::Meta::Prereqs with a quoted
# version, which Perl 5.40+ rejects. Use the packaged cpanminus (1.7048) installed above instead.
# 'convos install' exits with a stale $! errno (exit 0 + ($? || $!)) even after a successful
# install, so judge success by its final "All dependencies are installed" line instead.
# UNVERIFIED: whether 'convos install' writes into /app or needs PERL_CPANM_HOME
RUN \
  echo "**** install convos dependencies ****" && \
  cd /app && \
  cp /usr/bin/cpanm /app/script/cpanm && \
  CONVOS_DEPENDENCIES=all perl script/convos install --all > /tmp/convos-install.log 2>&1; \
  cat /tmp/convos-install.log && \
  grep -q 'All dependencies are installed' /tmp/convos-install.log && \
  echo "**** license ****" && \
  mkdir -p /usr/share/licenses/convos && \
  cp /app/LICENSE /usr/share/licenses/convos/LICENSE && \
  echo "**** cleanup ****" && \
  rm -rf /root/.cpanm /tmp/* /var/tmp/*

############## runtime stage ##############
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# set version label
ARG VERSION
USER root

# UNVERIFIED: exact runtime perl packages the installed modules need
RUN \
  apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    perl && \
  rm -rf /var/lib/apt/lists/*

# add convos application and its licence
COPY --from=build /app /app
COPY --from=build /usr/share/licenses/convos/ /usr/share/licenses/convos/

# add local files
USER apps
COPY --chmod=0755 . /

ENV CONVOS_HOME=/config \
    CONVOS_NO_ROOT_WARNING=1 \
    MOJO_MODE=production \
    HOME=/config

# ports and volumes
EXPOSE 3000

WORKDIR /app
VOLUME /config
