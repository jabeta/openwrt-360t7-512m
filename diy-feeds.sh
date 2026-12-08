#!/bin/bash
# 添加第三方 feed：SSR-Plus / Vantage 主题
# easymesh 不用 feed（其单包仓库结构会让 scripts/feeds 解析崩溃），改为直接克隆到 package/
# 在 make defconfig 之前执行

set -e

# 移除旧条目（包括有 bug 的 easymesh feed）
sed -i '/helloworld/d; /easymesh/d; /vantage/d' feeds.conf.default

# 标准 feed：SSR-Plus + Vantage
echo "src-git helloworld https://github.com/fw876/helloworld.git" >> feeds.conf.default
echo "src-git vantage https://github.com/anothaDev/luci-theme-vantage.git;main" >> feeds.conf.default

echo "=== feeds.conf.default ==="
cat feeds.conf.default

./scripts/feeds update -a
./scripts/feeds install -a

# easymesh 直接克隆到 package 目录，绕开 scripts/feeds 的解析 bug
rm -rf package/luci-app-easymesh
git clone --depth 1 https://github.com/kenzok78/luci-app-easymesh.git package/luci-app-easymesh
rm -rf package/luci-app-easymesh/.git

echo "=== 关键包可用性检查 ==="
find package/feeds -maxdepth 2 -type d \( \
  -name 'luci-app-ssr-plus' -o \
  -name 'luci-theme-vantage' -o \
  -name 'luci-app-vantage' \) 2>/dev/null | sort
ls -d package/luci-app-easymesh 2>/dev/null && echo "easymesh OK"
