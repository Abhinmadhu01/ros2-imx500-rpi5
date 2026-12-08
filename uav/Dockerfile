# =============================================================================
# uav — MAVROS, AprilTag and GStreamer streaming tools (ROS 2 Humble)
# =============================================================================
# Optional balena service. Talks to the camera service over DDS
# (/camera/image_raw, /detections) and to the flight controller over MAVLink.
# Set MAV_DEVICE and LAPTOP_IP as fleet or device variables.
# =============================================================================

FROM ros:humble-ros-core

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

ENV LAPTOP_IP=""
ENV MAV_DEVICE="/dev/ttyACM0:921600"
ENV ROS_DOMAIN_ID="42"

RUN apt-get update && apt-get install -y --no-install-recommends \
        ros-humble-mavros \
        ros-humble-mavros-extras \
        ros-humble-apriltag-ros \
        ros-humble-v4l2-camera \
        ros-humble-usb-cam \
        python3-pip \
        ffmpeg \
        gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good \
        gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
        gstreamer1.0-x gstreamer1.0-alsa gstreamer1.0-gl \
        x11-utils x11-xserver-utils libgl1-mesa-dri \
        bzip2 wget \
    && rm -rf /var/lib/apt/lists/*

# GeographicLib datasets (MAVROS GPS). Call geographiclib-get-* directly so a
# failed SourceForge download stops the build instead of failing silently.
RUN geographiclib-get-geoids egm96-5 \
    && geographiclib-get-gravity egm96 \
    && geographiclib-get-magnetic emm2015

RUN pip3 install --no-cache-dir pymavlink \
    && echo "source /opt/ros/humble/setup.bash" >> /root/.bashrc

# hadolint ignore=SC1091
RUN . /opt/ros/humble/setup.sh \
    && gst-inspect-1.0 x264enc h264parse flvmux rtmp2sink > /dev/null \
    && echo "OK: RTMP GStreamer plugins present" \
    && test -r /usr/share/GeographicLib/geoids/egm96-5.pgm \
    && echo "OK: GeographicLib egm96-5 geoid dataset present"

CMD ["bash"]
