# Security Policy

## Reporting Security Issues

If you discover a security vulnerability in this project or its container configuration, please **do not** open a public GitHub issue.

Instead, use GitHub's private vulnerability reporting route:
- **Private Security Advisory**: [Report a vulnerability on GitHub](https://github.com/Abhinmadhu01/ros2-imx500-rpi5/security/advisories/new)
- **Maintainer Contact**: Abhin M (`abhinmadhu13@gmail.com`)

Please include:
1. Steps to reproduce the vulnerability.
2. Affected container tags or scripts.
3. Potential impact.

We will acknowledge receipt within 48 hours and work toward a timely patch.

## Container Trust Model

This repository avoids `--privileged`, but running the container with [`run.sh`](run.sh) grants broad access to the Raspberry Pi host's hardware and network stack so `libcamera` and ROS 2 can operate without root inside the container:

- **Host-side execution**: `run.sh` runs on the Raspberry Pi host (falling back to `sudo docker` when non-root Docker access is not configured), inspects `/proc/devices`, and passes dynamic `--device-cgroup-rule` flags for `video4linux`, `media`, and `dma_heap`. Read `run.sh` before running it, and clone a tagged release rather than an untrusted branch.
- **Device & system paths**: The container bind-mounts `/dev`, `/run/udev` (read-only), and `/usr/share/imx500-models` (read-only when present), and uses `--security-opt systempaths=unconfined` so `libcamera` can read `/sys/firmware/devicetree`.
- **Host networking**: `--network host` exposes host network interfaces directly to ROS 2 DDS discovery.
- **In-container `sudo`**: The default container user `ros` (UID 1000) has passwordless `sudo` inside the container (used by `entrypoint.sh` to create the `/dev/dma_heap/vidbuf_cached` symlink and for development workflows).

Treat workloads running inside the container as trusted with respect to attached `/dev` peripherals (cameras, serial/MAVLink links) and the host's local network.

