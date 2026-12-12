# syntax=docker/dockerfile:1@sha256:572cebbc2b15e6f84c077742952674889cb63cd5e9b80abdffcbe587b6f19183
# UNVERIFIED: the SDK build stage is not digest-pinned yet (resolve and pin at implementation).
FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:11.0@sha256:6a14ece77c00a311b43289dd63ba7ae5aec70242374648fb9c32e629a1434f7d AS build

ARG VERSION
ARG TARGETARCH
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1 \
    NUGET_PACKAGES=/tmp/nuget \
    HOME=/tmp

WORKDIR /src
# Upstream publishes no checksum for the source tarball. The tag is fetched over HTTPS.
RUN set -eux; \
    case "${TARGETARCH}" in \
      amd64) RID=linux-x64 ;; \
      arm64) RID=linux-arm64 ;; \
      *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    curl -fsSL "https://github.com/iPromKnight/zilean/archive/refs/tags/v${VERSION}.tar.gz" | tar xz -C /src --strip-components=1; \
    dotnet restore -r "${RID}"; \
    (cd src/Zilean.ApiService && dotnet publish -c Release --no-restore -r "${RID}" --self-contained true -o /out); \
    (cd src/Zilean.Scraper && dotnet publish -c Release --no-restore -r "${RID}" --self-contained true -o /out)

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:66565a95632db5908fdffaa1e3a11ca1f37149f4c5a647232a046a4e970b0692

ARG VERSION

ENV DOTNET_RUNNING_IN_CONTAINER=true \
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONPYCACHEPREFIX=/tmp/pycache \
    ASPNETCORE_URLS=http://+:8181 \
    HOME=/tmp

USER root
WORKDIR /app

COPY --from=build /out /app
COPY --from=build /src/requirements.txt /tmp/requirements.txt

# libpython3.14 is installed explicitly so the purge below keeps the shared library the .NET host loads.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        python3 \
        python3-dev \
        python3-pip \
        libpython3-stdlib \
        libpython3.14 && \
    grep -v '^rank-torrent-name' /tmp/requirements.txt > /tmp/requirements-base.txt && \
    pip3 install --no-cache-dir --break-system-packages --target /app/python -r /tmp/requirements-base.txt && \
    pip3 install --no-cache-dir --break-system-packages --no-deps --target /app/python rank-torrent-name==1.5.3 && \
    pip3 install --no-cache-dir --break-system-packages --target /app/python \
        "parsett>=1.2.5,<2.0.0" "pydantic>=2.6.3,<3.0.0" "regex>=2023.12.25,<2024.0.0" "levenshtein>=0.27.3,<0.28" && \
    apt-get purge -y --auto-remove build-essential python3-dev && \
    python3 -c 'import os, sysconfig, sys; sys.exit(0 if os.path.isfile(os.path.join(sysconfig.get_config_var("LIBDIR"), sysconfig.get_config_var("INSTSONAME"))) else 1)' && \
    rm -rf /app/data && ln -s /config /app/data && \
    chown -R root:root /app && chmod -R a+rX /app && \
    apt-get clean && rm -rf /var/lib/apt/lists/* /tmp/*

USER apps
COPY --chmod=0755 . /

EXPOSE 8181
VOLUME /config
WORKDIR /app
CMD ["/start.sh"]
