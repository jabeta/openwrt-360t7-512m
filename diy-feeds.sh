#!/bin/bash
# 添加第三方 feed：SSR-Plus / EasyMesh / Vantage 主题
# 在 scripts/feeds update 之前执行

set -e

# 移除可能存在的旧条目
sed -i '/helloworld/d; /easymesh/d; /vantage/d' feeds.conf.default

echo "src-git helloworld https://github.com/fw876/helloworld.git" >> feeds.conf.default
echo "src-git easymesh https://github.com/kenzok78/luci-app-easymesh.git;main" >> feeds.conf.default
echo "src-git vantage https://github.com/anothaDev/luci-theme-vantage.git;main" >> feeds.conf.default

echo "=== feeds.conf.default ==="
cat feeds.conf.default

./scripts/feeds update -a
./scripts/feeds install -a

echo "=== 关键包可用性检查 ==="
find package/feeds -maxdepth 2 -type d \( \
  -name 'luci-app-ssr-plus' -o \
  -name 'luci-app-easymesh' -o \
  -name 'luci-theme-vantage' -o \
  -name 'luci-app-vantage' \) 2>/dev/null | sort
