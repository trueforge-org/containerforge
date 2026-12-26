FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS build

ARG VERSION
USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Since version 33 draw.io runs on workerd with its own server, instead of Tomcat with a war file.
RUN \
  echo "**** download draw.io ${VERSION} ****" && \
  mkdir -p /src /out/app/drawio/server /out/usr/local/bin /out/usr/share/licenses/drawio && \
  curl -fsSL "https://github.com/jgraph/drawio/archive/refs/tags/v${VERSION}.tar.gz" | \
    tar xz -C /src --strip-components=1 && \
  rm -rf /src/src/main/webapp/WEB-INF /src/src/main/webapp/META-INF && \
  mv /src/src/main/webapp /out/app/drawio/webapp && \
  mv /src/src/main/server/selfhost /src/src/main/server/workers /out/app/drawio/server/ && \
  mv /src/LICENSE /out/usr/share/licenses/drawio/drawio-LICENSE && \
  sed -i 's#/usr/local/tomcat/webapps/draw"#/app/drawio/webapp"#' /out/app/drawio/server/selfhost/config.capnp && \
  grep -q '"/app/drawio/webapp"' /out/app/drawio/server/selfhost/config.capnp && \
  echo "**** install workerd, in the version that draw.io pins ****" && \
  mkdir -p /tmp/workerd && \
  cd /tmp/workerd && \
  cp /out/app/drawio/server/selfhost/package*.json . && \
  npm_config_cache=/tmp/npm npm ci --ignore-scripts --no-audit --no-fund && \
  cp "$(node -p "require('workerd').default")" /out/usr/local/bin/workerd && \
  /out/usr/local/bin/workerd --version && \
  chmod -R u=rwX,go=rX /out && \
  chmod 0755 /out/usr/local/bin/workerd /out/app/drawio/server/selfhost/entrypoint.sh

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

USER root

COPY --from=build /out/ /

ENV HOME=/config \
  TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config

WORKDIR /config
