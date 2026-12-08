#!/bin/sh
# =============================================================================
# install-firmware.sh — copy the IMX500 firmware into /extra-firmware
# =============================================================================
# /extra-firmware is balena's extra-firmware volume (io.balena.features.extra-firmware).
# Copies are skipped when the files are already identical, so this is a no-op
# on every start after the first.
#
# balena's docs say a reboot (or driver reload) is needed before the kernel
# picks up new extra firmware, so when files changed this asks the Supervisor
# for one reboot. Set IMX500_FIRMWARE_REBOOT=0 to skip it and reboot yourself.
# =============================================================================
set -eu

SRC=/opt/imx500-firmware
DEST=/extra-firmware

if [ ! -d "$DEST" ]; then
  echo "[imx500-firmware] $DEST is missing: is the io.balena.features.extra-firmware label set?" >&2
  exit 1
fi

changed=0
for f in "$SRC"/*.fpk; do
  name=$(basename "$f")
  if ! cmp -s "$f" "$DEST/$name"; then
    cp "$f" "$DEST/$name.tmp"
    mv "$DEST/$name.tmp" "$DEST/$name"
    echo "[imx500-firmware] installed $name"
    changed=1
  fi
done

if [ "$changed" -eq 0 ]; then
  echo "[imx500-firmware] firmware already installed"
  exit 0
fi

if [ "${IMX500_FIRMWARE_REBOOT:-1}" = "1" ] && [ -n "${BALENA_SUPERVISOR_ADDRESS:-}" ]; then
  echo "[imx500-firmware] new firmware installed: asking the Supervisor to reboot once"
  wget -q -O - \
    --header "Content-Type: application/json" \
    --header "Authorization: Bearer ${BALENA_SUPERVISOR_API_KEY}" \
    --post-data '{}' \
    "${BALENA_SUPERVISOR_ADDRESS}/v1/reboot"
else
  echo "[imx500-firmware] new firmware installed: reboot the device before starting the camera"
fi
