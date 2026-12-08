#!/usr/bin/env bash
# =============================================================================
# start-publisher.sh — run the IMX500 ROS 2 publisher, configured from env vars
# =============================================================================
# Used as the default command on balena, where settings come from fleet or
# device variables in the balenaCloud dashboard rather than from CLI flags.
# Any extra arguments are passed straight to the node after the env-derived
# ones, so `--ros-args -p fps:=15` style overrides still work.
#
#   IMX500_MODEL           .rpk file name or path (default: bundled SSD MobileNetV2)
#   IMX500_RESOLUTION      WIDTHxHEIGHT            (default: 640x480)
#   IMX500_FPS             frames per second       (default: 30)
#   IMX500_CONF_THRESHOLD  0.0–1.0                 (default: 0.50)
#   IMX500_TARGET_CLASS    COCO class index        (default: 0)
#   IMX500_TARGET_LABEL    label for that class    (default: person)
# =============================================================================
set -euo pipefail

params=()
add_param() {
  # $1 = env var name, $2 = ROS parameter name
  local value="${!1:-}"
  if [ -n "$value" ]; then params+=(-p "$2:=$value"); fi
}

add_param IMX500_MODEL          model_path
add_param IMX500_RESOLUTION     resolution
add_param IMX500_FPS            fps
add_param IMX500_CONF_THRESHOLD conf_threshold
add_param IMX500_TARGET_CLASS   target_class
add_param IMX500_TARGET_LABEL   target_label

args=()
if [ "${#params[@]}" -gt 0 ]; then args=(--ros-args "${params[@]}"); fi

exec python3 "$HOME/scripts/imx500_publisher.py" ${args[@]+"${args[@]}"} "$@"
