FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
ARG TARGETARCH
USER root

ENV HOME=/config

# glibc release tarball, not the upstream alpine build; checksum comes from the upstream release
RUN echo "*** Installing SheetAble ***" && \
  base="https://github.com/SheetAble/SheetAble/releases/download/v${VERSION}" && \
  file="SheetAble_${VERSION}_linux_${TARGETARCH}.tar.gz" && \
  curl -fsSL -o "/tmp/${file}" "${base}/${file}" && \
  curl -fsSL -o /tmp/checksums.txt "${base}/SheetAble_${VERSION}_checksums.txt" && \
  (cd /tmp && grep " ${file}\$" checksums.txt | sha256sum -c -) && \
  tar xzf "/tmp/${file}" -C /app sheetable && \
  echo "*** Installing license ***" && \
  mkdir -p /usr/share/licenses/sheetable && \
  curl -fsSL -o /usr/share/licenses/sheetable/LICENSE \
    "https://raw.githubusercontent.com/SheetAble/SheetAble/v${VERSION}/LICENSE" && \
  echo "*** Cleaning Up ***" && \
  chown -R apps:apps /app && chmod -R 755 /app && \
  rm -rf /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8080

VOLUME /config
