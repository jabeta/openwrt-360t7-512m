# OpenWrt 25.12 定制固件 — Qihoo 360T7（512MB 内存版）

## 这套文件做什么

用 GitHub Actions 免费编译 OpenWrt 官方 `openwrt-25.12` 分支（内核 6.12.120）的 360T7 固件。
不依赖 openwrt.ai，无验证码、不限次。

## 本次定制内容

| 项目 | 值 |
|---|---|
| 设备 | Qihoo 360T7，512MB 内存魔改版 |
| 分支 | 官方 `openwrt-25.12`，内核 6.12.120 |
| 默认 LAN IP | `192.168.100.1` |
| IPv6 | 启用（odhcp6c + odhcpd-ipv6only + luci-proto-ipv6） |
| 主题 | `luci-theme-vantage` + `luci-app-vantage` 仪表盘 |
| 插件 | `luci-app-easymesh`（batman-adv / 开源 mt76 版）+ `luci-app-ssr-plus` |
| 引导区 | 不覆盖 BL2/FIP，只产出 sysupgrade.itb |

## 使用方法

1. 在 GitHub 新建一个 **公开仓库**（例如 `openwrt-360t7-512m`），不要勾选 README/license。
2. 把本目录里的全部文件（含 `.github` 隐藏目录）上传到仓库根目录。
3. 仓库 Settings → Actions → General → Workflow permissions → 选 **Read and write permissions** → 保存。
4. 进入 Actions 标签页 → 左侧选 `Build OpenWrt 25.12 for Qihoo 360T7` → 点 **Run workflow**。
5. 等 2~3 小时，编译完成后在本次运行的 **Artifacts** 里下载 `openwrt-25.12-360t7-512m`。

## 文件说明

- `.github/workflows/build.yml` — 工作流主文件
- `config.seed` — 机型和插件配置（标准 OpenWrt `.config` 格式）
- `diy-512m.sh` — 512MB 内存 DTS 补丁（256MB → 512MB）
- `diy-feeds.sh` — 添加第三方 feed（helloworld / easymesh / vantage）
- `diy-ip.sh` — 改默认 LAN IP 为 192.168.100.1

## 改定制内容

编辑 `config.seed` 增删 `CONFIG_PACKAGE_xxx=y` 行，改完提交再 Run workflow。
注意 SSR-Plus 依赖 helloworld feed，easymesh 依赖 batman-adv 相关包，
Vantage 依赖 vantage feed，这些都在 `diy-feeds.sh` 里。

## 512MB 内存魔改版说明

`diy-512m.sh` 编译前自动把 DTS 内存节点从 256MB（0x10000000）改为 512MB（0x20000000）。

**重要 — 引导区风险**：魔改颗粒如果跑不了官方 BL2 默认的 2133MHz，刷入官方
`preloader.bin` / `bl31-uboot.fip` 会导致无法启动（串口显示 `EMI detected dram size: 0MB`），
需要换成 1600MHz 版本的 BL2/FIP。

因此本项目**只产出 sysupgrade.itb**，用于在你现有能正常启动的系统里升级，不覆盖 BL2/FIP。

## 刷机要点（360T7）

- 用 `sysupgrade.itb` 直接在现有 OpenWrt 的「系统 → 备份/升级」里升级，保留现有引导。
- 升级后管理地址变为 `192.168.100.1`（电脑需同网段，如 `192.168.100.x`）。
- 如果需要从原厂首次刷入或救砖：接 UART（3.3V，115200）进 failsafe，
  `mount_root` → `fw_setenv bootmenu_delay 3` → 重启，**先备份所有 mtd 分区**（NMBM 禁用），
  再按你的引导情况刷 BL2/FIP、TFTP 加载 recovery、最后 sysupgrade。
- 注意：如果 `192.168.100.1` 与你现有网络冲突，改 `diy-ip.sh` 换一个 IP。

## 内核版本说明

openwrt.ai 显示的 6.12.118 是其锁定快照；官方 `openwrt-25.12` 分支当前已是 6.12.120，
本方案编译出的固件内核为 6.12.120。
