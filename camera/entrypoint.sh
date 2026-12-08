#!/usr/bin/env bash
set -e

# ROS 2 environment
# shellcheck source=/dev/null
source /opt/ros/humble/setup.bash
if [ -f "$HOME/ws/install/setup.bash" ]; then
  # shellcheck source=/dev/null
  source "$HOME/ws/install/setup.bash"
fi
export ROS_DOMAIN_ID="${ROS_DOMAIN_ID:-42}"

# libcamera only uses camera devices that udev has marked as initialised. balena
# cannot bind-mount the host's /run/udev, so run udevd in this (privileged)
# container and replay the add events for the camera subsystems only. udevd gets
# its own network namespace, as balena's base images do, so it never acts on the
# host's network interfaces (this service uses host networking).
if [ ! -S /run/udev/control ]; then
  if sudo -n unshare --net /lib/systemd/systemd-udevd --daemon 2>/dev/null; then
    sudo -n udevadm trigger --action=add --subsystem-match=media --subsystem-match=video4linux || \
      echo "[entrypoint] WARNING: udevadm trigger failed; libcamera may not find the camera." >&2
    sudo -n udevadm settle --timeout=10 || true
  else
    echo "[entrypoint] WARNING: could not start udevd; libcamera may not find the camera. Is the service privileged?" >&2
  fi
fi

# picamera2 prefers /dev/dma_heap/vidbuf_cached (-> system heap) and falls back to
# the small linux,cma pool. A container's /dev lacks that symlink.
if [ -e /dev/dma_heap/system ] && [ ! -e /dev/dma_heap/vidbuf_cached ]; then
  sudo -n ln -sf system /dev/dma_heap/vidbuf_cached 2>/dev/null || \
    echo "[entrypoint] WARNING: /dev/dma_heap/vidbuf_cached is missing; the camera may fail with 'Cannot allocate memory'." >&2
fi

if ! ls /dev/v4l-subdev* >/dev/null 2>&1; then
  echo "[entrypoint] WARNING: no camera device nodes visible. Check the ribbon cable, BALENA_HOST_CONFIG_camera_auto_detect=1 and that the service is privileged (see docs/troubleshooting.md)." >&2
fi

exec "$@"
