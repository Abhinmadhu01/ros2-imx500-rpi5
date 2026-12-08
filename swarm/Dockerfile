# =============================================================================
# swarm — official ArduPilot SITL for multi-drone simulation (ROS 2 Humble)
# =============================================================================
# Optional balena service. Pair it with the uav service: MAVROS there can
# connect to SITL here over UDP, as both use host networking.
# ArduPilot is GPL-3.0: see THIRD_PARTY_NOTICES.md.
# =============================================================================

FROM ros:humble-ros-core

ARG USERNAME=ros
ARG USER_UID=1000
ARG ARDUPILOT_TAG=Copter-4.6.3

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DOMAIN_ID="42"

RUN apt-get update && apt-get install -y --no-install-recommends \
        sudo ca-certificates git lsb-release python3-pip \
    && rm -rf /var/lib/apt/lists/*

# ArduPilot's prereqs script rejects EUID=0 and uses sudo internally, so it runs
# as a non-root user with passwordless sudo.
RUN useradd -s /bin/bash --uid ${USER_UID} -m ${USERNAME} \
    && echo "${USERNAME} ALL=(root) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME} \
    && usermod -aG dialout ${USERNAME} \
    && echo "source /opt/ros/humble/setup.bash" >> /home/${USERNAME}/.bashrc

USER ${USERNAME}
RUN git clone --branch "${ARDUPILOT_TAG}" --depth 1 \
        --recurse-submodules --shallow-submodules \
        https://github.com/ArduPilot/ardupilot.git "/home/${USERNAME}/ardupilot"

WORKDIR /home/${USERNAME}/ardupilot

RUN USER="${USERNAME}" \
    PIP_NO_CACHE_DIR=1 \
    AP_DOCKER_BUILD=1 \
    DO_AP_STM_ENV=0 \
    SKIP_AP_COV_ENV=1 \
    SKIP_AP_GIT_CHECK=1 \
    Tools/environment_install/install-prereqs-ubuntu.sh -y \
    && ./waf configure --board sitl \
    && ./waf copter \
    && if command -v ccache >/dev/null 2>&1; then ccache -C; fi

USER root
RUN rm -rf /var/lib/apt/lists/*
USER ${USERNAME}

ENV PATH="/home/${USERNAME}/ardupilot/Tools/autotest:/home/${USERNAME}/.local/bin:${PATH}"

RUN test -x "/home/${USERNAME}/ardupilot/build/sitl/bin/arducopter" \
    && sim_vehicle.py --help >/dev/null \
    && echo "OK: ArduPilot SITL (${ARDUPILOT_TAG}) ready"

WORKDIR /home/${USERNAME}
CMD ["bash"]
