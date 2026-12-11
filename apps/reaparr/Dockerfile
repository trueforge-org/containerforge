
# UNVERIFIED: the ubuntu:26.04 digest comes from plan.md section 3; confirm it on ghcr.io before the first build.
# Source stage: fetch and extract the tagged source once, for both build stages.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS source

ARG VERSION
ARG REAPARR_SHA256
USER root

# REAPARR_SHA256 is the sha256 of the release tarball (see docker-bake.hcl).
RUN echo "*** Fetching Reaparr v${VERSION} ***" && \
  curl -fL -o /tmp/reaparr.tar.gz \
    "https://github.com/Reaparr/Reaparr/archive/refs/tags/v${VERSION}.tar.gz" && \
  echo "${REAPARR_SHA256}  /tmp/reaparr.tar.gz" | sha256sum -c - && \
  mkdir -p /src && \
  tar -xzf /tmp/reaparr.tar.gz -C /src --strip-components=1 && \
  rm -f /tmp/reaparr.tar.gz

# UNVERIFIED: the Debian-based bun 1.4.0 tag (upstream uses the alpine variant); pin the digest at port time.
# The trueforge ubuntu base ships node; bun is installed via its installer on ubuntu.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS client

ARG VERSION
USER root
ENV BUN_VERSION=1.4.5
RUN curl -fsSL https://bun.sh/install | BUN_INSTALL=/usr/local bash -s "bun-v${BUN_VERSION}" && \
  rm -rf /tmp/*
COPY --from=source /src/src/AppHost/ClientApp /build/ClientApp
WORKDIR /build/ClientApp

RUN bun install --frozen-lockfile && \
  NUXT_PUBLIC_PLATFORM=docker \
  NUXT_PUBLIC_VERSION="${VERSION}" \
  bun run generate --fail-on-error

# UNVERIFIED: the sdk tag 10.0 (upstream); pin the digest at port time.
# .NET SDK 10.0 is installed from the Ubuntu repos on the trueforge ubuntu base.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS server

ARG VERSION
ARG TARGETARCH
USER root
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1

RUN apt-get update && \
  apt-get install -y --no-install-recommends dotnet-sdk-10.0 && \
  rm -rf /var/lib/apt/lists/*

RUN case "${TARGETARCH}" in \
    amd64) RID=linux-x64 ;; \
    arm64) RID=linux-arm64 ;; \
    *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
  esac && \
  # NuGetAudit=false: upstream Directory.Build.props sets TreatWarningsAsErrors, so the audit warnings on pinned transitive packages (NU1902/NU1903) fail the restore. Re-enable once upstream bumps those packages.
  dotnet restore src/AppHost/AppHost.csproj --locked-mode -p:NuGetAudit=false && \
  dotnet publish src/AppHost/AppHost.csproj -c Release -o /app/publish --no-restore \
    -p:ReaparrRuntimeMode=docker \
    -p:ReaparrRuntimeIdentifier="${RID}" \
    -p:Version="${VERSION}" \
    -p:InformationalVersion="${VERSION}"

# MP4Box comes from GPAC. The ubuntu:26.04 archive has no gpac package, so build it here.
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76 AS gpac

ARG GPAC_VERSION
ARG GPAC_SHA256
USER root

RUN echo "*** Installing GPAC build dependencies ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    build-essential \
    pkg-config \
    zlib1g-dev && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

RUN echo "*** Building GPAC v${GPAC_VERSION} (MP4Box) ***" && \
  curl -fL -o /tmp/gpac.tar.gz \
    "https://github.com/gpac/gpac/archive/refs/tags/v${GPAC_VERSION}.tar.gz" && \
  echo "${GPAC_SHA256}  /tmp/gpac.tar.gz" | sha256sum -c - && \
  mkdir -p /build/gpac && \
  tar -xzf /tmp/gpac.tar.gz -C /build/gpac --strip-components=1 && \
  rm -f /tmp/gpac.tar.gz && \
  cd /build/gpac && \
  ./configure --static-bin && \
  make -j"$(nproc)" && \
  test -x bin/gcc/MP4Box

# Runtime stage: ubuntu (glibc).
FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

ARG VERSION
USER root

# UNVERIFIED: the upstream aspnet image is Alpine (musl), so its runtime cannot be copied onto this glibc image. The .NET runtime comes from apt instead.
# UNVERIFIED: package names on 26.04 (aspnetcore-runtime-10.0, libicu-dev, libssl3t64, libkrb5-3, mkvtoolnix); check with apt-cache.
RUN echo "*** Installing runtime packages ***" && \
  apt-get update && \
  apt-get install -y --no-install-recommends \
    aspnetcore-runtime-10.0 \
    ffmpeg \
    libicu-dev \
    libkrb5-3 \
    libssl3t64 \
    mkvtoolnix && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/*

COPY --from=server /app/publish /app
COPY --from=client /build/ClientApp/.output/public /app/wwwroot
COPY --from=gpac /build/gpac/bin/gcc/MP4Box /usr/bin/MP4Box
COPY --from=source /src/LICENSE* /usr/share/licenses/reaparr/

# /Config is a compatibility link for the capitalised path of the upstream image.
# UNVERIFIED: that the app honours the link (plan.md section 9). The media paths are mount points.
RUN echo "*** Finalising filesystem layout ***" && \
  chmod -R a+rX /app && \
  ln -s /config /Config && \
  install -d -o apps -g apps /Downloads /Movies /TvShows

ENV DOTNET_ENVIRONMENT=Production \
    REAPARR_PLATFORM=docker \
    DOTNET_URLS=http://+:7000 \
    DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp/dotnet \
    DOTNET_CLI_HOME=/tmp \
    DOTNET_gcServer=0 \
    HOME=/config

USER apps
COPY --chmod=0755 . /

EXPOSE 7000

VOLUME /config

WORKDIR /app

CMD ["/start.sh"]
