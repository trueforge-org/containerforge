# tar1090 web UI on the ContainerForge nginx base, with readsb built from source.
# Upstream: https://github.com/wiedehopf/tar1090 (no releases, pinned by commit in VERSION). Decoder: https://github.com/wiedehopf/readsb

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:92fe2349794eaa4294c8e76c0c95177953828857ded84a37d6a3bdf703cd618e AS builder

ARG VERSION
ARG READSB_REF

USER root
ENV HOME=/tmp
WORKDIR /src

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential git pkg-config librtlsdr-dev libusb-1.0-0-dev libncurses-dev zlib1g-dev libzstd-dev ca-certificates curl && \
    rm -rf /var/lib/apt/lists/*

# tar1090 web app at the pinned commit (VERSION). Its version file reads 3.14.1827.
ADD https://github.com/wiedehopf/tar1090.git#${VERSION} /src

# readsb is pinned by READSB_REF; an empty value builds the default branch.
RUN git clone https://github.com/wiedehopf/readsb.git /src/readsb && \
    if [ -n "${READSB_REF}" ]; then git -C /src/readsb checkout "${READSB_REF}"; fi && \
    make -C /src/readsb RTLSDR=yes -j"$(nproc)"

RUN curl -fsSL -o /tmp/aircraft.csv.gz "https://raw.githubusercontent.com/wiedehopf/tar1090-db/csv/aircraft.csv.gz" && \
    gzip -t /tmp/aircraft.csv.gz && \
    install -m 0644 /tmp/aircraft.csv.gz /src/html/aircraft.csv.gz && \
    rm /tmp/aircraft.csv.gz

FROM ghcr.io/trueforge-org/nginx:1.28.3@sha256:224cc29e7c011a49522ae753b8b30206277a6059dcccc6a9fa3aa30a5bea9062

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        librtlsdr0 libusb-1.0-0 libncurses6 libzstd1 jq && \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /src/readsb/readsb /usr/local/bin/readsb
COPY --from=builder /src/html /app/tar1090/html
COPY --from=builder /src/tar1090.sh /app/tar1090/tar1090.sh
COPY --from=builder /src/LICENSE /usr/share/licenses/tar1090/LICENSE
COPY --from=builder /src/readsb/LICENSE /usr/share/licenses/tar1090/readsb-LICENSE

ENV HOME=/tmp

EXPOSE 8080

VOLUME /config

USER apps
COPY --chmod=0755 . /
