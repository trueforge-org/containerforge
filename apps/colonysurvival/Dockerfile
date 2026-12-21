# Uses the published ghcr.io/trueforge-org/steamcmd tag (20180105-5build1 is not in the registry).
ARG VERSION=20180105.0.0@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237
FROM ghcr.io/trueforge-org/steamcmd:${VERSION}

ARG VERSION

ENV TMPDIR=/tmp

USER apps
COPY --chmod=0755 . /

EXPOSE 27016/udp

ENTRYPOINT ["/start.sh"]
