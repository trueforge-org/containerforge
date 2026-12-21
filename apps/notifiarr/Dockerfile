
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e

ARG VERSION
ARG TARGETARCH
USER root

ENV \
  HOME=/config \
  TZ=UTC

# Hardware sensor tools in the upstream alpine image (ipmitool, smartmontools, zfs, sysstat) are not included.
# They need privileges, and the feature that uses them is not confirmed (see the PR notes).
RUN echo "*** Installing Notifiarr Client ***" && \
  case "${TARGETARCH}" in \
    amd64|arm64) ;; \
    *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
  esac && \
  curl -fsSL -o \
    /tmp/notifiarr.linux.gz \
    "https://github.com/Notifiarr/notifiarr/releases/download/${VERSION}/notifiarr.${TARGETARCH}.linux.gz" && \
  NOTIFIARR_SHA256="$(curl -fsSL "https://github.com/Notifiarr/notifiarr/releases/download/${VERSION}/checksums.sha256.txt" | awk -v f="notifiarr.${TARGETARCH}.linux.gz" '$2 == f {print $1}')" && \
  test -n "${NOTIFIARR_SHA256}" && \
  echo "${NOTIFIARR_SHA256}  /tmp/notifiarr.linux.gz" | sha256sum -c - && \
  gunzip -c /tmp/notifiarr.linux.gz > /app/notifiarr && \
  chmod 0755 /app/notifiarr && \
  chown apps:apps /app/notifiarr && \
  mkdir -p /usr/share/licenses/notifiarr && \
  curl -fsSL -o \
    /usr/share/licenses/notifiarr/LICENSE \
    "https://raw.githubusercontent.com/Notifiarr/notifiarr/${VERSION}/LICENSE" && \
  echo "*** Cleaning Up ***" && \
  rm -f /tmp/notifiarr.linux.gz

USER apps
COPY --chmod=0755 . /

EXPOSE 5454

VOLUME /config
