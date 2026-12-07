#!/bin/bash
# 360T7 512MB RAM 魔改版适配
# 在 make defconfig 之前执行，修改 DTS 内存节点 256MB -> 512MB

DTS="target/linux/mediatek/dts/mt7981b-qihoo-360t7-common.dtsi"

if [ ! -f "$DTS" ]; then
    echo "ERROR: $DTS not found"
    exit 1
fi

echo "Before:"
grep -A2 'memory@40000000' "$DTS" || grep -A2 'memory {' "$DTS"

# 0x10000000 = 256MB, 0x20000000 = 512MB
sed -i 's/0 0x40000000 0 0x10000000/0 0x40000000 0 0x20000000/g' "$DTS"

echo "After:"
grep -A2 'memory@40000000' "$DTS" || grep -A2 'memory {' "$DTS"

# 可选：增大 tmpfs / overlay 相关调整（512MB 下更从容）
# 在 config.seed 里加 CONFIG_TARGET_ROOTFS_PARTSIZE=104 已经够用
