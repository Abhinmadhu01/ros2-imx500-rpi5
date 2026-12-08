# Device Access, Firmware & DMA Heaps on balena

How the `camera` container reaches the camera hardware on balenaOS, and why each piece is needed.

---

## 1. Device Nodes and Privileged Mode

libcamera needs these device nodes:

| Subsystem | Major number | Device nodes | Description |
| :--- | :--- | :--- | :--- |
| `video4linux` | `81` (static) | `/dev/video*`, `/dev/v4l-subdev*` | Video capture and subdevice controls |
| `media` | **dynamic** | `/dev/media*` | Media controller pipeline topology |
| `dma_heap` | **dynamic** | `/dev/dma_heap/*` | DMA buffer allocation pools |

The `media` and `dma_heap` major numbers are assigned by the kernel at boot, so a fixed `device_cgroup_rules` entry can't be relied on. The plain-Docker version of this project worked around that with a launcher script that read `/proc/devices` before every start. On balena that approach isn't available:

- the Supervisor does not support [`device_cgroup_rules`](https://docs.balena.io/reference/supervisor/docker-compose/), and
- host bind mounts such as `/dev:/dev` and `/run/udev` are not allowed.

The camera service therefore runs with `privileged: true` (see the `WARNING` comment in [`docker-compose.yml`](../docker-compose.yml)). This gives the container every device node and an unmasked `/sys/firmware/devicetree`, which libcamera reads to match the IMX500 with the PiSP back end. It also removes the container's security boundary, so:

- only the `camera` service is privileged. `imx500-firmware` is not.
- treat code running in `camera` as trusted with the device (see [SECURITY.md](../SECURITY.md)).

---

## 2. udev Inside the Container

libcamera only uses camera devices that udev reports as initialised. On a plain Docker host this came from bind-mounting the host's `/run/udev`, which balena does not allow. Instead, [`entrypoint.sh`](../camera/entrypoint.sh) starts `udevd` inside the container and replays `add` events for the `media` and `video4linux` subsystems only:

```bash
sudo -n unshare --net /lib/systemd/systemd-udevd --daemon
sudo -n udevadm trigger --action=add --subsystem-match=media --subsystem-match=video4linux
sudo -n udevadm settle --timeout=10
```

This follows balena's base images with `UDEV=on`, including running `udevd` in its own network namespace so it never acts on the host's network interfaces ([balenalib reference](https://docs.balena.io/reference/base-images/balena-base-images-reference/#working-with-dynamically-plugged-devices)). The difference is that only the camera subsystems are replayed.

---

## 3. IMX500 Sensor Firmware

The `imx500` kernel driver requests two firmware files the first time a stream starts with a neural network loaded ([driver source](https://github.com/raspberrypi/linux/blob/rpi-6.12.y/drivers/media/i2c/imx500.c)):

- `imx500_loader.fpk`
- `imx500_firmware.fpk`

balenaOS does not ship them, and its root filesystem is read-only. The [`imx500-firmware`](../imx500-firmware/Dockerfile) service:

1. downloads Raspberry Pi's `imx500-firmware` package at build time and checks its pinned SHA256,
2. copies the two files into the `extra-firmware` volume, which balenaOS adds to the kernel firmware search path (enabled by the `io.balena.features.extra-firmware` label; see [Extra firmware](https://docs.balena.io/learn/develop/extra-firmware/)),
3. asks the Supervisor for a single reboot after the first install, as the balena docs require. It needs the `io.balena.features.supervisor-api` label for that.

The `.rpk` network models are different: picamera2 passes them to the driver from userspace through a V4L2 control, so they live in the container (`/usr/share/imx500-models`, or the `models` volume at `/models`).

> [!NOTE]
> The firmware package is "All rights reserved" by Raspberry Pi. It is fetched from Raspberry Pi's apt repository when your fleet builds, the same way `apt install imx500-all` would on Raspberry Pi OS. It is not stored in this repository or in the published GHCR / Docker Hub images.

---

## 4. DMA Heap Allocation & the CMA Pool Limit

Image sensor buffers are allocated through Linux DMA heaps:

```mermaid
flowchart TD
    A["picamera2 / libcamera requests buffer"] --> B{"Check for /dev/dma_heap/vidbuf_cached"}
    B -- "Found (Symlink to system heap)" --> C["Allocate from standard system RAM"]
    B -- "Not Found" --> D["Fallback: /dev/dma_heap/linux,cma"]
    D --> E{"Is CMA pool exhausted?"}
    E -- "Yes" --> F["OSError: [Errno 12] Cannot allocate memory"]
```

On Raspberry Pi OS, a udev rule creates `vidbuf_cached`. A container's `/dev` doesn't have it, so [`entrypoint.sh`](../camera/entrypoint.sh) creates it on every start:

```bash
if [ -e /dev/dma_heap/system ] && [ ! -e /dev/dma_heap/vidbuf_cached ]; then
    sudo -n ln -sf system /dev/dma_heap/vidbuf_cached
fi
```

---

## 5. Networking

Every ROS 2 service (`camera`, `uav`, `full`, `swarm`) uses `network_mode: host` so DDS multicast discovery reaches the other services and machines on the network, such as a laptop running `rqt_image_view` or RViz. This is the same choice balena's own ROS 2 examples make ([ros-balena-supervisor](https://github.com/balenasolutions/ros-balena-supervisor/blob/master/docker-compose.yml)).

They also use `ipc: host`. Fast DDS uses shared memory for nodes on the same machine, and with a separate `/dev/shm` per container the services discover each other but then exchange no data. `ros-balena-supervisor` solves the same problem by forcing UDP transport with a Fast DDS profile instead. That is the alternative if you'd rather not share the host IPC namespace, at the cost of copying every image frame over loopback UDP.

---

<div align="center">

| [Previous: **02 - Hardware & Avionics Setup**](hardware.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **04 - Service Images & Builds**](building.md) |
| :--- | :---: | ---: |

</div>
