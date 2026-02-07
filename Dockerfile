# 使用 Humble Desktop 作为基准镜像
FROM osrf/ros:humble-desktop

# 设置环境变量，避免交互式安装时的提示
ENV DEBIAN_FRONTEND=noninteractive

# 更新源并安装网络调试工具
RUN apt-get update && apt-get install -y \
    # 基础网络工具 (ip, ping, route)
    iproute2 \
    iputils-ping \
    net-tools \
    # 流量监控 (用于验证 SHM 是否生效)
    nload \
    bmon \
    # 抓包与分析 (用于验证 Lidar 原始数据)
    tcpdump \
    tshark \
    # 网络防火墙管理 (验证隔离性)
    iptables \
    # 其他常用调试工具
    vim \
    curl \
    iperf3 \
    # 清理缓存以减小镜像体积
    && rm -rf /var/lib/apt/lists/*

# 设置默认工作目录
WORKDIR /ros2_ws

# 复制代理清理脚本和 entrypoint 脚本
COPY purify_proxy.sh /purify_proxy.sh
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /purify_proxy.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
