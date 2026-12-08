# =============================================================================
# imx500-firmware — IMX500 sensor firmware for balenaOS
# =============================================================================
# balenaOS already ships the imx500 kernel driver, but not the two firmware
# files it requests when a stream with a neural network starts
# (imx500_loader.fpk and imx500_firmware.fpk). The rootfs is read-only, so this
# one-shot service copies them into balena's extra-firmware volume, which
# balenaOS adds to the kernel firmware search path:
#   https://docs.balena.io/learn/develop/extra-firmware/
#
# The firmware is Raspberry Pi's "imx500-firmware" package ("All rights
# reserved"). It is downloaded from the Raspberry Pi apt repository at build
# time and checked against a pinned SHA256. It is never stored in this
# repository: do not publish images built from this Dockerfile.
# =============================================================================

FROM debian:trixie-20261123-slim AS fetch

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# From https://archive.raspberrypi.com/debian/dists/trixie/main/binary-arm64/Packages.gz
ARG FW_VERSION=0.FF23+3
ARG FW_SHA256=cd69ff7acc1088bda140c45efde899d5ec66755fd962e91a7cdaf7cf5613d06b

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl \
    && curl -fsSL \
        "https://archive.raspberrypi.com/debian/pool/main/i/imx500-firmware/imx500-firmware_${FW_VERSION}_all.deb" \
        -o /tmp/imx500-firmware.deb \
    && echo "${FW_SHA256}  /tmp/imx500-firmware.deb" | sha256sum -c - \
    && dpkg-deb -x /tmp/imx500-firmware.deb /tmp/fw \
    && mkdir -p /firmware \
    && cp /tmp/fw/usr/lib/firmware/imx500_loader.fpk /tmp/fw/usr/lib/firmware/imx500_firmware.fpk /firmware/ \
    && rm -rf /var/lib/apt/lists/*

FROM alpine:3.24.4

COPY --from=fetch /firmware/ /opt/imx500-firmware/
COPY install-firmware.sh /usr/local/bin/install-firmware.sh

CMD ["/bin/sh", "/usr/local/bin/install-firmware.sh"]
