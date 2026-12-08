# Contributing to ros2-imx500-rpi5

Thank you for your interest in improving this project!

## Submitting Issues
- Check the [Troubleshooting Guide](docs/troubleshooting.md) first.
- When opening a bug report, please include your balenaOS and Supervisor versions (shown on the device page in the balenaCloud dashboard) and the logs of both services.

## Development Workflow
1. Fork the repo and create a feature branch (`git checkout -b feature/amazing-feature`).
2. Make your edits and ensure the fleet builds cleanly (`balena build --deviceType raspberrypi5 --arch aarch64`, or `balena push` to a test fleet). Each service lives in its own directory (`camera/`, `uav/`, `full/`, `swarm/`, `imx500-firmware/`) with its own `Dockerfile`.
3. Test camera detection on a physical Raspberry Pi 5 running balenaOS.
4. Commit your changes and open a Pull Request.

