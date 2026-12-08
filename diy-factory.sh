#!/bin/bash
# 方案②：让官方 OpenWrt 25.12 的 360T7 定义额外产出恩山格式的 bin
#   factory.bin    = append-ubi，带 UBI 头的原始镜像，可在 U-Boot 刷入
#   sysupgrade.bin = sysupgrade-tar，系统内升级用的 tar 包
# 必须在 make defconfig / make 之前执行。仅改 image 配方，不动 512MB/IP/插件等定制。
set -e

MK="target/linux/mediatek/image/filogic.mk"
if [ ! -f "$MK" ]; then
    echo "ERROR: $MK not found"
    exit 1
fi

python3 - "$MK" <<'PY'
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
start = s.index('define Device/qihoo_360t7-common')
end = s.index('\nendef', start)
block = s[start:end]
needle = '  IMAGES := sysupgrade.itb\n'
assert needle in block, 'IMAGES line not found in qihoo_360t7-common block'
extra = needle + (
    '  IMAGES += factory.bin sysupgrade.bin\n'
    '  IMAGE/factory.bin := append-ubi\n'
    '  IMAGE/sysupgrade.bin := sysupgrade-tar | append-metadata\n'
)
block2 = block.replace(needle, extra, 1)
open(p, 'w', encoding='utf-8').write(s[:start] + block2 + s[end:])
print('patched Device/qihoo_360t7-common: +factory.bin +sysupgrade.bin')
PY

echo "=== 验证 ==="
sed -n '/define Device\/qihoo_360t7-common/,/^endef/p' "$MK" | grep -E "IMAGES|IMAGE/factory|IMAGE/sysupgrade"
