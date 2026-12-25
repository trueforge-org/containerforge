FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc AS build

ARG VERSION

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        libffi-dev \
        libssl-dev \
        libxml2-dev \
        libxslt1-dev \
    && curl -fsSL -o /tmp/mailpile.tar.gz "https://github.com/mailpile/Mailpile/archive/refs/tags/${VERSION}.tar.gz" \
    && mkdir -p /tmp/src \
    && tar -xzf /tmp/mailpile.tar.gz -C /tmp/src --strip-components=1 \
    && rm -f /tmp/mailpile.tar.gz \
    && sed -i 's/^pyDNS$/py3dns==4.0.2/' /tmp/src/requirements.txt \
    && /app/venv/bin/pip install --no-cache-dir -r /tmp/src/requirements.txt \
    && apt-get purge -y --auto-remove build-essential libffi-dev libssl-dev libxml2-dev libxslt1-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:7380dc93c79c2a9d2cfbbae443fd37c41a89d685ce0fa13e5369bf20a07e21bc

ENV HOME=/config \
    TZ=Etc/UTC \
    GNUPGHOME=/config/gnupg \
    TMPDIR=/tmp \
    MAILPILE_GNUPG=/usr/bin/gpg \
    MAILPILE_GNUPG/GA=/usr/bin/gpg-agent \
    MAILPILE_GNUPG/DM=/usr/bin/dirmngr \
    MAILPILE_TOR=/usr/bin/tor \
    MAILPILE_OPENSSL=/usr/bin/openssl

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends gnupg tor \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /tmp/src /app/mailpile
COPY --from=build /app/venv /app/venv
RUN chown -R root:root /app \
    && chmod -R 755 /app

USER apps
COPY --chmod=0755 . /

EXPOSE 33411
VOLUME /config
WORKDIR /config
