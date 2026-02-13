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

# Update and install locales
print_info "Updating package list and installing locales..."
sudo apt update && sudo apt install locales
check_success "Failed to install locales."

# Clone the PX4-Autopilot repository
print_info "Cloning PX4-Autopilot repository..."
if [ -d "PX4-Autopilot" ]; then
    print_info "PX4-Autopilot repository already exists."
else
    git clone https://github.com/polimi-saslab/4DDS-Autopilot.git ~/PX4-Autopilot
    check_success "Failed to clone PX4-Autopilot repository."
fi

# Load submodules, fetch the used tag, and install the toolchain
cd ~/PX4-Autopilot/
print_info "Setting up PX4-Autopilot..."
make submodulesclean
git remote add upstream https://github.com/PX4/PX4-Autopilot.git
git fetch upstream tag v1.14.3 --no-tags
check_success "Failed to fetch upstream tag."

bash ./Tools/setup/ubuntu.sh
check_success "Failed to run the PX4 setup script."
# Build PX4 firmware
print_info "Building PX4 firmware..."
git reset --hard 7dc60eade5c323f7377f2edcda0ca7f0d80f08ef
make px4_sitl
check_success "Failed to build PX4 firmware."

# Clean up git credentials
git config --global --unset-all url."https://${GITHUB_USER}:${GIT_ACCESS_TOKEN}@github.com/".insteadOf || true

print_success "All installations and setups completed successfully!"