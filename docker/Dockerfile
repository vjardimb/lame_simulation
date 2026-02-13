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

# Create a non-root user (optional but recommended)
ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=1000
RUN groupadd --gid ${USER_GID} ${USERNAME} \
 && useradd --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
 && echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/${USERNAME} \
 && chmod 0440 /etc/sudoers.d/${USERNAME}

WORKDIR /home/${USERNAME}

ARG GIT_ACCESS_TOKEN
ARG GITHUB_USER

# Install PX4-Autopilot
COPY installation_file_PX4.sh /home/${USERNAME}/installation_file_PX4.sh
RUN chmod +x /home/${USERNAME}/installation_file_PX4.sh \
 && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}
RUN bash -lc "/home/${USERNAME}/installation_file_PX4.sh"

# Install SITL
COPY installation_file_SITL.sh /home/${USERNAME}/installation_file_SITL.sh
RUN chmod +x /home/${USERNAME}/installation_file_SITL.sh \
 && chown -R ${USERNAME}:${USERNAME} /home/${USERNAME}
RUN bash -lc "/home/${USERNAME}/installation_file_SITL.sh"


RUN echo "export PX4_AUTOPILOT_DIR=~/PX4-Autopilot/" >> ~/.bashrc && \
    echo "export GZ_VERSION=garden" >> ~/.bashrc

# # Entry point sources ROS setup and drops you into a shell or runs your command.
# COPY docker/entrypoint.sh /entrypoint.sh
# RUN sudo chmod +x /entrypoint.sh

# ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
