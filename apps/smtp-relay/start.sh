#!/usr/bin/env bash
set -eu

# Persistent state: the mail queue and logs must survive restarts.
mkdir -p /config/spool/input /config/log
# Ephemeral runtime state, regenerated on every start. Credentials are written with mode 0600 and never printed.
RUN_DIR=/tmp/smtp-relay
mkdir -p "${RUN_DIR}/run"
chmod 0700 "${RUN_DIR}"
umask 077

BIND_IP="${BIND_IP:-0.0.0.0}"
BIND_IP6="${BIND_IP6:-::0}"
PORT="${PORT:-2525}"
NET_DEV="${NET_DEV:-eth0}"
SMARTHOST_PORT="${SMARTHOST_PORT:-25}"
APPS_USER="$(id -un)"
APPS_GROUP="$(id -gn)"

# Relay networks: loopback, the networks of the container interface and RELAY_NETWORKS (colon separated, a leading colon is accepted).
RELAY_LIST="127.0.0.1"
for net in $(ip -o -4 addr show dev "${NET_DEV}" 2>/dev/null | awk '{print $4}' || true); do
  RELAY_LIST="${RELAY_LIST} ; ${net}"
done
if [ -n "${RELAY_NETWORKS:-}" ]; then
  extra="${RELAY_NETWORKS#:}"
  RELAY_LIST="${RELAY_LIST} ; ${extra//:/ ; }"
fi

if [ "${DISABLE_IPV6:-true}" = "true" ]; then
  INTERFACES="<; ${BIND_IP}"
else
  INTERFACES="<; ${BIND_IP} ; ${BIND_IP6}"
fi

CONF="${RUN_DIR}/exim4.conf"
{
  echo "primary_hostname = ${MAILNAME:-$(hostname -f 2>/dev/null || hostname)}"
  echo "exim_user = ${APPS_USER}"
  echo "exim_group = ${APPS_GROUP}"
  echo "spool_directory = /config/spool"
  echo "log_file_path = /config/log/%slog"
  echo "pid_file_path = ${RUN_DIR}/run/exim.pid"
  echo "local_interfaces = ${INTERFACES}"
  echo "daemon_smtp_ports = ${PORT}"
  echo "domainlist local_domains ="
  echo "domainlist relay_to_domains = ${RELAY_DOMAINS:-}"
  echo "hostlist relay_from_hosts = <; ${RELAY_LIST}"
  if [ -n "${OTHER_HOSTNAMES:-}" ]; then
    echo "domainlist other_hostnames = ${OTHER_HOSTNAMES}"
  fi
  cat <<'CFG'
acl_smtp_rcpt = acl_check_rcpt
acl_smtp_data = acl_check_data
never_users = root
keep_environment = SMARTHOST_USER : SMARTHOST_PASSWORD
host_lookup = *
rfc1413_hosts = *
rfc1413_query_timeout = 0s
smtp_banner = $primary_hostname ESMTP
tls_advertise_hosts =
deliver_drop_privilege = true
queue_only_load_latch = false

begin acl

acl_check_rcpt:
  accept  hosts = :
  accept  hosts = +relay_from_hosts
  accept  domains = +relay_to_domains
  deny    message = relay not permitted

acl_check_data:
  accept

begin routers

CFG
  if [ -n "${SMARTHOST_ADDRESS:-}" ]; then
    cat <<CFG
smarthost:
  driver = manualroute
  domains = ! +local_domains
  transport = remote_smtp
  route_list = * ${SMARTHOST_ADDRESS} port=${SMARTHOST_PORT}
  no_more

CFG
  else
    cat <<'CFG'
dnslookup:
  driver = dnslookup
  domains = ! +local_domains
  transport = remote_smtp
  ignore_target_hosts = 0.0.0.0 : 127.0.0.0/8
  no_more

CFG
  fi
  cat <<'CFG'
begin transports

remote_smtp:
  driver = smtp
CFG
  if [ -n "${SMARTHOST_USER:-}" ]; then
    cat <<'CFG'
  hosts_require_auth = *
  hosts_try_auth = *

begin authenticators

smarthost_login:
  driver = plaintext
  public_name = LOGIN
  client_send = : ${env{SMARTHOST_USER}} : ${env{SMARTHOST_PASSWORD}}
CFG
  fi
} > "${CONF}"

# The queue runner and delivery run as this user, so the config stays valid for a rootless exim.
exec exim4 -C "${CONF}" -bdf -q15m -v
