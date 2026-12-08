# Third Party Notices

This repository's MIT License ([LICENSE](LICENSE)) covers this repository's own code only. Built container images bundle and integrate third-party software and model artifacts listed below; each keeps its own license.

---

### 1. libcamera (Raspberry Pi Fork)
- **Upstream**: https://github.com/raspberrypi/libcamera
- **License**: LGPL-2.1-or-later / GPL-2.0-or-later
- **Usage**: Built from source inside the `camera` image (published as `base`) to provide Raspberry Pi 5 PiSP pipeline and Python bindings (`pycamera`).

### 2. ROS 2 (Robot Operating System)
- **Upstream**: Open Source Robotics Foundation (OSRF)
- **License**: Apache License 2.0
- **Packages**: `ros-humble-ros-core`, `ros-humble-mavros`, `ros-humble-mavros-extras`, `ros-humble-cv-bridge`, `ros-humble-vision-msgs`, `ros-humble-apriltag-ros`, `ros-humble-image-transport-plugins`, `ros-humble-camera-info-manager`

### 3. picamera2
- **Upstream**: Raspberry Pi Ltd
- **License**: BSD 2-Clause License
- **Usage**: High-level camera interface and hardware abstraction layer for libcamera and IMX500.

### 4. OpenCV
- **Upstream**: OpenCV Foundation
- **License**: Apache License 2.0
- **Usage**: Computer vision and GUI display rendering (`cv2`).

### 5. Bundled IMX500 Model (`imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk`)
- **Upstream**: https://github.com/raspberrypi/imx500-models (downloaded unmodified at build time from the commit pinned by `MODEL_COMMIT` in [`camera/Dockerfile`](camera/Dockerfile))
- **Copyright**: `Copyright: Various` (per `/usr/share/doc/imx500-models/copyright`); copyright holders as listed in [raspberrypi/imx500-models at commit `ddfe4c7`](https://github.com/raspberrypi/imx500-models/tree/ddfe4c7ec96c0289e5f2d5996894311a218b2e1c) (since `LICENSES/MIT.txt` in that repository is an unpopulated template)
- **License**: MIT License (per the `raspberrypi/imx500-models` model-zoo table and `LICENSES/MIT.txt`)
- **Usage**: Bundled as the single default `.rpk` model in `/usr/share/imx500-models/` inside the `camera` image (published as `base`). Other `.rpk` models from `imx500-models` are excluded from the image. The `LICENSES/MIT.txt` file from the same pinned commit is included in the image at `/usr/share/doc/ros2-imx500-rpi5/licenses/imx500-models-LICENSE.txt`.

### 6. COCO Dataset (Training Data for Bundled Model)
- **Upstream**: https://cocodataset.org/
- **License**: Creative Commons Attribution 4.0 International (CC BY 4.0)
- **Usage**: The bundled `imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk` model was trained on the COCO object detection dataset.

### 7. ONNX Runtime (`full` image)
- **Upstream**: Microsoft Corporation
- **License**: MIT License

### 8. Ultralytics YOLO (`full` image & Custom Exported `.rpk` Models)
- **Upstream**: https://github.com/ultralytics/ultralytics
- **License**: GNU Affero General Public License v3.0 (AGPL-3.0)
- **Usage**: Included in the `full` image (`ultralytics`). In addition, if you use or export `.rpk` models derived from Ultralytics YOLO (e.g. YOLOv8, YOLO11), note that Ultralytics software and model weights are licensed under **AGPL-3.0**. Do not distribute derived `.rpk` weights without reviewing AGPL-3.0 obligations.

### 9. MAVProxy (`full` and `swarm` images)
- **Upstream**: https://github.com/ArduPilot/MAVProxy
- **License**: GNU General Public License v3.0 (GPL-3.0)
- **Usage**: Included in the `full` and `swarm` images (`mavproxy`) for MAVLink ground control / telemetry utilities.

### 10. PyTorch & TorchVision (`full` image)
- **Upstream**: https://pytorch.org/
- **License**: BSD 3-Clause License
- **Usage**: Included in the `full` image (`torch`, `torchvision`).

### 11. UAV Streaming & Media Stack (`uav` image)
- **Components**: `ffmpeg`, `gstreamer1.0-plugins-base`, `gstreamer1.0-plugins-good`, `gstreamer1.0-plugins-bad`, `gstreamer1.0-plugins-ugly`, `gstreamer1.0-libav`, `pymavlink`
- **Licenses**: LGPL-2.1-or-later / GPL-2.0-or-later / GPL-3.0 (notably `ffmpeg` and `gstreamer1.0-plugins-ugly` include GPL-licensed plugins/codecs); `pymavlink` is LGPL-3.0.

### 12. ArduPilot SITL (`swarm` image)
- **Upstream**: https://github.com/ArduPilot/ardupilot (cloned at `ARDUPILOT_TAG`, configured via `Tools/environment_install/install-prereqs-ubuntu.sh`)
- **License**: GNU General Public License v3.0 (GPL-3.0)
- **Usage**: Included in the `swarm` image (`/home/ros/ardupilot`, pre-built `sitl` `arducopter` binary and `sim_vehicle.py`) for multi-drone Software-In-The-Loop simulation.


### 13. IMX500 Sensor Firmware (`imx500-firmware` balena service)
- **Upstream**: Raspberry Pi `imx500-firmware` Debian package (`imx500_loader.fpk`, `imx500_firmware.fpk`), from https://archive.raspberrypi.com/debian/
- **Copyright**: 2024 Raspberry Pi
- **License**: Custom, "All rights reserved" (per the package's `/usr/share/doc/imx500-firmware/copyright`)
- **Usage**: **Not stored in this repository and not included in the published GHCR / Docker Hub images.** [`imx500-firmware/Dockerfile`](imx500-firmware/Dockerfile) downloads the package version pinned by `FW_VERSION` (and checked against `FW_SHA256`) when your own balena fleet builds, and the service copies the two files into the device's extra-firmware volume. This is the same firmware `apt install imx500-all` installs on Raspberry Pi OS. Don't publish images built from that Dockerfile.
