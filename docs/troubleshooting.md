# Troubleshooting & Frequently Asked Questions (FAQ)

Common issues, diagnostic solutions, and failure modes when working with the Sony IMX500, Raspberry Pi 5, and containerized ROS 2.

---

### 1. `OSError: [Errno 12] Cannot allocate memory`

- **Symptom**: `picamera2` crashes immediately during buffer configuration or preview startup.
- **Root Cause**: By default, `picamera2` searches for `/dev/dma_heap/vidbuf_cached`. If this node is missing, it falls back to `/dev/dma_heap/linux,cma`. The default kernel CMA (Contiguous Memory Allocator) pool is only **64 MB**, which is instantly exhausted by multi-frame 12 MP camera buffers.
- **Solution**: Handled automatically on startup by [`entrypoint.sh`](../camera/entrypoint.sh), which creates a symlink from the unlimited system heap:
  ```bash
  ln -sf system /dev/dma_heap/vidbuf_cached
  ```
  If you override the entrypoint, run this symlink command as root inside the container before launching `picamera2`.

---

### 2. `no cameras available` When Running `camera_ros`

- **Symptom**: `ros2 run camera_ros camera_node` throws a runtime exception reporting `no cameras available`.
- **Root Cause**: The standard Ubuntu apt package `ros-humble-camera-ros` bundles a statically linked older release of `libcamera.so.0.1.0`. That outdated release lacks the Raspberry Pi PiSP (Raspberry Pi Image Signal Processor) pipeline handler and cannot interface with Pi 5 hardware.
- **Solution**: Use [`imx500_publisher.py`](../camera/scripts/imx500_publisher.py) or `picamera2` directly. The container includes a custom source-built Raspberry Pi fork of `libcamera v0.7.2+rpt` with full PiSP and IMX500 sensor support.

---

### 3. First-Run 20–30 Second Delay on New `.rpk` Models

- **Symptom**: When loading a new neural network model, the application hangs for 20 to 30 seconds before video starts.
- **Root Cause**: The camera module features an on-board RP2040 microcontroller. When a new model is introduced, the RP2040 flashes the neural weights into the camera board's onboard non-volatile SPI flash memory.
- **Solution**: Expected factory behavior. Once the model is flashed to the camera's hardware memory, all subsequent launches load in **under 1 second**.

---

### 4. `Failed to open media device: Operation not permitted` or `No cameras available` in the Container

- **Symptom**: libcamera logs `Operation not permitted` opening `/dev/media*`, or finds no cameras although the kernel detected the sensor.
- **Root Cause**: The `camera` service is not privileged, or `udevd` did not start, so libcamera can't open or doesn't trust the device nodes.
- **Solution**:
  1. Check `privileged: true` is still set on `camera` in [`docker-compose.yml`](../docker-compose.yml) (see [Device Access](devices.md)).
  2. Look for `[entrypoint] WARNING` lines in the service logs.
  3. In the service shell, `ls /run/udev/data | head` should list entries such as `c81:0`.

---

### 5. Camera Not Detected

- **Symptom**: `cam -l` in the `camera` shell lists no cameras, and the entrypoint warns that no camera device nodes are visible.
- **Root Cause**: Ribbon cable seated incorrectly, or camera auto-detect is not enabled.
- **Troubleshooting Steps**:
  1. In the dashboard, check **Device Configuration** shows `BALENA_HOST_CONFIG_camera_auto_detect` = `1` (set by [`balena.yml`](../balena.yml) for Deploy-with-balena fleets; set it by hand for fleets created with `balena push`). The [balena-pi-cameras](https://github.com/balenasolutions/balena-pi-cameras) example reports that the AI Camera was only detected through auto-detect, not through `dtoverlay=imx500`.
  2. From a **host OS** shell (`balena device ssh <device-uuid>`), check the kernel saw the sensor:
     ```bash
     dmesg | grep -i imx500
     ```
  3. Inspect the 22-to-15 pin ribbon cable:
     - On the Pi 5 CSI port (CAM0), silver contact pins must face **inward towards the USB ports**.
     - Ensure the plastic retaining collar is pushed down flush on both sides.
  4. The AI Camera needs on-board firmware version 15 or later. Older units must be updated once from Raspberry Pi OS ([Raspberry Pi forum thread](https://forums.raspberrypi.com/viewtopic.php?t=378050#p2260801), as linked by balena-pi-cameras).

---

### 6. `Unable to acquire firmware loader` / `Unable to acquire main firmware`

- **Symptom**: Detections never arrive, and `dmesg` on the host OS shows one of these `imx500` errors.
- **Root Cause**: The kernel can't find `imx500_loader.fpk` / `imx500_firmware.fpk` in the extra-firmware path.
- **Solution**:
  1. Check the `imx500-firmware` service logs show `installed` or `firmware already installed`.
  2. Reboot the device once if `IMX500_FIRMWARE_REBOOT=0` is set, or if the first-install reboot didn't happen.
  3. Check the device runs balenaOS v6.10.7+ and Supervisor v17.5.2+, which the [extra-firmware feature](https://docs.balena.io/learn/develop/extra-firmware/) requires.

---

### 7. Display / GUI Errors (`Cannot connect to X server`)

- **Symptom**: GUI tools like `rqt_image_view` or RViz fail with `Cannot connect to X server` inside the container.
- **Root Cause**: balenaOS has no desktop session.
- **Solution**: Run GUI tools on a workstation on the same network instead. See [Viewing the Camera from a Workstation](running.md#6-viewing-the-camera-from-a-workstation).

---

### 8. Pi 5 Undervoltage Throttling (`0x50000`) or Spontaneous Reboots

- **Symptom**: Kernel reports undervoltage in `dmesg`, USB devices disconnect, or the Pi reboots under load.
- **Root Cause**: Power supply voltage sagging below 4.75 V under the combined load of the 2.4 GHz Cortex-A76 cores, Active Cooler fan, and IMX500 camera.
- **Solution**:
  - For bench testing, use the **Raspberry Pi Official 27 W USB-C Power Supply** (5.1 V / 5.0 A).
  - For vehicle integration, power the Pi 5 from a dedicated **5 V / 5 A High-Efficiency Buck BEC** directly connected to the main battery. Never power from the flight controller's 5V telemetry port.

---

### 9. ROS 2 Topics Not Visible Across Network / Ground Station

- **Symptom**: Nodes publish successfully inside the container, but Ground Control Station (GCS) or external PCs cannot see `/camera/image_raw` or `/detections`.
- **Root Cause**: Bridge networking blocks UDP multicast packets required by FastDDS / CycloneDDS discovery, or the domain IDs differ.
- **Solution**: Keep `network_mode: host` on `camera` in [`docker-compose.yml`](../docker-compose.yml). The device defaults to `ROS_DOMAIN_ID=42` (to avoid collisions with unrelated domain `0` nodes), so external workstations must set the same domain ID:
  ```bash
  export ROS_DOMAIN_ID=42
  ```
  (Or change the device's `ROS_DOMAIN_ID` fleet variable to match.)

---

<div align="center">

| [Previous: **08 - Verified Benchmarks & Telemetry**](performance.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **10 - Known Limitations & Gotchas**](known-issues.md) |
| :--- | :---: | ---: |

</div>
