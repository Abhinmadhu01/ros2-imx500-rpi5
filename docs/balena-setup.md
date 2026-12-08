# balena Device Setup Guide

`ros2-imx500-rpi5` deploys to a Raspberry Pi 5 running [balenaOS](https://www.balena.io/os), managed from [balenaCloud](https://www.balena.io/cloud). There is no host OS to install packages on, no `config.txt` to edit and no launcher script to run: the fleet configuration in [`balena.yml`](../balena.yml) and [`docker-compose.yml`](../docker-compose.yml) covers all of it.

---

## 1. What balena Handles for You

| Requirement | Before (Raspberry Pi OS + Docker) | On balena |
| :--- | :--- | :--- |
| **Kernel driver** (`imx500`, PiSP, RP1 CFE) | Raspberry Pi OS kernel | Built into balenaOS for `raspberrypi5` (`CONFIG_VIDEO_IMX500=m` from [`bcm2712_defconfig`](https://github.com/balena-os/balena-raspberrypi/blob/master/layers/meta-balena-raspberrypi/recipes-kernel/linux/linux-raspberrypi_6.12.inc)) |
| **Camera overlay** | Edit `/boot/firmware/config.txt` | `BALENA_HOST_CONFIG_camera_auto_detect=1`, set by [`balena.yml`](../balena.yml) ([config.txt variables](https://docs.balena.io/reference/os/advanced/)) |
| **Sensor firmware** (`imx500_loader.fpk`, `imx500_firmware.fpk`) | `sudo apt install imx500-all` | The [`imx500-firmware`](../imx500-firmware/Dockerfile) service, through balena's [extra-firmware](https://docs.balena.io/learn/develop/extra-firmware/) volume |
| **Device access** (dynamic `media` / `dma_heap` majors) | `run.sh` or `gen-env.sh` after every reboot | `privileged: true` on the camera service ([why](devices.md)) |
| **udev database** | Bind-mount `/run/udev` | `udevd` started inside the container by [`entrypoint.sh`](../camera/entrypoint.sh) |
| **Start on boot, restart on failure** | `docker compose up -d` by hand | The balena Supervisor (`restart: always` by default) |
| **Updates** | `git pull` and rebuild on the Pi | `balena push`, or a new commit for a Deploy-with-balena fleet |

---

## 2. Create the Fleet

### Option A: Deploy with balena (no tools needed)

Click the button in the [README](../README.md#quick-start). balenaCloud creates a `raspberrypi5` fleet, builds the release from this repository on balena's builders, and pre-fills the variables from [`balena.yml`](../balena.yml).

### Option B: balena CLI

Install the [balena CLI](https://docs.balena.io/reference/balena-cli/latest/), then:

```bash
balena login
balena fleet create ros2-imx500 --type raspberrypi5
balena env set BALENA_HOST_CONFIG_camera_auto_detect 1 --fleet ros2-imx500
balena push ros2-imx500
```

`balena push` sends the source to balena's native `aarch64` builders. The first build compiles `libcamera` from source and takes a while. Later builds reuse the cache.

> [!NOTE]
> `balena push` does not apply the variables in `balena.yml` (only the Deploy button does), which is why the `camera_auto_detect` config variable is set explicitly above.

---

## 3. Add a Device

1. In the fleet dashboard, click **Add device**, choose **Raspberry Pi 5**, and download the balenaOS image.
2. Flash it to an SD card or NVMe drive with [balenaEtcher](https://etcher.balena.io/).
3. Connect the AI Camera to **CAM0** (see [Hardware & Avionics Setup](hardware.md)) and power on.

The device appears in the dashboard, downloads the release and starts both services.

---

## 4. First Boot

1. `imx500-firmware` copies the two IMX500 firmware files into the `extra-firmware` volume and asks the Supervisor to **reboot the device once**. This happens on the first install only. Set `IMX500_FIRMWARE_REBOOT=0` if you would rather reboot yourself.
2. After the reboot, `camera` starts the publisher. On the first start with a model, the IMX500 flashes the network weights to its onboard SPI flash, which takes **20–30 s** with `0.0 fps` reported. Later starts take under 1 second.

Check the **Logs** panel in the dashboard, or from the CLI:

```bash
balena device logs <device-uuid> --service camera --tail
```

Expected output once streaming:

```text
IMX500 Publisher ready | 640x480 @ 30fps | class=0 (person) | model=imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk
IMX500 camera active: receiving frames and AI inference.
```

---

## 5. Verify the Camera

Open a shell in the `camera` service from the dashboard **Terminal**, or:

```bash
balena device ssh <device-uuid> camera
```

Then, inside the container:

```bash
cam -l
ros2 topic hz /camera/image_raw
ros2 topic echo /detections --once
```

`cam -l` should list `imx500 [4056x3040]`. If it doesn't, see [Troubleshooting](troubleshooting.md#5-camera-not-detected).

---

<div align="center">

| [Previous: **Master Overview**](../README.md) | [**Documentation Roadmap**](../README.md#documentation-roadmap) | [Next: **02 - Hardware & Avionics Setup**](hardware.md) |
| :--- | :---: | ---: |

</div>
