
# steamcmd is published under the normalized tag 20180105 (not 20180105-5build1).
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION
ENV HOME=/config

USER apps
COPY --chmod=0755 . /

VOLUME /config
