FROM ghcr.io/trueforge-org/ubuntu:26.4@sha256:1fde61b9533b8b58a3db1df4a39231505026961125375db690a057e225fab2f4

ARG VERSION

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends "memcached=${VERSION}" && \
    apt-get purge -y --auto-remove && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 11211

CMD ["memcached"]
