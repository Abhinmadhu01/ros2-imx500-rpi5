# ros2-imx500-rpi5

**Run the Sony IMX500 AI Camera with ROS 2 Humble on Raspberry Pi 5 — deployed with balena.**

[![Deploy with balena](https://assets.balena.io/2027/deploy.svg)](https://dashboard.balena-cloud.com/deploy?repoUrl=https://github.com/samuel-duffield1/ros2-imx500-rpi5&defaultDeviceType=raspberrypi5)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-linux%2Farm64-lightgrey.svg)](docs/hardware.md)
[![ROS2](https://img.shields.io/badge/ROS2-Humble-blue.svg)](https://docs.ros.org/en/humble/)
[![balena](https://img.shields.io/badge/balena-raspberrypi5-00AEEF.svg)](https://www.balena.io/)
[![GitHub Container Registry](https://img.shields.io/badge/GHCR-Images%20Available-green.svg)](https://github.com/Abhinmadhu01/ros2-imx500-rpi5/pkgs/container/ros2-imx500-rpi5)
[![Docker Hub](https://img.shields.io/badge/Docker%20Hub-abhinmadhu%2Fros2--imx500--rpi5-2496ED.svg?logo=docker)](https://hub.docker.com/r/abhinmadhu/ros2-imx500-rpi5)

> Source-builds the Raspberry Pi downstream fork of **libcamera v0.7.2+rpt** (with Python bindings) inside Ubuntu 22.04 LTS, providing full Sony IMX500 12.3 MP camera access, on-chip AI neural inference, and the entire ROS 2 robotics ecosystem. It deploys to a Raspberry Pi 5 running balenaOS with one click and no host setup.

---

<p align="center">
  <img src="docs/images/hardware_rpi_camera_connected_rpi5_active_cooler.jpg" width="340" alt="Raspberry Pi 5 with Sony IMX500 AI Camera and Active Cooler" />
  <img src="docs/images/hardware_bench_interconnect_rpi5_cubepilot_imx500.jpg" width="340" alt="Bench interconnect with Raspberry Pi 5, IMX500, and CubePilot Cube Orange+" />
  <br>
  <em>Raspberry Pi 5 with Sony IMX500 AI Camera and Active Cooler (left), and avionics bench interconnect (right).</em>
</p>

---

## Table of Contents

- [ros2-imx500-rpi5](#ros2-imx500-rpi5)
  - [Table of Contents](#table-of-contents)
  - [What's Inside](#whats-inside)
  - [Why This Exists](#why-this-exists)
    - [The Solution](#the-solution)
    - [Before and After balena](#before-and-after-balena)
  - [Key Features](#key-features)
  - [System Architecture](#system-architecture)
  - [Hardware \& Avionics](#hardware--avionics)
  - [Services](#services)
    - [Pre-Built Images](#pre-built-images)
  - [Verified Performance](#verified-performance)
  - [Quick Start](#quick-start)
    - [1. Create the Fleet](#1-create-the-fleet)
    - [2. Add Your Pi 5](#2-add-your-pi-5)
    - [3. Watch It Come Up](#3-watch-it-come-up)
  - [Use a Different Model](#use-a-different-model)
  - [Python Inference Example](#python-inference-example)
  - [Documentation Roadmap](#documentation-roadmap)
  - [Contributing](#contributing)
  - [License](#license)

---

## What's Inside

| Component | Version / Specification | Role in System Stack |
| :--- | :--- | :--- |
| **Device OS** | balenaOS (`raspberrypi5`) | Raspberry Pi kernel with `imx500` + PiSP drivers, container engine, OTA updates |
| **Container Base OS** | Ubuntu 22.04 LTS (Jammy Jellyfish) | Standard ROS 2 Humble target environment |
| **Robotics Middleware** | ROS 2 Humble Hawksbill | Inter-process messaging, node graph, parameter server |
| **Camera Framework** | `libcamera` v0.7.2+rpt20261009 (RPi fork) | Source-built with `rpi/pisp` hardware pipeline handler |
| **Python Camera Interface** | `picamera2` (Latest) | Pythonic camera control, metadata, and request loops |
| **Computer Vision** | OpenCV 4.5.4 (system apt with Qt5 GUI) | Image filtering, resizing, and coordinate transforms |
| **ROS 2 Vision Stack** | `cv_bridge`, `vision_msgs`, `camera_info_manager` | Standard ROS message conversions and calibrations |
| **UAV Flight Stack** | `mavros`, `mavros_extras`, `apriltag_ros` | MAVLink autopilot bridge and fiducial marker tracking |
| **Video Streaming** | GStreamer 1.20 (good, bad, ugly, libav) | Low-latency RTMP, RTSP, and UDP H.264 video pipelines |
| **Machine Learning Suite** | PyTorch (CPU aarch64), ONNX Runtime, Ultralytics | Available in the optional `full` service for model workflows |

---

## Why This Exists

The **Sony IMX500** is an intelligent 12.3 MP image sensor featuring an **integrated hardware neural network accelerator**. It connects to the Raspberry Pi 5 via a 4-lane MIPI CSI-2 bus and offloads tensor convolution, activation, and bounding box post-processing entirely from the Pi's CPU.

However, a fundamental operating system incompatibility exists:

| Feature / Dependency | Raspberry Pi OS Host | Standard Ubuntu 22.04 |
| :--- | :---: | :---: |
| **Kernel Modules (`imx500.ko`, `pisp_be.ko`)** | Supported | Not Available |
| **Downstream PiSP Pipeline Handler** | Supported | Not Available |
| **Hardware Firmware Blobs (`imx500-all`)** | Supported | Not Available |
| **Official ROS 2 Humble Native Debians** | Not Available | Supported |

Developers had to choose between camera hardware support (Pi OS) or robotics middleware (Ubuntu).

### The Solution
- Run **balenaOS** on the Pi 5. It builds the downstream Raspberry Pi kernel with the `imx500` and PiSP drivers and overlays.
- Run **Ubuntu 22.04 + ROS 2 Humble** in a container on top, with the Raspberry Pi fork of `libcamera` source-built inside.
- Ship the IMX500 sensor firmware through balena's [extra-firmware](https://docs.balena.io/learn/develop/extra-firmware/) volume, and enable the camera with a config variable instead of editing `config.txt`.
- **Result**: Native-rate 30 FPS IMX500 camera access, on-chip AI inference and ROS 2 Humble, deployed and updated from [balenaCloud](https://www.balena.io/cloud).

### Before and After balena

| Step | Raspberry Pi OS + Docker (before) | balena (now) |
| :--- | :--- | :--- |
| Host OS | Install Raspberry Pi OS 64-bit, install Docker | Flash balenaOS from the fleet dashboard |
| Camera overlay | Edit `/boot/firmware/config.txt`, reboot | `BALENA_HOST_CONFIG_camera_auto_detect=1`, pre-set by [`balena.yml`](balena.yml) |
| Sensor firmware | `sudo apt install imx500-all` | [`imx500-firmware`](imx500-firmware/Dockerfile) service installs it automatically |
| Device access | `run.sh` reads `/proc/devices` on every launch, or `gen-env.sh` after every reboot for Compose | Declared once in [`docker-compose.yml`](docker-compose.yml) |
| Diagnostics | `doctor.sh` on the host | Dashboard logs and terminal, `balena device logs` |
| Start on boot | Set up by hand | The balena Supervisor (default `restart: always`) |
| Configuration | `--ros-args` on the command line | Fleet / device variables in the dashboard |
| Updates | `git pull` and rebuild on each Pi | `balena push` once; every device in the fleet updates |

---

## Key Features

- **Full IMX500 Hardware Acceleration**: 12.3 MP capture, INT8 on-chip neural inference, and sensor metadata readback.
- **Zero Host CPU Inference Load**: Frees 94% of the Raspberry Pi 5 CPU for MAVROS, SLAM, state estimation, and trajectory control.
- **One-Click Fleet Deployment**: The [Deploy with balena](#quick-start) button or `balena push` builds on balena's native `aarch64` builders. There's nothing to set up on the device.
- **Automatic Sensor Firmware**: The [`imx500-firmware`](imx500-firmware/Dockerfile) service fetches Raspberry Pi's IMX500 firmware (SHA256-pinned) at build time and installs it through balena's extra-firmware volume.
- **DMA Heap Memory Fix**: [`entrypoint.sh`](camera/entrypoint.sh) symlinks `/dev/dma_heap/vidbuf_cached` to system RAM, preventing kernel CMA pool exhaustion (`Errno 12`).
- **Production-Ready Publisher Node**: [`scripts/imx500_publisher.py`](camera/scripts/imx500_publisher.py) provides multi-threaded 30 FPS camera publishing, `vision_msgs/Detection2DArray` outputs, and an anti-flicker caching mechanism, configured through fleet variables.
- **Non-Root Container User**: Processes run as user `ros` (UID 1000) with `video`, `dialout`, and `audio` groups. The camera service is privileged; see [SECURITY.md](SECURITY.md).
- **Headless & Self-Healing**: Built for autonomous drone companion computers. The Supervisor starts the publisher on boot and restarts it on failure.

---

## System Architecture

```mermaid
flowchart TD
    subgraph CLOUD["balenaCloud"]
        BUILD["Builders (aarch64)<br/><code>balena push</code> / Deploy button"]
        VARS["Fleet & device variables<br/><code>IMX500_*</code> · <code>ROS_DOMAIN_ID</code> · <code>BALENA_HOST_CONFIG_camera_auto_detect</code>"]
    end

    subgraph HOST["Device — balenaOS (raspberrypi5)"]
        KD["Kernel Drivers<br/><code>imx500 · pisp_be · rp1-cfe</code>"]
        XFW["extra-firmware volume<br/><code>imx500_loader.fpk · imx500_firmware.fpk</code>"]
        SUP["balena Supervisor"]

        subgraph FWS["imx500-firmware (one-shot)"]
            CP["Copy firmware, reboot once"]
        end

        subgraph CONTAINER["camera/ — Ubuntu 22.04 (privileged, host network)"]
            UDEV["udevd + dma_heap fix<br/><code>entrypoint.sh</code>"]
            LC["libcamera (RPi fork v0.7.2+rpt)<br/><code>rpi/pisp</code> pipeline handler"]
            PC["picamera2 Python Driver"]
            PUB["imx500_publisher.py Node"]
            UDEV --> LC --> PC --> PUB
            PUB --> TOPICS["ROS 2 Topics:<br/>• <code>/camera/image_raw</code> (30 Hz)<br/>• <code>/detections</code> (30 Hz)"]
        end

        OPT["Optional services: uav · full · swarm<br/>(MAVROS, PyTorch, ArduPilot SITL)"]
        TOPICS -- "DDS (host network + IPC)" --> OPT
    end

    BUILD --> SUP
    VARS --> SUP
    SUP --> FWS
    SUP --> CONTAINER
    SUP --> OPT
    CP --> XFW
    XFW -- "request_firmware()" --> KD
    KD -- "/dev/media* · /dev/video* · /dev/dma_heap/*" --> LC
```

---

## Hardware & Avionics

| Component | Model | Purpose |
| :--- | :--- | :--- |
| **Companion Computer** | Raspberry Pi 5 Model B (8 GB recommended) | Runs balenaOS with the ROS 2 Humble container and avionics nodes |
| **AI Vision Sensor** | Sony IMX500 AI Camera (Raspberry Pi AI Camera) | High-speed 12.3 MP image sensor with on-chip neural accelerator |
| **Thermal Solution** | Raspberry Pi Active Cooler | Temperature-controlled PWM fan maintaining SoC below 58 °C |
| **Ribbon Cable** | 22-to-15 Pin Asymmetric FPC (200 mm / 500 mm) | Connects camera module to Pi 5 CSI port (**CAM0**) |
| **Power Converter** | 5 V / 5 A High-Efficiency Buck BEC | Clean, isolated power from 4S–6S flight battery preventing brownouts |
| **Flight Controller** | CubePilot Cube Orange+ (ArduCopter / PX4) | Autopilot companion connected via USB telemetry |

| Key Hardware Showcase | Complete Test Bench Interconnect |
| :---: | :---: |
| ![Pi 5 bare board and CSI ports](docs/images/hardware_rpi5_bare_board_ports_top.jpg) | ![Bench interconnect with CubePilot Orange+](docs/images/hardware_bench_interconnect_rpi5_cubepilot_imx500.jpg) |
| *Raspberry Pi 5 board layout showing dual 22-pin CSI ports* | *Full avionics harness connecting Pi 5, IMX500, and Cube Orange+* |

---

## Services

Each service has its own directory and `Dockerfile`, and [`docker-compose.yml`](docker-compose.yml) wires them together. The ROS 2 services share topics over DDS, so only `camera` needs the camera stack. `uav`, `full` and `swarm` are optional: uncomment them in the compose file to add them (see [Running on balena](docs/running.md#2-adding-optional-services)).

| Service | Directory | Published tag | Contents & Capabilities | Size | Best For |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`camera`** | [`camera/`](camera/Dockerfile) | `base`, `humble`, `latest` | ROS 2 Humble + source-built libcamera + Picamera2 + OpenCV + colcon + `cv_bridge` + `vision_msgs` + IMX500 publisher | **2.37 GB** | Always on: publishes `/camera/image_raw` and `/detections` |
| **`uav`** | [`uav/`](uav/Dockerfile) | `uav` | ROS 2 Humble + `mavros`, `apriltag_ros`, GStreamer RTMP/HLS streaming | **2.17 GB** | Autonomous drones, precision landing, flight avionics |
| **`swarm`** | [`swarm/`](swarm/Dockerfile) | `swarm` | ROS 2 Humble + official ArduPilot SITL (`arducopter`, `sim_vehicle.py`, MAVProxy, GPL-3.0) | **6.53 GB** | Multi-drone ArduPilot SITL swarm simulation |
| **`full`** | [`full/`](full/Dockerfile) | `full` | ROS 2 Humble + PyTorch CPU, Ultralytics YOLO, ONNX Runtime, MAVProxy, compilers | **4.87 GB** | On-device model evaluation |
| **`imx500-firmware`** | [`imx500-firmware/`](imx500-firmware/Dockerfile) | not published | Installs the IMX500 sensor firmware, then exits | small | Always on (one-shot) |

Sizes are from local `arm64` builds. Before this layout, `uav`, `full` and `swarm` were layered on top of `base`. They now hold only their own tools (see [Service Images & Builds](docs/building.md)).

### Pre-Built Images

The ROS 2 images are published (`linux/arm64` only) to **GHCR** (source of truth) and mirrored to **Docker Hub** for use as base images in other projects. They do not include the IMX500 sensor firmware or the balena fleet setup:

**GHCR:**

```bash
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:base
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:uav
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:swarm
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:full
```

**Docker Hub (`abhinmadhu/ros2-imx500-rpi5`):**

```bash
docker pull abhinmadhu/ros2-imx500-rpi5:latest   # same image as :base (camera/)
docker pull abhinmadhu/ros2-imx500-rpi5:uav
docker pull abhinmadhu/ros2-imx500-rpi5:swarm    # ArduPilot SITL
```

Version-pinned tags (such as `:1.2.1-base`, `:1.2.1-uav`, `:1.2.1-swarm`) are also available on both registries.

> **Note:** The images are built for **Raspberry Pi 5 only** (`linux/arm64`). They will not run on x86 PCs, and the camera needs a Pi 5 with the IMX500.

---

## Verified Performance

Empirical hardware telemetry measured on Raspberry Pi 5 Model B Rev 1.1 with a Debian 13 Trixie (Raspberry Pi OS) host and Ubuntu 22.04 container, before the move to balena. These figures have not been re-measured on balenaOS yet:

| Performance Metric | SSD MobileNetV2 FPN-Lite | Ultralytics YOLO11n Base | Analysis & Notes |
| :--- | :--- | :--- | :--- |
| **Raw Video Stream Rate** | **30.0 FPS** | **30.0 FPS** | Continuous 640x480 RGB/BGR capture |
| **On-Chip Neural Inference** | **15.0 FPS** | **7.5 FPS** | 100% computed inside IMX500 hardware DSP |
| **Inference Hardware Cadence** | 1 every 2 video frames | 1 every 4 video frames | Clock-synchronized hardware timing |
| **Input Tensor Dimension** | 320 x 320 | 640 x 640 | Hardware cropped & scaled on sensor |
| **Pi 5 CPU Utilization** | **~25% (single core)** | **~25% (single core)** | **~6% of total 4-core CPU** (zero inference load) |
| **SoC Operating Temperature** | **54.2 °C** | **56.8 °C** | Stabilized by Active Cooler |

| Camera Raw Stream (`/camera/image_raw`) | Detection Topic (`/detections`) |
| :---: | :---: |
| ![Camera video stream 30 Hz](docs/images/topic_hz.png) | ![Detection inference rate 7.5 Hz](docs/images/detection_topic_hz.png) |
| *Continuous camera capture locked at exactly 30.0 Hz with zero dropped frames* | *Detection topic publishing at 30.0 Hz via anti-flicker cache with fresh 7.5 Hz on-chip inference* |

---

## Quick Start

You need a Raspberry Pi 5 with the AI Camera on **CAM0** (see [Hardware](docs/hardware.md)) and a free [balenaCloud](https://dashboard.balena-cloud.com/signup) account.

### 1. Create the Fleet

Click the button. balenaCloud creates a Raspberry Pi 5 fleet, builds this repository, and pre-fills the camera config and publisher variables from [`balena.yml`](balena.yml):

[![Deploy with balena](https://www.balena.io/deploy.svg)](https://dashboard.balena-cloud.com/deploy?repoUrl=https://github.com/samuel-duffield1/ros2-imx500-rpi5&defaultDeviceType=raspberrypi5)

Prefer the CLI? See [balena Device Setup](docs/balena-setup.md#option-b-balena-cli) (`balena fleet create` + `balena push`).

### 2. Add Your Pi 5

In the fleet, click **Add device**, download balenaOS, flash it with [balenaEtcher](https://etcher.balena.io/), and boot the Pi.

### 3. Watch It Come Up

On first boot, `imx500-firmware` installs the sensor firmware and reboots the device once. Then `camera` starts publishing `/camera/image_raw` and `/detections`. From a ROS 2 Humble machine on the same network:

```bash
export ROS_DOMAIN_ID=42
ros2 topic hz /camera/image_raw
ros2 topic echo /detections
```

> **Note:** On the first camera start with a new model, the IMX500 flashes the network weights to its onboard SPI flash. This takes **20–30 s**, and reporting **`0.0 fps`** during that time is normal. Later starts take under 1 second.
>
> **ROS 2 Domain ID:** The fleet defaults to `ROS_DOMAIN_ID=42` so it stays isolated from domain `0` nodes on shared networks. Change the `ROS_DOMAIN_ID` fleet variable, or `export ROS_DOMAIN_ID=42` on external laptops.

---

## Use a Different Model

The default model (`imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk`) is bundled in the image. To run another `.rpk`:

1. Put it in the `models` volume, which is mounted at `/models` (see [Model Conversion](docs/model-conversion.md#put-the-model-on-the-device)).
2. Set the `IMX500_MODEL` fleet or device variable to its file name, for example `yolo11n.rpk`. The service restarts with the new model.

See [docs/model-conversion.md](docs/model-conversion.md) for converting custom models to `.rpk` and details on the Raspberry Pi model zoo.

---

## Python Inference Example

```python
#!/usr/bin/env python3
"""
IMX500 On-Chip Inference Example with Picamera2
"""
import time
from picamera2 import Picamera2
from picamera2.devices.imx500 import IMX500, NetworkIntrinsics

MODEL = "/usr/share/imx500-models/imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk"

imx500 = IMX500(MODEL)
intrinsics = imx500.network_intrinsics or NetworkIntrinsics()
intrinsics.task = "object detection"

picam2 = Picamera2(imx500.camera_num)
config = picam2.create_preview_configuration(
    controls={"FrameRate": intrinsics.inference_rate or 15},
    buffer_count=12,
)
picam2.configure(config)
picam2.start()

print("Capturing frames with on-chip hardware inference...")
try:
    for i in range(50):
        metadata = picam2.capture_metadata()
        outputs = imx500.get_outputs(metadata, add_batch=True)
        if outputs is not None:
            boxes, scores, classes = outputs[0][0], outputs[1][0], outputs[2][0]
            print(f"Frame {i:02d}: Detected {len(scores)} objects (Top score: {scores[0]:.2f})")
        time.sleep(0.033)
finally:
    picam2.stop()
```

---

## Documentation Roadmap

Explore the comprehensive step-by-step documentation modules:

| Step | Documentation Guide | Key Topics Covered |
| :---: | :--- | :--- |
| **01** | [**balena Device Setup**](docs/balena-setup.md) | Deploy button or `balena push`, flashing balenaOS, first boot and firmware install |
| **02** | [**Hardware & Avionics Setup**](docs/hardware.md) | Bill of Materials, CSI ribbon routing on CAM0, 5V/5A BEC power, and Active Cooler |
| **03** | [**Device Access, Firmware & DMA Heaps**](docs/devices.md) | Privileged camera service, in-container udev, IMX500 extra firmware, DMA heap symlink, networking |
| **04** | [**Service Images & Builds**](docs/building.md) | One directory per service (`camera`, `uav`, `full`, `swarm`, `imx500-firmware`), building on balena, local builds, and GHCR images |
| **05** | [**Running on balena**](docs/running.md) | Fleet variables, optional services, shell access, logs, local mode, and viewing topics from a workstation |
| **06** | [**IMX500 ROS 2 Publisher Node**](docs/publisher-node.md) | Multi-threaded node architecture, `/camera/image_raw`, `/detections`, and anti-flicker caching |
| **07** | [**RPK Model Conversion & Zoo**](docs/model-conversion.md) | Sony IMX500 NPU architecture, `.rpk` format, Ultralytics YOLO export, and certified model zoo |
| **08** | [**Verified Benchmarks & Telemetry**](docs/performance.md) | 30 FPS raw capture, 15 FPS / 7.5 FPS inference, 0% CPU offload, and thermal telemetry |
| **09** | [**Troubleshooting & FAQ**](docs/troubleshooting.md) | DMA heap `Errno 12`, `camera_ros` conflicts, 25s RP2040 flash delay, camera detection and firmware errors |
| **10** | [**Known Limitations & Gotchas**](docs/known-issues.md) | Pi 5 exclusivity (PiSP), balenaOS version requirements, CMA pool, and storage sizes |

---

## Contributing

Contributions are welcome! Please check the [Contributing Guidelines](CONTRIBUTING.md) and review the [Troubleshooting Guide](docs/troubleshooting.md) before submitting pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## License

This repository's **MIT License** ([LICENSE](LICENSE)) covers this repository's code only. Bundled and integrated third-party components keep their own licenses — see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for details.

---

<p align="center">
  <em>Developed by Abhin M — Empowering autonomous robotics with on-sensor AI vision.</em>
</p>
