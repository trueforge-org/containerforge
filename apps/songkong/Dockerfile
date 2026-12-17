FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:2cde93313efbb96fd2db4c101daef5d16a4792ce2cf554dd0e3ad3284477753f

ARG VERSION
ARG TARGETARCH

ENV HOME=/config

USER root

# The vendor publishes no per-arch Linux build, so image-all is amd64 only.
RUN echo "*** Installing SongKong ${VERSION} ***" && \
  mkdir -p /app /tmp/songkong-dl && \
  curl -fsSL -o /tmp/songkong-dl/songkong.tgz \
    "https://www.jthink.net/songkong/downloads/current/songkong-linux-headless-novm.tgz?val=82" && \
  # TODO: verify the archive version against VERSION once the version file is located.
  tar xzf /tmp/songkong-dl/songkong.tgz -C /app --strip-components=1 && \
  echo "*** Recording license pointer ***" && \
  mkdir -p /usr/share/licenses/songkong && \
  find /app -maxdepth 2 -type f \( -iname 'license*' -o -iname 'eula*' -o -iname 'notice*' \) \
    -exec cp {} /usr/share/licenses/songkong/ \; && \
  echo "SongKong is proprietary software. Vendor page: https://www.jthink.net/songkong/" \
    > /usr/share/licenses/songkong/VENDOR-LICENSE-URL.txt && \
  # upstream data path /songkong resolves into the persistent /config volume
  ln -s /config /songkong && \
  chmod -R 755 /app && \
  echo "*** Cleaning Up ***" && \
  rm -rf /tmp/songkong-dl

USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 4567
VOLUME /config
