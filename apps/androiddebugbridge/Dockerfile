
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION
USER root

ENV HOME=/config \
    ADB_BIN=/usr/bin/adb \
    YQ_BIN=/usr/local/bin/yq \
    ANDROID_USER_HOME=/config/.android

# adb is not pinned: VERSION is the wrapper script's tag, not the adb version. Say so in the PR.
# yq is already in the ubuntu base at /usr/local/bin/yq, so it is not downloaded again.
RUN echo "*** Installing adb ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends adb && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Installing androidtv-connect ***" && \
  mkdir -p /app /usr/share/licenses/androiddebugbridge && \
  curl -fsSL -o /app/androidtv-connect.sh \
    "https://raw.githubusercontent.com/BLBurgess/adb-hass-androidtv/v${VERSION#v}/files/androidtv-connect.sh" && \
  chmod 0755 /app/androidtv-connect.sh && \
  curl -fsSL -o /usr/share/licenses/androiddebugbridge/LICENSE \
    "https://raw.githubusercontent.com/BLBurgess/adb-hass-androidtv/v${VERSION#v}/LICENSE" && \
  ln -s /config /opt/androidtv-connect && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 5037

WORKDIR /config

VOLUME /config
