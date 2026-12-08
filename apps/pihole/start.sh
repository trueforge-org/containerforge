#!/usr/bin/env bash
# FTL is the only process: it serves DNS and the web UI itself (no lighttpd or PHP in FTL v6).
set -euo pipefail

mkdir -p /config/pihole /config/dnsmasq.d /tmp/pihole

# API password: use the env value if set. Otherwise generate one once, keep it in /config, and never print it.
if [ -z "${FTLCONF_webserver_api_password:-}" ]; then
  if [ ! -s /config/pihole/.api_password ]; then
    head -c 24 /dev/urandom | base64 > /config/pihole/.api_password
    chmod 600 /config/pihole/.api_password
  fi
  FTLCONF_webserver_api_password="$(cat /config/pihole/.api_password)"
  export FTLCONF_webserver_api_password
fi

export FTLCONF_dns_listeningMode="${FTLCONF_dns_listeningMode:-ALL}"
export FTLCONF_webserver_port="${FTLCONF_webserver_port:-8080}"
export FTLCONF_misc_etc_dnsmasq_d="${FTLCONF_misc_etc_dnsmasq_d:-false}"

# /var/log is read-only at runtime, so FTL and dnsmasq logs go to /tmp.
export FTLCONF_files_log_ftl="${FTLCONF_files_log_ftl:-/tmp/pihole/FTL.log}"
export FTLCONF_files_log_dnsmasq="${FTLCONF_files_log_dnsmasq:-/tmp/pihole/pihole.log}"
export FTLCONF_files_log_webserver="${FTLCONF_files_log_webserver:-/tmp/pihole/webserver.log}"

exec /usr/local/bin/pihole-FTL no-daemon
