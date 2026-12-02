# ser2sock 1.5.5 (GPL-3.0-only), built from the upstream tag on the ContainerForge ubuntu base.
# Upstream: https://github.com/nutechsoftware/ser2sock (tags only, no published checksum; the tag is pinned by VERSION).

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS build

ARG VERSION

USER root
WORKDIR /tmp

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential autoconf automake libtool pkg-config libssl-dev && \
    rm -rf /var/lib/apt/lists/*

# Upstream Makefile.am sets ser2sockdir=. so `make install` writes the binary to $(DESTDIR)., not $(DESTDIR)$(bindir).
# The binary is therefore installed explicitly below instead of via `make install`.
RUN curl -fsSL -o /tmp/ser2sock.tar.gz "https://github.com/nutechsoftware/ser2sock/archive/refs/tags/v${VERSION}.tar.gz" && \
    mkdir /tmp/src && \
    tar xzf /tmp/ser2sock.tar.gz -C /tmp/src --strip-components=1 && \
    rm /tmp/ser2sock.tar.gz && \
    cd /tmp/src && \
    sed -i 's/^void show_help();\r$/void show_help(const char *appName);\r/' ser2sock.c && \
    grep -q 'void show_help(const char \*appName);' ser2sock.c && \
    autoreconf -f -i && \
    ./configure --prefix=/usr/local && \
    make && \
    install -D -m 0755 ser2sock /out/usr/local/bin/ser2sock && \
    install -D -m 0644 /tmp/src/COPYING /out/usr/share/licenses/ser2sock/COPYING

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# socat is only used for the virtual serial pair in demo mode (start.sh). libssl is already in the base.
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends socat && \
    rm -rf /var/lib/apt/lists/*

COPY --from=build /out/usr/local/bin/ser2sock /usr/local/bin/ser2sock
COPY --from=build /out/usr/share/licenses/ser2sock /usr/share/licenses/ser2sock

ENV HOME=/config \
    LISTENER_PORT=10000 \
    BAUD_RATE=9600

USER apps
COPY --chmod=0755 . /

WORKDIR /config

EXPOSE 10000

VOLUME /config

CMD ["/start.sh"]

USER apps
