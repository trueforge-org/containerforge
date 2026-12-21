ARG VERSION=20180105-5build1
# steamcmd tag 20180105-5build1 is not published in GHCR; use the published 20180105 tag (same digest as 20180105.0.0)
FROM ghcr.io/trueforge-org/steamcmd:20180105@sha256:3ec6ae9427b4ae84f175bb5a6237d681bdb55b4a20ef1164eaed9b92b876d237

ARG VERSION

USER apps
COPY --chmod=0755 . /

ENTRYPOINT ["/scripts/survivethenights-start.sh"]
