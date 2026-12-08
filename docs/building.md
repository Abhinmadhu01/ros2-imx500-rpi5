# Service Images & Builds

Each balena service has its own directory with its own `Dockerfile`, and [`docker-compose.yml`](../docker-compose.yml) wires them together. The ROS 2 services talk to each other over DDS, so only `camera/` builds libcamera and touches the camera hardware.

---

## 1. Service Layout

```mermaid
flowchart TD
    FW["imx500-firmware/<br/>alpine · IMX500 sensor firmware<br/>(one-shot)"]
    CAM["camera/<br/>ros:humble-ros-core<br/>• Source-built libcamera (RPi fork, PiSP)<br/>• Picamera2 & OpenCV<br/>• IMX500 publisher node<br/>• colcon, cv_bridge, vision_msgs"]
    UAV["uav/ (optional)<br/>ros:humble-ros-core<br/>• MAVROS & MAVLink<br/>• AprilTag ROS<br/>• GStreamer RTMP/HLS<br/>• V4L2 & USB camera nodes"]
    FULL["full/ (optional)<br/>ros:humble-ros-core<br/>• PyTorch CPU (aarch64)<br/>• Ultralytics YOLO<br/>• ONNX Runtime · MAVProxy"]
    SWARM["swarm/ (optional)<br/>ros:humble-ros-core<br/>• Official ArduPilot SITL<br/>• sim_vehicle.py & arducopter"]

    FW -- "extra-firmware volume" --> CAM
    CAM -- "/camera/image_raw · /detections (DDS)" --> UAV
    CAM -- "/camera/image_raw · /detections (DDS)" --> FULL
    SWARM -- "MAVLink (UDP)" --> UAV
```

---

## 2. Services Compared

| Service | Directory | Published tag | Contents | Size (local arm64 build) | Runs by default |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **`camera`** | [`camera/`](../camera/Dockerfile) | `base`, `humble`, `latest` | ROS 2 Humble + source-built libcamera + Picamera2 + OpenCV + colcon + `cv_bridge` + `vision_msgs` + publisher | **2.37 GB** | Yes |
| **`uav`** | [`uav/`](../uav/Dockerfile) | `uav` | ROS 2 Humble + `mavros`, `apriltag_ros`, GStreamer RTMP/HLS streaming, V4L2/USB camera nodes | **2.17 GB** | No |
| **`full`** | [`full/`](../full/Dockerfile) | `full` | ROS 2 Humble + PyTorch CPU, Ultralytics YOLO (AGPL-3.0), ONNX Runtime, MAVProxy, compilers | **4.87 GB** | No |
| **`swarm`** | [`swarm/`](../swarm/Dockerfile) | `swarm` | ROS 2 Humble + official ArduPilot SITL (`arducopter`, `sim_vehicle.py`, MAVProxy, GPL-3.0) | **6.53 GB** | No |
| **`imx500-firmware`** | [`imx500-firmware/`](../imx500-firmware/Dockerfile) | not published | IMX500 sensor firmware (Raspberry Pi, all rights reserved) | small | Yes |

All the ROS 2 images start from `ros:humble-ros-core`. balenaOS stores shared layers once, so enabling `uav` next to `camera` costs less than the two sizes added together.

> [!NOTE]
> Before the split, `uav`, `full` and `swarm` were layered on top of `base` and included the camera stack. They now contain only their own tools and get camera data from the `camera` service over DDS.

---

## 3. Building on balena

`balena push <fleet>` builds every enabled service in [`docker-compose.yml`](../docker-compose.yml) on balena's native `aarch64` builders. Nothing is compiled on the Pi itself. A balena service can't use another service's image as its `FROM` ([forum thread](https://forums.balena.io/t/compose-build-dependencies/370019)), which is why each Dockerfile is self-contained.

## 4. Building Locally with Docker

To build an image outside balena (for CI, or to use as a base image elsewhere), use Docker on any `arm64` machine. Each directory is its own build context:

```bash
docker build -t ros2-imx500-rpi5:base  camera
docker build -t ros2-imx500-rpi5:uav   uav
docker build -t ros2-imx500-rpi5:full  full
docker build -t ros2-imx500-rpi5:swarm swarm
```

> [!TIP]
> **Compilation Time Notice:**
> The `camera` image compiles the Raspberry Pi fork of `libcamera` and its Python C++ extension from source. On a Raspberry Pi 5 (8 GB), this takes approximately **35–50 minutes**. `swarm` also compiles ArduPilot SITL. Later builds with Docker layer caching complete in seconds.

---

## 5. Pulling Pre-Compiled Images from GHCR

Pre-compiled `linux/arm64` images are published to the GitHub Container Registry (GHCR) for use as base images in other projects:

```bash
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:base    # camera/
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:uav     # uav/
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:swarm   # swarm/
docker pull ghcr.io/abhinmadhu01/ros2-imx500-rpi5:full    # full/
```

These images contain neither the IMX500 sensor firmware nor the balena fleet configuration. To run the camera on a device, deploy the fleet as described in [balena Device Setup](balena-setup.md).

---

## 6. Verifying Built Images

After building or pulling, list the images:

```bash
docker images | grep ros2-imx500
```

---

<div align="center">

| [Previous: **03 - Device Access, Firmware & DMA Heaps**](devices.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **05 - Running on balena**](running.md) |
| :--- | :---: | ---: |

</div>
