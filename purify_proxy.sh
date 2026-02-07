#!/bin/bash
#
# purify_proxy.sh - 彻底清理系统代理设置
# 在容器启动时运行，确保没有遗留的代理配置干扰网络
#

set -e

echo "[Proxy Cleanup] Starting proxy environment cleanup..."

# 1. 清理环境变量中的代理设置
PROXY_VARS=(
    "http_proxy"
    "https_proxy"
    "HTTP_PROXY"
    "HTTPS_PROXY"
    "ftp_proxy"
    "FTP_PROXY"
    "no_proxy"
    "NO_PROXY"
    "all_proxy"
    "ALL_PROXY"
    "socks_proxy"
    "SOCKS_PROXY"
)

for var in "${PROXY_VARS[@]}"; do
    if [ -n "${!var}" ]; then
        echo "[Proxy Cleanup] Unsetting $var"
        unset "$var"
    fi
done

# 2. 清理 apt 代理配置
APT_PROXY_FILE="/etc/apt/apt.conf.d/proxy.conf"
if [ -f "$APT_PROXY_FILE" ]; then
    echo "[Proxy Cleanup] Removing apt proxy config: $APT_PROXY_FILE"
    rm -f "$APT_PROXY_FILE"
fi

# 3. 清理环境中的 Acquire::http::Proxy 设置
if grep -q "Acquire::http::Proxy" /etc/apt/apt.conf 2>/dev/null; then
    echo "[Proxy Cleanup] Cleaning apt.conf proxy settings"
    sed -i '/Acquire::http::Proxy/d' /etc/apt/apt.conf 2>/dev/null || true
fi

# 4. 清理 yum/dnf 代理 (如果存在)
for YUM_CONF in "/etc/yum.conf" "/etc/dnf/dnf.conf"; do
    if [ -f "$YUM_CONF" ]; then
        echo "[Proxy Cleanup] Cleaning $YUM_CONF proxy settings"
        sed -i '/^proxy=/d' "$YUM_CONF" 2>/dev/null || true
        sed -i '/^http_proxy=/d' "$YUM_CONF" 2>/dev/null || true
        sed -i '/^https_proxy=/d' "$YUM_CONF" 2>/dev/null || true
    fi
done

# 5. 清理 curl/wget 默认代理配置
for CURL_CONF in "/root/.curlrc" "/etc/curlrc"; do
    if [ -f "$CURL_CONF" ]; then
        echo "[Proxy Cleanup] Cleaning curl proxy config: $CURL_CONF"
        sed -i '/^proxy=/d' "$CURL_CONF" 2>/dev/null || true
    fi
done

WGETRC="/etc/wgetrc"
if [ -f "$WGETRC" ]; then
    echo "[Proxy Cleanup] Cleaning wget proxy config: $WGETRC"
    sed -i '/^http_proxy/d' "$WGETRC" 2>/dev/null || true
    sed -i '/^https_proxy/d' "$WGETRC" 2>/dev/null || true
    sed -i '/^ftp_proxy/d' "$WGETRC" 2>/dev/null || true
    sed -i '/^use_proxy/d' "$WGETRC" 2>/dev/null || true
fi

# 6. 清理 git 代理设置
GIT_PROXY=$(git config --global http.proxy 2>/dev/null || true)
if [ -n "$GIT_PROXY" ]; then
    echo "[Proxy Cleanup] Unsetting git http.proxy: $GIT_PROXY"
    git config --global --unset http.proxy 2>/dev/null || true
    git config --global --unset https.proxy 2>/dev/null || true
fi

# 7. 导出空的代理变量（确保子进程也不会继承代理）
export http_proxy=""
export https_proxy=""
export HTTP_PROXY=""
export HTTPS_PROXY=""
export ftp_proxy=""
export FTP_PROXY=""
export all_proxy=""
export ALL_PROXY=""
export socks_proxy=""
export SOCKS_PROXY=""

echo "[Proxy Cleanup] Proxy cleanup completed. Network is clean."
