#!/bin/bash
# 修改默认 LAN IP 为 192.168.100.1
# 在 make defconfig 之前、feeds 安装之后执行

set -e

GEN="package/base-files/files/bin/config_generate"

if [ ! -f "$GEN" ]; then
    echo "ERROR: $GEN not found"
    exit 1
fi

echo "Before:"
grep -n '192.168.1.1' "$GEN" | head -5

# 替换默认 LAN IP
sed -i 's/192\.168\.1\.1/192.168.100.1/g' "$GEN"

echo "After:"
grep -n '192.168.100.1' "$GEN" | head -5
