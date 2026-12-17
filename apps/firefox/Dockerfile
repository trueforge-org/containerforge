FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH

ENV TITLE=Firefox \
    HOME=/config \
    XDG_CACHE_HOME=/tmp/.cache \
    MOZ_CRASHREPORTER_DISABLE=1 \
    MOZ_DISABLE_AUTO_SAFE_MODE=1

USER root

# Install the Mozilla tarball for the target arch, checked against the SHA512SUMS of the release.
RUN set -eux; \
    mkdir -p /app; \
    case "${TARGETARCH}" in \
      amd64) MOZ_ARCH=linux-x86_64; MOZ_SHA512=4b83d5313082dbf9b9c16a961487ff3299d7da85a5b47a728cd88198aecb6341bd60eed4a7779c366fa2ff6e6017e0b10cad85d61701a8b6176bc616cd56dd6c ;; \
      arm64) MOZ_ARCH=linux-aarch64; MOZ_SHA512=a4689c3cdd88e240db36c6cca06a1c3411568a4a0c1c6ce9944d939e8c7ad78cb42eaea049bffecfc4b49fa6f55467f64529775c471a6736d0fad30fa733da63 ;; \
      *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL -o /tmp/firefox.tar.xz \
      "https://archive.mozilla.org/pub/firefox/releases/${VERSION}/${MOZ_ARCH}/en-US/firefox-${VERSION}.tar.xz"; \
    echo "${MOZ_SHA512}  /tmp/firefox.tar.xz" | sha512sum -c -; \
    tar -xJf /tmp/firefox.tar.xz -C /app; \
    ln -s /app/firefox/firefox /usr/local/bin/firefox; \
    rm -f /tmp/firefox.tar.xz

COPY --chmod=0755 . /

# Telemetry and first-run prefs.
RUN set -eux; \
    install -D -m 0644 /defaults/firefox.js /app/firefox/browser/defaults/preferences/firefox.js; \
    rm -rf /tmp/*

USER apps

EXPOSE 3001

VOLUME /config

CMD [""]
