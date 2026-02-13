#!/usr/bin/env bash
set -e

# Source ROS if installed by scripts
if [ -f "/opt/ros/humble/setup.bash" ]; then
  source /opt/ros/humble/setup.bash
fi

# Source workspace(s) if your scripts created them (adjust paths if needed)
if [ -f "$HOME/ros2_ws/install/setup.bash" ]; then
  source "$HOME/ros2_ws/install/setup.bash"
fi

exec "$@"
