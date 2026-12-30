
FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc
ARG TARGETARCH
ARG VERSION

ENV HOME="/config" \
    PYTHONUSERBASE="/usr/local"

USER root
WORKDIR /app

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Install runtime and build dependencies
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        binutils \
        bluez \
        bluez-cups \
        cups \
        udev \
        ffmpeg \
        git \
        hwdata \
        libimlib2 \
        iperf3 \
        iputils-ping \
        libcap2 \
        libftdi1 \
        libgpiod3 \
        libturbojpeg0-dev \
        libpulse0 \
        libstdc++6 \
        libxslt1.1 \
        libzbar0 \
        mailcap \
        libmariadb3 \
        net-tools \
        nmap \
        openssh-client \
        openssl \
        pianobar \
        libpq5 \
        pulseaudio \
        socat \
        libtiff6 \
        unzip \
        build-essential \
        default-libmysqlclient-dev \
        libpq-dev \
        pkg-config \
        autoconf \
        build-essential \
        libffi-dev \
        && rm -rf /var/lib/apt/lists/*

# Install Python packages and Home Assistant
RUN set -eux; \
    mkdir -p /tmp/requirements/homeassistant; \
    for file in requirements.txt requirements_all.txt homeassistant/package_constraints.txt; do \
        curl -fsSL --retry 5 --retry-delay 10 -o "/tmp/requirements/${file}" \
            "https://raw.githubusercontent.com/home-assistant/core/refs/tags/${VERSION}/${file}"; \
    done; \
    pip3 install --no-cache-dir psycopg2; \
    pip3 install --no-cache-dir --find-links https://wheel-index.linuxserver.io/ubuntu/ \
        --requirement /tmp/requirements/requirements.txt; \
    pip3 install --no-cache-dir --find-links https://wheel-index.linuxserver.io/ubuntu/ \
        --requirement /tmp/requirements/requirements_all.txt; \
    pip3 install --no-cache-dir --find-links https://wheel-index.linuxserver.io/ubuntu/ homeassistant=="${VERSION}"; \
    cp /etc/ssl/certs/ca-certificates.crt /etc/ca-certificates.crt; \
    chmod 644 /etc/ca-certificates.crt; \
    curl -fsSL --retry 5 --retry-delay 10 -o /bin/go2rtc "https://github.com/AlexxIT/go2rtc/releases/latest/download/go2rtc_linux_${TARGETARCH}"; \
    chmod +x /bin/go2rtc; \
    mkdir -p /config && chown 568:568 -R /config; \
    rm -rf /root/.cache /tmp/*

USER apps
COPY --chmod=0755 . /
COPY --chmod=0775 . /

WORKDIR /config
VOLUME ["/config"]

CMD []
