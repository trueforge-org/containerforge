FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6 AS build

ARG VERSION
ARG MAILPILE_SHA256

USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        libffi-dev \
        libssl-dev \
        libxml2-dev \
        libxslt1-dev \
    && curl -fsSL -o /tmp/mailpile.tar.gz "https://github.com/mailpile/Mailpile/archive/refs/tags/${VERSION}.tar.gz" \
    && echo "${MAILPILE_SHA256}  /tmp/mailpile.tar.gz" | sha256sum -c - \
    && mkdir -p /tmp/src \
    && tar -xzf /tmp/mailpile.tar.gz -C /tmp/src --strip-components=1 \
    && rm -f /tmp/mailpile.tar.gz \
    && sed -i 's/^pyDNS$/py3dns==4.0.2/' /tmp/src/requirements.txt \
    && /app/venv/bin/pip install --no-cache-dir -r /tmp/src/requirements.txt \
    && apt-get purge -y --auto-remove build-essential libffi-dev libssl-dev libxml2-dev libxslt1-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

FROM ghcr.io/trueforge-org/python:3.15.3@sha256:8c093447482b41afabdb492eb897380e38b53d3a17739c23f05e302a5ac34bd6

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
