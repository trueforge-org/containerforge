
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION
ARG FTL_VERSION
ARG PIHOLE_CORE_REF=""
ARG TARGETARCH
USER root

ENV DNSMASQ_USER=pihole \
  FTL_CMD=no-daemon \
  HOME=/config

# FTL v6 serves the web UI itself, so lighttpd and PHP are not installed. libcap2-bin provides setcap.
RUN apt-get update && \
  apt-get install -y --no-install-recommends \
    libcap2-bin \
    sqlite3 \
    cron \
    curl \
    dnsutils \
    ca-certificates && \
  rm -rf /var/lib/apt/lists/*

# SHA-1 is the only checksum upstream publishes for FTL (plan section 1).
RUN case "${TARGETARCH}" in \
    amd64) ftl_arch=amd64; ftl_sha1=a438611acfee876d08cb6241b2288e3bae9026a1 ;; \
    arm64) ftl_arch=arm64; ftl_sha1=66eba44204c46b3adf03d204edbc663af81266f9 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  curl -fsSL -o /usr/local/bin/pihole-FTL \
    "https://github.com/pi-hole/FTL/releases/download/${FTL_VERSION}/pihole-FTL-${ftl_arch}" && \
  echo "${ftl_sha1}  /usr/local/bin/pihole-FTL" | sha1sum -c - && \
  chmod 0755 /usr/local/bin/pihole-FTL && \
  setcap 'cap_net_bind_service=+ep' /usr/local/bin/pihole-FTL

RUN [ -n "${PIHOLE_CORE_REF}" ] || { echo "PIHOLE_CORE_REF is not set" >&2; exit 1; }

RUN mkdir -p /opt/pihole && \
  curl -fsSL "https://github.com/pi-hole/pi-hole/archive/${PIHOLE_CORE_REF}.tar.gz" | tar xz -C /opt/pihole --strip-components=1 && \
  install -D /opt/pihole/LICENSE /usr/share/licenses/pihole/LICENSE && \
  chmod -R 755 /opt/pihole

# Pi-hole config lives on the /config volume. The upstream paths point there.
RUN ln -sfn /config/pihole /etc/pihole && \
  ln -sfn /config/dnsmasq.d /etc/dnsmasq.d

USER apps
COPY --chmod=0755 . /

EXPOSE 53/tcp 53/udp 8080
VOLUME /config
