
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# The release tarball is a static Go binary. The sha256 is checked against the release's checksums.txt.
RUN echo "*** Installing ddns-route53 ***" && \
  mkdir -p /tmp/ddns /usr/share/licenses/ddns-route53 && \
  cd /tmp/ddns && \
  curl -fsSLO "https://github.com/crazy-max/ddns-route53/releases/download/v${VERSION}/ddns-route53_${VERSION}_linux_${TARGETARCH}.tar.gz" && \
  curl -fsSLO "https://github.com/crazy-max/ddns-route53/releases/download/v${VERSION}/checksums.txt" && \
  grep " \*\?ddns-route53_${VERSION}_linux_${TARGETARCH}.tar.gz\$" checksums.txt | sed 's/ \*/  /' | sha256sum -c - && \
  tar -xzf "ddns-route53_${VERSION}_linux_${TARGETARCH}.tar.gz" && \
  install -m 0755 ddns-route53 /app/ddns-route53 && \
  cp LICENSE /usr/share/licenses/ddns-route53/LICENSE && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/ddns

USER apps
COPY --chmod=0755 . /

VOLUME /config
