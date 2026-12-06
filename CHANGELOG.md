# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- README pull commands now list `:latest` explicitly and note the Raspberry Pi 5 / `linux/arm64` requirement.

### Fixed
- `latest` pointed at the `uav` or `swarm` image instead of `base`: `docker/metadata-action` adds `latest` automatically to every step that has a `type=semver` tag. All metadata steps now set `flavor: latest=false`; only the `base` step sets `latest` explicitly.

## [1.2.1] - 2026-12-04

### Added
- Docker Hub mirror in `.github/workflows/build.yml`: every image the workflow builds is pushed to both GHCR and `<DOCKERHUB_USERNAME>/ros2-imx500-rpi5` (needs the repository variable `DOCKERHUB_USERNAME` and the secret `DOCKERHUB_TOKEN`).
- `scripts/gen-env.sh` helper to generate `.env` with the host kernel's `VIDEO4LINUX_MAJOR`, `MEDIA_MAJOR`, and `DMA_HEAP_MAJOR` for `docker compose`, plus a host IMX500 firmware check in `scripts/doctor.sh`.

### Changed
- `docker-compose.yml` now requires `VIDEO4LINUX_MAJOR`, `MEDIA_MAJOR`, and `DMA_HEAP_MAJOR` from `.env` (no silent defaults) and fails with a clear message if `.env` has not been generated.
- Made the `build-swarm` job in `.github/workflows/build.yml` manual (`workflow_dispatch` only) instead of running on every `v*` tag.
- Reworded the host model check in `scripts/doctor.sh` to note that host models are optional since the default `.rpk` is bundled in the image.

### Fixed
- Publisher now captures `RGB888` (B,G,R in memory) so `/camera/image_raw` published as `bgr8` has correct colours; red and blue were previously swapped.
- Removed inline `#` comments after `\` line continuations in the manual `docker run` example in `docs/running.md` so it can be pasted cleanly, and fixed `docs/building.md` to say `linux/arm64`.

## [1.2.0] - 2026-12-02

### Added
- `swarm` Docker image target (`FROM uav AS swarm`) cloning `ArduPilot/ardupilot` (`Copter-4.6.3`), installing official SITL prerequisites via `Tools/environment_install/install-prereqs-ubuntu.sh`, and pre-building `arducopter` SITL (`./waf configure --board sitl && ./waf copter`).
- `build-swarm` job and `build_swarm` manual input in `.github/workflows/build.yml`, plus `ros2-imx500-swarm` service in `docker-compose.yml` and documentation updates.

### Changed
- Set default `ROS_DOMAIN_ID=42` across all container targets (`Dockerfile`, `entrypoint.sh`, `bashrc`, `run.sh`, `docker-compose.yml`) so containers discover each other automatically without colliding with domain `0` nodes.

### Fixed
- Installed `bzip2` in the `uav` `Dockerfile` stage and invoked `geographiclib-get-*` directly with a `test -r /usr/share/GeographicLib/geoids/egm96-5.pgm` build check, fixing a silent unpacking failure in upstream `install_geographiclib_datasets.sh` (`tar: bzip2: Cannot exec`).

## [1.1.0] - 2026-12-01

### Added
- Bundled the default MIT-licensed `imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk` model in the `base` image via a throwaway `imx500-model` stage pinned to `MODEL_COMMIT` and verified with `MODEL_SHA256`, along with `/usr/share/doc/ros2-imx500-rpi5/licenses/imx500-models-LICENSE.txt` and build-time verification.
- Optional read-only `/usr/share/imx500-models` host mount in `run.sh` (only when `imx500_network_ssd_mobilenetv2_fpnlite_320x320_pp.rpk` exists on the host, so it cannot hide the bundled model).
- Host-only container guard and host default `.rpk` check in `scripts/doctor.sh`.
- "Use a Different Model" section, first-run 20–30 s SPI flash note, two-image hero, and third-party license clarification in `README.md`.
- Bundled model, COCO dataset (CC BY 4.0), and `uav`/`full` package licenses in `THIRD_PARTY_NOTICES.md`.
- Container trust model documentation and GitHub private security advisory route in `SECURITY.md`.
- CI lint workflow (`.github/workflows/ci.yml`), `scripts/check_md_links.py`, `.github/dependabot.yml`, `.github/PULL_REQUEST_TEMPLATE.md`, and `CHANGELOG.md`.

### Changed
- Updated `README.md` Quick Start to three explicit clone-first steps (`git clone --branch <release-tag>`, `cd`, `./scripts/doctor.sh` + `./run.sh`).
- Updated `.github/workflows/build.yml` to set lowercase `IMAGE=ghcr.io/${GITHUB_REPOSITORY,,}`.
- Replaced `icod@<pi-ip>` placeholder with `<user>@<pi-ip>` in `docs/model-conversion.md` and clarified static cgroup major note in `docker-compose.yml`.
- Suppressed first-shell Ubuntu `sudo` hint for the `ros` user in `Dockerfile`.

### Removed
- Unused `docs/images/hardware.jpeg` image.

## [1.0.0] - 2026-11-13

### Added
- Multi-stage `Dockerfile` (`libcamera-build`, `base`, `uav`, `full`) for `linux/arm64` with source-built Raspberry Pi `libcamera` and `picamera2`.
- Multi-threaded 30 FPS ROS 2 publisher (`scripts/imx500_publisher.py`) and probe example (`examples/imx500_probe.py`).
- Host diagnostic tool (`scripts/doctor.sh`), dynamic cgroup container launcher (`run.sh`), `docker-compose.yml`, and documentation suite under `docs/`.
- GitHub Actions GHCR build workflow (`.github/workflows/build.yml`).
