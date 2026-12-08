---
name: Bug Report
about: Report an issue with the ros2-imx500-rpi5 balena fleet or image
title: "[BUG] "
labels: bug
assignees: ''
---

## Describe the Bug
A clear and concise description of what the bug is.

## Steps to Reproduce
1. Deploy: `balena push ...` / Deploy with balena button / ...
2. Variables set: `...`
3. Execute: `...`
4. See error

## Expected Behaviour
What you expected to happen.

## Actual Behaviour
What actually happened. Paste the full error output.

## Environment

**Please fill in ALL of the following** — camera issues are almost always environment-specific:

| Field | Value |
|-------|-------|
| Pi model | e.g. Raspberry Pi 5 8GB |
| balenaOS version | from the device page in the dashboard |
| Supervisor version | from the device page in the dashboard |
| Services enabled | e.g. `camera`, `uav` |
| How you deployed | Deploy with balena button / `balena push` / local mode |
| Variables set | e.g. `IMX500_MODEL=...` |

## Camera Diagnostics

Please run these in a **host OS** shell (`balena device ssh <device-uuid>`) and paste the output:

### `dmesg | grep -i -E "imx500|rp1-cfe|firmware"`
```
paste output here
```

### `ls -la /dev/video* /dev/media* /dev/v4l-subdev*`
```
paste output here
```

### Logs of the `imx500-firmware` service
```
paste output here
```

## Container Diagnostics

If you can get a shell in the container, run:

### `cam -l` (inside container)
```
paste output here
```

### `python3 -c "from picamera2 import Picamera2; print(Picamera2.global_camera_info())"`
```
paste output here
```

## Additional Context
Add any other context, screenshots, or log output.
