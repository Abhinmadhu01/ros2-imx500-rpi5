# =============================================================================
# full — PyTorch (CPU), Ultralytics, ONNX Runtime and MAVProxy (ROS 2 Humble)
# =============================================================================
# Optional balena service for on-device model work. Subscribes to the camera
# service's topics over DDS, so it needs no camera access of its own.
# Ultralytics is AGPL-3.0: see THIRD_PARTY_NOTICES.md.
# =============================================================================

FROM ros:humble-ros-core

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DOMAIN_ID="42"

# Keep NumPy 1.x for every pip install (cv_bridge and apt OpenCV need it).
RUN echo 'numpy==1.26.4' > /etc/pip-constraints.txt
ENV PIP_CONSTRAINT=/etc/pip-constraints.txt

RUN apt-get update && apt-get install -y --no-install-recommends \
        ros-humble-cv-bridge \
        ros-humble-vision-msgs \
        python3-opencv python3-pip \
        build-essential cmake python3-dev libcap-dev git vim \
    && rm -rf /var/lib/apt/lists/*

# Versions below are the ones tested on the Pi 5.
RUN pip3 install --no-cache-dir torch==2.14.1 torchvision==0.29.2 \
        --index-url https://download.pytorch.org/whl/cpu

RUN pip3 install --no-cache-dir \
        numpy==1.26.4 \
        ultralytics==8.4.194 \
        onnxruntime==1.23.2 \
        mavproxy==1.8.75 \
        lap scipy matplotlib requests filelock pexpect future

# Ultralytics pulls in a pip OpenCV that would shadow the apt build ROS uses.
RUN pip3 uninstall -y opencv-python opencv-python-headless opencv-contrib-python || true

# hadolint ignore=SC1091
RUN . /opt/ros/humble/setup.sh \
    && python3 -c "\
import numpy, cv2, cv_bridge, torch, ultralytics; \
assert numpy.__version__.startswith('1.'), 'NumPy is ' + numpy.__version__; \
assert cv2.__file__.startswith('/usr/lib/python3'), 'cv2 is not the apt build: ' + cv2.__file__; \
print('OK numpy', numpy.__version__, '| cv2', cv2.__version__, '| torch', torch.__version__, '| ultralytics', ultralytics.__version__)" \
    && mkdir -p /opt/ros2-imx500-rpi5 \
    && pip3 freeze > /opt/ros2-imx500-rpi5/pip-freeze-full.txt \
    && echo "source /opt/ros/humble/setup.bash" >> /root/.bashrc

CMD ["bash"]
