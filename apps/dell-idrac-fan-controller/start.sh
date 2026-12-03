#!/usr/bin/env bash

# Upstream reads its settings from the environment, so this only changes directory and hands off.
cd /app || exit 1

# Local mode needs the host's IPMI device. Without it upstream exits at once, which fails a first run
# with no device. Wait here instead, and hand off to the controller once the device is passed in.
IPMI_DEVICE_PATHS=(/dev/ipmi0 /dev/ipmi/0 /dev/ipmidev/0)

ipmi_device_visible() {
  local device
  for device in "${IPMI_DEVICE_PATHS[@]}"; do
    [[ -e "$device" ]] && return 0
  done
  return 1
}

if [[ "${IDRAC_HOST:-local}" == "local" ]] && ! ipmi_device_visible; then
  trap 'exit 0' SIGINT SIGQUIT SIGTERM
  echo "Waiting: IDRAC_HOST=local needs the host IPMI device (/dev/ipmi0). The fan controller is not running and fan control is not active until the device is passed in: add --device=/dev/ipmi0, or set IDRAC_HOST to the iDRAC address."
  until ipmi_device_visible; do
    sleep 15 &
    wait $!
  done
  echo "IPMI device found, starting the fan controller."
fi

exec ./supervisor.sh
