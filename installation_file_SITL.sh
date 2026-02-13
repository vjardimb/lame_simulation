#!/bin/bash

# Define color codes for better readability
GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print messages
print_info() {
    echo -e "${CYAN}$1${NC}"
}

print_success() {
    echo -e "${GREEN}$1${NC}"
}

print_error() {
    echo -e "${RED}$1${NC}"
}

# Function to check command success
check_success() {
    if [ $? -ne 0 ]; then
        print_error "$1"
        exit 1
    fi
}

# Function to install a package if not already installed
install_package() {
    if dpkg -s "$1" &> /dev/null; then
        print_success "$1 is already installed."
    else
        print_info "Installing $1..."
        sudo apt install -y "$1"
        check_success "Failed to install $1."
        print_success "$1 installed successfully."
    fi
}

# source ROS 2 Humble setup
print_info "Sourcing ROS 2 Humble setup..."
source /opt/ros/humble/setup.bash
check_success "Failed to source ROS 2 Humble setup."

# Configure git to use GitHub credentials from environment variables
if [[ -n "${GITHUB_USER:-}" && -n "${GIT_ACCESS_TOKEN:-}" ]]; then
  git config --global url."https://${GITHUB_USER}:${GIT_ACCESS_TOKEN}@github.com/".insteadOf "https://github.com/"
else
  echo "ERROR: missing GITHUB_USER / GIT_ACCESS_TOKEN"
  exit 1
fi

cd ~

# Install QGroundControl dependencies
print_info "Installing QGroundControl dependencies..."
sudo usermod -a -G dialout $USER
sudo apt-get remove modemmanager -y
install_package "gstreamer1.0-plugins-bad"
install_package "gstreamer1.0-libav"
install_package "gstreamer1.0-gl"
install_package "libfuse2"
install_package "libxcb-xinerama0"
install_package "libxkbcommon-x11-0"
install_package "libxcb-cursor0"
install_package "ca-certificates"
install_package "curl"

print_success "QGC, and PX4 firmware installation completed."

# Make QGroundControl executable
print_info "Downloading QGroundControl AppImage..."
curl -fsSL -o ~/QGroundControl.AppImage \
    https://d176tv9ibo4jno.cloudfront.net/latest/QGroundControl-x86_64.AppImage

print_info "Making QGroundControl executable..."
chmod +x ~/QGroundControl.AppImage
check_success "Failed to make QGroundControl executable."

# Install Micro-XRCE-DDS-Agent
print_info "Cloning and installing Micro-XRCE-DDS-Agent..."
if [ -d "Micro-XRCE-DDS-Agent" ]; then
    print_info "Micro-XRCE-DDS-Agent repository already exists."
else
    git clone https://github.com/eProsima/Micro-XRCE-DDS-Agent.git
    check_success "Failed to clone Micro-XRCE-DDS-Agent repository."
fi

cd Micro-XRCE-DDS-Agent
git checkout tags/v2.4.3
mkdir -p build && cd build
cmake ..
check_success "CMake configuration for Micro-XRCE-DDS-Agent failed."
make
check_success "Failed to build Micro-XRCE-DDS-Agent."
sudo make install
check_success "Failed to install Micro-XRCE-DDS-Agent."
sudo ldconfig /usr/local/lib/
check_success "Failed to update library cache."

mkdir -p ~/ws/src

# Clone and configure px4_msgs
print_info "Cloning px4_msgs to ~/ws/src directory..."
cd ~/ws/src
if [ -d "px4_msgs" ]; then
    print_info "px4_msgs repository already exists."
else
    git clone https://github.com/PX4/px4_msgs.git
    check_success "Failed to clone px4_msgs repository."
fi

# Replace default messages with PX4-Autopilot messages
print_info "Replacing default px4_msgs with PX4-Autopilot messages..."
rm -f ~/ws/src/px4_msgs/msg/*.msg
cp ~/PX4-Autopilot/msg/*.msg ~/ws/src/px4_msgs/msg/
check_success "Failed to replace default px4_msgs messages."

# Clone px4_ros_com repository
print_info "Cloning px4_ros_com repository..."
if [ -d "px4_ros_com" ]; then
    print_info "px4_ros_com repository already exists."
else
    git clone -b release/v1.14 https://github.com/PX4/px4_ros_com.git
    check_success "Failed to clone px4_ros_com repository."
fi

# Compile the workspace again
print_info "Compiling the workspace with px4_ros_com..."
cd ~/ws
colcon build
check_success "Failed to compile the workspace with px4_ros_com."

# Install ros_gz_bridge
print_info "Installing ros_gz_bridge..."
cd ~/ws/src
if [ -d "ros_gz" ]; then
    print_info "ros_gz repository already exists."
else
    git clone https://github.com/gazebosim/ros_gz.git -b humble
    check_success "Failed to clone ros_gz repository."
fi

# Set environment variable and install dependencies
print_info "Setting GZ_VERSION and installing dependencies..."
cd ~/ws
export GZ_VERSION=garden
sudo rosdep init
rosdep update
rosdep install -r --from-paths src -i -y --rosdistro humble
check_success "Failed to install rosdep dependencies."
export MAKEFLAGS="-j 1"
colcon build --parallel-workers=1 --executor sequential
check_success "Failed to compile ros_gz_bridge."

# Source the workspace setup
print_info "Sourcing the workspace setup..."
source install/setup.bash
check_success "Failed to source the workspace setup."

echo "source ~/ws/install/setup.bash" >> ~/.bashrc

# Clean up git credentials
git config --global --unset-all url."https://${GITHUB_USER}:${GIT_ACCESS_TOKEN}@github.com/".insteadOf || true

print_success "All installations and setups completed successfully!"