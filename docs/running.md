# Running on balena

Each service in [`docker-compose.yml`](../docker-compose.yml) is built from its own directory. Two run by default, and three are optional:

| Service | Directory | What it does | Privileges |
| :--- | :--- | :--- | :--- |
| `imx500-firmware` | [`imx500-firmware/`](../imx500-firmware/Dockerfile) | One-shot. Installs the IMX500 sensor firmware into balenaOS's `extra-firmware` volume and reboots once on first install | `extra-firmware` and `supervisor-api` labels |
| `camera` | [`camera/`](../camera/Dockerfile) | Runs the [IMX500 ROS 2 publisher](publisher-node.md) and restarts it if it exits | `privileged`, host network and IPC ([why](devices.md)) |
| `uav` (optional) | [`uav/`](../uav/Dockerfile) | MAVROS, AprilTag, GStreamer streaming tools | host network and IPC, flight controller serial port |
| `full` (optional) | [`full/`](../full/Dockerfile) | PyTorch (CPU), Ultralytics, ONNX Runtime, MAVProxy | host network and IPC |
| `swarm` (optional) | [`swarm/`](../swarm/Dockerfile) | ArduPilot SITL for multi-drone simulation | host network and IPC |

---

## 1. Configuring with Fleet & Device Variables

Configuration lives in balenaCloud as [variables](https://docs.balena.io/learn/manage/variables/), not on the command line. Set them for the whole fleet or per device in the dashboard (**Variables** / **Device Variables**), or with the CLI:

```bash
balena env set IMX500_FPS 15 --fleet ros2-imx500
balena env set IMX500_MODEL yolo11n.rpk --device <device-uuid>
```

The service restarts with the new values automatically.

| Variable | Default | Maps to |
| :--- | :--- | :--- |
| `IMX500_MODEL` | `imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk` | `model_path` (file name or path; `/models` is searched too) |
| `IMX500_RESOLUTION` | `640x480` | `resolution` |
| `IMX500_FPS` | `30` | `fps` |
| `IMX500_CONF_THRESHOLD` | `0.50` | `conf_threshold` |
| `IMX500_TARGET_CLASS` | `0` | `target_class` |
| `IMX500_TARGET_LABEL` | `person` | `target_label` |
| `ROS_DOMAIN_ID` | `42` | ROS 2 domain |
| `IMX500_FIRMWARE_REBOOT` | `1` | Set to `0` to stop `imx500-firmware` rebooting after the first install |

[`scripts/start-publisher.sh`](../camera/scripts/start-publisher.sh) turns the `IMX500_*` variables into `--ros-args -p ...` parameters.

> **ROS 2 Domain ID (`ROS_DOMAIN_ID=42`):** The default keeps the device away from domain `0` nodes on shared networks. Workstations that need to see the topics must use the same ID (`export ROS_DOMAIN_ID=42`).

---

## 2. Adding Optional Services

`uav`, `full` and `swarm` are commented out in [`docker-compose.yml`](../docker-compose.yml) so a Pi doesn't download several GB it doesn't need. To add one, uncomment its block and run `balena push <fleet>` again:

```yaml
  uav:
    build: ./uav
    network_mode: host
    ipc: host
    devices:
      - "/dev/ttyACM0:/dev/ttyACM0"
    environment:
      ROS_DOMAIN_ID: "42"
    command: ["sleep", "infinity"]
```

They run alongside `camera` and use its `/camera/image_raw` and `/detections` topics over DDS, so none of them needs camera access. Each one idles (`sleep infinity`) until you open a shell in it, just like the old `bash` default. Replace `command:` with your own launch command once you have one.

- **`uav`**: set `MAV_DEVICE` and `LAPTOP_IP` as variables, like the settings above. Change the `devices:` entry to your flight controller's serial port. balena won't start the container if that device node doesn't exist.
- **`swarm`**: MAVROS in `uav` can connect to SITL in `swarm` over UDP on `127.0.0.1`, since both use host networking.

---

## 3. Shell Access

Open a shell in the running service from the dashboard **Terminal**, or with the CLI:

```bash
balena device ssh <device-uuid> camera
```

Everything from the plain-Docker workflow works there:

```bash
# Probe the camera and a model
python3 examples/imx500_probe.py /usr/share/imx500-models/imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk

# Inspect the ROS 2 graph
ros2 topic list
ros2 topic hz /camera/image_raw
```

> [!NOTE]
> The publisher already holds the camera. Stop it before running the probe or another camera program by setting a different `command:` in `docker-compose.yml` (for example `["sleep", "infinity"]`) during development.

---

## 4. Logs

```bash
balena device logs <device-uuid> --tail --service camera
balena device logs <device-uuid> --service imx500-firmware
```

---

## 5. Developing Faster with Local Mode

For quick iteration, enable [local mode](https://docs.balena.io/learn/develop/local-mode/) on a development device and push straight to it over the LAN, skipping the cloud builders:

```bash
balena device local-mode <device-uuid> --enable
balena push <device-ip> --nolive
```

`build.target` is not compatible with Livepush ([balena compose reference](https://docs.balena.io/reference/supervisor/docker-compose/)), hence `--nolive`: each push rebuilds the image on the device instead of syncing files live.

---

## 6. Viewing the Camera from a Workstation

balenaOS has no desktop, so view topics from another machine on the same network. Thanks to host networking, ROS 2 discovery works directly:

```bash
# On a ROS 2 Humble workstation
export ROS_DOMAIN_ID=42
ros2 topic list
ros2 run rqt_image_view rqt_image_view /camera/image_raw
```

---

<div align="center">

| [Previous: **04 - Service Images & Builds**](building.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **06 - IMX500 ROS 2 Publisher Node**](publisher-node.md) |
| :--- | :---: | ---: |

</div>
