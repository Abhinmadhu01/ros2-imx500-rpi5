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

The balena fleet in [`docker-compose.yml`](docker-compose.yml) relaxes container isolation in these places, each explained by a comment in that file:

- **`camera` runs `privileged: true`.** balena supports neither `device_cgroup_rules` nor bind-mounting `/dev`, and the `media` / `dma_heap` device majors are dynamic. Privileged mode is the only way to reach the camera nodes and `/sys/firmware/devicetree`. It disables **all** container security boundaries, so code running in this service effectively has root on the device. Only run code you trust in it, and don't add privileged mode to other services.
- **The ROS 2 services (`camera` and the optional `uav`, `full`, `swarm`) use host networking and the host IPC namespace** (`network_mode: host`, `ipc: host`), so DDS discovery reaches other services and machines, and shared-memory transport works between containers. ROS 2 topics are visible to anyone on the same network and domain ID, and DDS traffic is not authenticated or encrypted by default.
- **`uav` maps a flight controller serial port** (`devices:`) when you enable it. It is not privileged.
- **`camera` starts `udevd`** in its own network namespace and replays `add` events for the `media` and `video4linux` subsystems only.
- **`imx500-firmware` has the `io.balena.features.extra-firmware` label**, so it can write firmware that the kernel loads, **and the `io.balena.features.supervisor-api` label**, so it can reboot the device (used once, after the first firmware install). It is not privileged.
- **In-container `sudo`**: The default container user `ros` (UID 1000) has passwordless `sudo` inside the container. `entrypoint.sh` uses it to start `udevd` and create the `/dev/dma_heap/vidbuf_cached` symlink, and it is handy for development.

Treat workloads running in `camera` as trusted with respect to the whole device, its attached peripherals (cameras, serial/MAVLink links) and the local network.

