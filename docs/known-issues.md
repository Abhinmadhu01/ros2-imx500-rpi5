# Known Limitations & Technical Gotchas

A detailed technical summary of architectural constraints, hardware prerequisites, and kernel gotchas when working with the Sony IMX500 on the Raspberry Pi 5 platform.

---

## 1. Hardware Exclusivity to Raspberry Pi 5

| Platform | Supported? | Technical Reason |
| :--- | :---: | :--- |
| **Raspberry Pi 5 Model B** | **YES** | Features the Broadcom BCM2712 SoC and RP1 Southbridge with hardware **PiSP** (Raspberry Pi Image Signal Processor) pipeline support. |
| **Raspberry Pi 4 Model B** | **NO** | Relies on the legacy VideoCore VI ISP (`bcm2835-unicam` / `vc4`), which lacks support for the IMX500 tensor metadata stream and PiSP pipeline handler. |
| **Compute Module 4 (CM4)** | **NO** | Legacy Broadcom VideoCore architecture cannot route the IMX500 CSI-2 dual data stream. |
| **Raspberry Pi 3 / Zero 2W** | **NO** | Insufficient RAM, outdated kernel pipeline, and lacks PiSP silicon. |

> [!IMPORTANT]
> The `ros2-imx500-rpi5` repository is specifically engineered for the **Raspberry Pi 5**. Attempting to run this container on a Pi 4 will result in device binding failures and missing media controllers.

---

## 2. Host Operating System: balenaOS

- **No host setup**: The device runs balenaOS for `raspberrypi5`, which builds the downstream Raspberry Pi kernel (with the `imx500` and PiSP drivers) and its device tree overlays. The camera is enabled with the `BALENA_HOST_CONFIG_camera_auto_detect` config variable, and the sensor firmware comes from the `imx500-firmware` service. See [balena Device Setup](balena-setup.md).
- **Kernel features follow the balenaOS release**: Camera support depends on the kernel in your balenaOS version, not on this repository. balena notes that newer releases may change which firmware and modules ship, so test camera detection before rolling an OS update out to a fleet ([Enabling hardware peripherals on balenaOS](https://docs.balena.io/learn/more/tutorials/enabling-hardware-peripherals-on-balenaos)).
- **Extra firmware requirements**: The `imx500-firmware` service relies on balena's extra-firmware feature, which needs **balenaOS v6.10.7+ and Supervisor v17.5.2+** ([docs](https://docs.balena.io/learn/develop/extra-firmware/)).
- **Auto-detect, not `dtoverlay=imx500`**: The [balena-pi-cameras](https://github.com/balenasolutions/balena-pi-cameras) example reports that the AI Camera was detected through `camera_auto_detect=1` but not through the `imx500` overlay on balenaOS.
- **Privileged camera container**: balena supports neither `device_cgroup_rules` nor bind-mounting `/dev`, so the camera service runs privileged. See [Device Access](devices.md) and [SECURITY.md](../SECURITY.md).

---

## 3. Kernel CMA Memory Exhaustion

- **The Limitation**: The default Contiguous Memory Allocator (`linux,cma`) pool on Raspberry Pi 5 kernels is small (**64 MB** on Raspberry Pi OS).
- **The Failure Mode**: High-resolution 12 MP camera captures or multi-buffer queues in `picamera2` exhaust 64 MB almost immediately, causing `OSError: [Errno 12] Cannot allocate memory`.
- **The Mitigation**: Handled automatically by [`entrypoint.sh`](../camera/entrypoint.sh) via symlinking `/dev/dma_heap/vidbuf_cached` to `/dev/dma_heap/system`. If you override the entrypoint, you must create this symlink manually.

---

## 4. Container Storage Footprint

Each service is a separate image. Only `camera` and `imx500-firmware` run by default:

| Service | Size (local arm64 build) | Guidance |
| :--- | :--- | :--- |
| **`camera`** | **2.37 GB** | Always deployed. Minimal footprint for the perception publisher. |
| **`uav`** | **2.17 GB** | Companion computer flight tools (MAVROS, AprilTag, GStreamer). |
| **`full`** | **4.87 GB** | PyTorch (CPU), Ultralytics and build toolchains. |
| **`swarm`** | **6.53 GB** | ArduPilot SITL. |

All ROS 2 images share the `ros:humble-ros-core` base layers, which balenaOS stores once.

> [!TIP]
> For production flight deployments where SD card space is limited, enable only **`uav`** alongside `camera`. Enable **`full`** or **`swarm`** on test benches, with an SD card or NVMe SSD of at least 32 GB.

---

## 5. CSI Port Selection & Ribbon Cable Pinout

The Raspberry Pi 5 features two dual-purpose MIPI CSI/DSI ports:
- **Port 0 (`CAM/DISP0`)**: Positioned closest to the power button and USB-C port. This is the primary camera port enumerated as `/dev/video0` and `/dev/media0`.
- **Port 1 (`CAM/DISP1`)**: Positioned between the micro-HDMI ports.
- **Ribbon Pinout Gotcha**: The 22-to-15 pin ribbon cable is asymmetric:
  - On the Pi 5 motherboard, the silver conductive pins **must face inward towards the board center**.
  - On the IMX500 camera board, the conductive pins **must face toward the circuit board**.
  - Inserting the ribbon upside down will not damage hardware (ground pins protect the bus), but the sensor will fail to initialize.

---

<div align="center">

| [Previous: **09 - Troubleshooting & FAQ**](troubleshooting.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **Master Overview**](../README.md) |
| :--- | :---: | ---: |

</div>

