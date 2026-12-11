FROM ghcr.io/trueforge-org/java17:17.0.16@sha256:7c99cf35f417064220c29ac23926f1bb85b18754af01b1fbdf9606ac17de487a

# UNVERIFIED: version from vendor download page (0.305.17); the Starter downloads the game itself at first start
ARG VERSION

USER root

# UNVERIFIED: the Starter jar is fetched over plain http (as upstream does), no checksum published.
# UNVERIFIED: https://files.star-made.org/ reachability. unzip is not installed because the Starter's need for it is unverified.
RUN mkdir -p /app/starmade \
 && curl -fsSL -o /app/starmade/StarMade-Starter.jar \
      "http://files.star-made.org/StarMade-Starter.jar" \
 && chown -R root:root /app/starmade \
 && chmod -R 755 /app/starmade

# run as 568
USER apps
COPY --chmod=0755 . /

# UNVERIFIED: EXPOSE 4242 is omitted until the server port is confirmed by running the server
WORKDIR /config
VOLUME ["/config"]
