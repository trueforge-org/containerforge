
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  BOLT_PATH=/config/chronograf-v1.db

# The vendor deb is verified against the InfluxData signing key before extraction.
RUN echo "*** Installing Chronograf ${VERSION} ***" && \
  mkdir -p /tmp/chronograf && \
  cd /tmp/chronograf && \
  curl -fsSLO "https://dl.influxdata.com/chronograf/releases/chronograf_${VERSION}_${TARGETARCH}.deb" && \
  curl -fsSLO "https://dl.influxdata.com/chronograf/releases/chronograf_${VERSION}_${TARGETARCH}.deb.asc" && \
  export GNUPGHOME="$(mktemp -d)" && \
  (gpg --batch --keyserver hkps://keyserver.ubuntu.com --recv-keys 24C975CBA61A024EE1B631787C3D57159FC2F927 || \
    gpg --batch --keyserver hkps://keys.openpgp.org --recv-keys 24C975CBA61A024EE1B631787C3D57159FC2F927) && \
  gpg --batch --verify "chronograf_${VERSION}_${TARGETARCH}.deb.asc" "chronograf_${VERSION}_${TARGETARCH}.deb" && \
  dpkg-deb -x "chronograf_${VERSION}_${TARGETARCH}.deb" /tmp/chronograf/root && \
  install -D -m 0755 /tmp/chronograf/root/usr/bin/chronograf /app/chronograf && \
  mkdir -p /usr/share/chronograf && \
  cp -a /tmp/chronograf/root/usr/share/chronograf/. /usr/share/chronograf/ && \
  chown -R apps:apps /app && \
  chmod -R 755 /app && \
  rm -rf /tmp/chronograf "$GNUPGHOME"

USER apps
COPY --chmod=0755 . /

EXPOSE 8888

VOLUME /config
