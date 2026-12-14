FROM ghcr.io/trueforge-org/python:3.13.13@sha256:d90e00c1ba6abf16c8d68d5e898657109371cd601270e3a3ae5b32782fe1cc15

ARG VERSION

ENV PYTHONDONTWRITEBYTECODE=1

USER root

# runtime packages (apt versions are not tied to VERSION; UNVERIFIED that the 26.04 archive has shntool)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ffmpeg \
      flac \
      shntool \
 && rm -rf /var/lib/apt/lists/*

# download the source archive (v0.6.4 has no release binary; dependencies are vendored under lib/)
RUN mkdir -p /app/headphones \
 && curl -fsSL -o /tmp/headphones.tar.gz \
      "https://github.com/rembo10/headphones/archive/refs/tags/${VERSION}.tar.gz" \
  && tar xzf /tmp/headphones.tar.gz -C /app/headphones --strip-components=1 \
 \
 # license from the archive
 && mkdir -p /usr/share/licenses/headphones \
 && cp /app/headphones/LICENSE /usr/share/licenses/headphones/LICENSE \
 \
 # permissions and cleanup
 && chown -R root:root /app/headphones \
 && chmod -R 755 /app/headphones \
 && rm -rf /tmp/*

# run as 568
USER apps
COPY --chmod=0755 . /

WORKDIR /config
EXPOSE 8181
VOLUME ["/config"]
