# hadolint ignore=DL3007
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:cdd3e9c24cbd260e94aeef26bfc0a20e4a11f1d7c6c60920fd89c21205eecfc9

ARG VERSION
ARG TARGETARCH

USER root
WORKDIR /app

# Download the release tarball and check it against the checksum file from the same release.
# Only amd64 and arm64 are in scope.
RUN case "${TARGETARCH}" in \
        amd64|arm64) ;; \
        *) echo "unsupported architecture: ${TARGETARCH}" >&2; exit 1 ;; \
    esac \
    && asset="portainer-${VERSION}-linux-${TARGETARCH}" \
    && cd /tmp \
    && curl -fsSL -o "${asset}.tar.gz" "https://github.com/portainer/portainer/releases/download/${VERSION}/${asset}.tar.gz" \
    && curl -fsSL -o "${asset}-checksum.txt" "https://github.com/portainer/portainer/releases/download/${VERSION}/${asset}-checksum.txt" \
    && sha256sum -c "${asset}-checksum.txt" \
    && tar -xzf "${asset}.tar.gz" -C /app --strip-components=1 \
    && rm -f "${asset}.tar.gz" "${asset}-checksum.txt" \
    && chown -R root:root /app \
    && chmod -R 755 /app \
    && rm -rf /var/lib/apt/lists/* /tmp/*
# /usr/share/licenses/portainer/ once it has been fetched, and say where it came from in the PR.

COPY --chmod=0755 start.sh /start.sh

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /
WORKDIR /config

EXPOSE 9000 9443 8000
VOLUME /config

CMD ["/start.sh"]
