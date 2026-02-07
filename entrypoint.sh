#!/bin/bash
set -e

# 1. 首先执行代理清理（确保网络环境纯净）
/purify_proxy.sh

# 2. 然后设置 ROS 环境
source "/opt/ros/humble/setup.bash"

# 3. 执行用户命令
exec "$@"
