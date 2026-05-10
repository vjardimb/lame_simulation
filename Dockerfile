FROM osrf/ros:humble-desktop

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Brussels
ENV QT_X11_NO_MITSHM=1


# Basic dependencies you almost always need for install scripts
RUN apt-get update && apt-get install -y \
    sudo \
    curl \
    wget \
    ca-certificates \
    gnupg \
    lsb-release \
    git \
    python3 \
    python3-pip \
    build-essential \
    cmake \
    pkg-config \
    bash \
    libsdl1.2-dev \
    ros-humble-plotjuggler-ros \
    && rm -rf /var/lib/apt/lists/*

ARG GIT_ACCESS_TOKEN
ARG GITHUB_USER

# Install PX4-Autopilot
COPY ./installation_file_PX4.sh root/installation_file_PX4.sh
RUN chmod +x root/installation_file_PX4.sh
RUN bash -lc "~/installation_file_PX4.sh"

# Install SITL
COPY ./installation_file_SITL.sh root/installation_file_SITL.sh
RUN chmod +x root/installation_file_SITL.sh
RUN bash -lc "~/installation_file_SITL.sh"


RUN echo "export PX4_AUTOPILOT_DIR=~/PX4-Autopilot/" >> ~/.bashrc && \
    echo "export GZ_VERSION=garden" >> ~/.bashrc && \
    echo ". ~/ws/install/setup.bash" >> ~/.bashrc && \
    echo "alias cb='colcon build'" >> ~/.bashrc && \
    echo "alias sim='ros2 launch simulator simulation.launch.py'" >> ~/.bashrc && \
    echo "alias controller='ros2 launch lame_controller lame_follower_py.launch.py'" >> ~/.bashrc
    
CMD ["bash"]
