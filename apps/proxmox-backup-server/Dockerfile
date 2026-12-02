# Initial draft. BLOCKER (plan section 10): PBS daemons expect root and user `backup`; rootless operation is UNVERIFIED.
# Debian trixie debs are installed on ubuntu 26.04 through apt, so dependency resolution is UNVERIFIED.

FROM ghcr.io/trueforge-org/ubuntu:26.04@sha256:ece8b52b33ca016ef131e8a3b28e4bc692bd4c8ee25a2ff44d6a37a916ab7d76

# ayufan packaging release (VERSION in docker-bake.hcl, e.g. 4.2.0-1)
ARG VERSION
ARG TARGETARCH
# Per-arch SHA-256 of the release asset, set in docker-bake.hcl. The build fails if one is empty.
ARG PBS_SHA256_AMD64
ARG PBS_SHA256_ARM64

ENV TZ=Etc/UTC \
    HOME=/config

USER root

RUN set -eux; \
    curl -fsSL -o /tmp/pbs.tgz "https://github.com/ayufan/pve-backup-server-dockerfiles/releases/download/v${VERSION}/proxmox-backup-server-v${VERSION}-${TARGETARCH}.tgz"; \
    case "${TARGETARCH}" in \
        amd64) want="${PBS_SHA256_AMD64}" ;; \
        arm64) want="${PBS_SHA256_ARM64}" ;; \
        *) echo "unsupported arch ${TARGETARCH}" >&2; exit 1 ;; \
    esac; \
    test -n "${want}" || { echo "PBS_SHA256 for ${TARGETARCH} is not set" >&2; exit 1; }; \
    echo "${want}  /tmp/pbs.tgz" | sha256sum -c -; \
    mkdir -p /tmp/pbs; \
    tar -xzf /tmp/pbs.tgz -C /tmp/pbs; \
    rm -f /tmp/pbs.tgz

# Install the same .debs the upstream ./install script installs (dbgsym and dev packages are left out),
# through apt so Ubuntu equivalents of Debian dependencies are resolved.
# Do NOT run the tarball ./install script (it expects systemd and a host).
# UNVERIFIED: whether these debs resolve on ubuntu 26.04.
RUN set -eux; \
    cd "/tmp/pbs/proxmox-backup-server-v${VERSION}-${TARGETARCH}"; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ./extjs/libjs-extjs_7.0.0-5_all.deb \
        ./libjs-qrcodejs/libjs-qrcodejs_1.20230525-pve1_all.deb \
        ./proxmox-acme/libproxmox-acme-plugins_1.7.1_all.deb \
        ./proxmox-i18n/pbs-i18n_3.7.1_all.deb \
        ./proxmox-backup/proxmox-backup-docs_4.2.0-1_all.deb \
        ./proxmox-mini-journalreader/proxmox-mini-journalreader_1.6_${TARGETARCH}.deb \
        ./pve-xtermjs/proxmox-termproxy_2.1.0_${TARGETARCH}.deb \
        ./proxmox-widget-toolkit/proxmox-widget-toolkit_5.1.9_all.deb \
        ./pve-xtermjs/pve-xtermjs_5.5.0-3_all.deb \
        ./proxmox-backup/proxmox-backup-server_${VERSION}_${TARGETARCH}.deb; \
    pbs_ver="$(dpkg-query -W -f='${Version}' proxmox-backup-server)"; \
    case "${pbs_ver}" in "${VERSION%-*}"*) ;; *) echo "version mismatch: ${pbs_ver}" >&2; exit 1 ;; esac; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/pbs

# Keep the package-provided state as seed copies, then point the state dirs at /config and /tmp.
# The server .deb does not ship these state dirs (verified from the amd64 package file list), so create them first.
# UNVERIFIED: PBS tolerates symlinked state dirs and its ownership checks (see plan section 9).
RUN set -eux; \
    mkdir -p /etc/proxmox-backup /var/lib/proxmox-backup /var/log/proxmox-backup /run/proxmox-backup; \
    mkdir -p /usr/share/proxmox-backup-defaults; \
    cp -a /etc/proxmox-backup /usr/share/proxmox-backup-defaults/etc; \
    cp -a /var/lib/proxmox-backup /usr/share/proxmox-backup-defaults/lib; \
    rm -rf /etc/proxmox-backup /var/lib/proxmox-backup /var/log/proxmox-backup /run/proxmox-backup; \
    ln -s /config/etc /etc/proxmox-backup; \
    ln -s /config/lib /var/lib/proxmox-backup; \
    ln -s /config/log /var/log/proxmox-backup; \
    ln -s /tmp/run /run/proxmox-backup

# Licences: UNVERIFIED path of the package copyright file.
RUN set -eux; \
    mkdir -p /usr/share/licenses/proxmox-backup-server; \
    cp /usr/share/doc/proxmox-backup-server/copyright /usr/share/licenses/proxmox-backup-server/copyright

EXPOSE 8007

USER apps
COPY --chmod=0755 . /

VOLUME ["/config"]

CMD ["/start.sh"]
