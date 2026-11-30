# LEDE-airoha-an7581-an7583

基于 [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)（Lean 大雕源码）的 GitHub Actions 云编译，目标平台为 Airoha AN7581 / AN7583。

## 编译设备

| 设备 | SoC | Profile |
|---|---|---|
| 诺基亚贝尔 XG-040G-MD（XG-PON 光猫） | AN7581 | `nokia_xg-040g-md-ubi` |
| 诺基亚 XG-040G-MF（XG-PON 光猫） | AN7583 | `nokia_xg-040g-mf-ubi` |
| 烽火 HG5585F-CT（WiFi6 光猫） | AN7581 | `fiberhome_hg5585f-ct` |
| 烽火 HG5585F-CU（WiFi6 光猫） | AN7581 | `fiberhome_hg5585f-cu` |

编译采用**矩阵并行**：`an7581` 和 `an7583` 各一个 job（OpenWrt 一次只能编译一个 subtarget）。

## 内置插件

### 代理 / 服务

| 插件 | 说明 |
|---|---|
| PassWall 2 | 来自 `Openwrt-Passwall/openwrt-passwall2`，Xray 核心 + Nftables 透明代理 |
| OpenClash | 来自 `vernesong/OpenClash`，依赖 `kmod-tun` |
| ShadowSocksR Plus+ | Lean `default-settings` 自带，含 xray-core |
| AdGuard Home | DNS 过滤，来自 `coolsnowwolf/packages` |
| 动态 DNS | ddns-scripts，含阿里云 / DNSPod |
| 带宽监控 | nlbwmon，按设备统计 |
| 网络唤醒 | wol + etherwake |
| UPnP IGD 和 PCP | miniupnpd-nftables |
| Vlmcsd KMS 服务器 | vlmcsd |

### 蜂窝模组（4G/5G）

| 组件 | 说明 |
|---|---|
| QModem | 来自 `FUjr/QModem`（原 `modem_feeds`），核心包 `qmodem` |
| LuCI 界面 | `luci-app-qmodem-next`（新版 JS 前端）+ qmodem-smsd + sms-forwarder-next |
| USB 驱动 | `kmod-usb-serial`（option / qualcomm / wwan）、`kmod-usb-net`（qmi_wwan / cdc_mbim / cdc_ncm / huawei-cdc-ncm / rndis / cdc_ether）、`kmod-usb-acm`、`kmod-usb-wdm`、`kmod-usb-storage`、`usb-modeswitch` |

> 模组具体支持情况取决于型号与拨号协议（QMI / MBIM / NCM / ECM / RNDIS），QModem 只负责管理，不替代内核驱动。

### 系统

LuCI 中文界面、`htop`、`nano`、`picocom`、`curl`、`tcpdump`、exFAT / NTFS3 / ext4 / vfat、`nand-utils`、`ubi-utils`、`uboot-envtools`、`openssh-sftp-server`。

## 使用方法

1. 进入仓库 **Actions** 页
2. 选择 **Build LEDE (airoha an7581/an7583)**
3. 点击 **Run workflow**（可选勾选 SSH 调试）
4. 编译完成后：
   - 固件在 **Releases**（tag 形如 `build_<时间戳>_an7581`）
   - 同时可下载 Actions Artifacts `firmware-airoha-<subtarget>`

## 自定义配置

- 固件配置：改 `configs/an7581.config`（MD/CT/CU）或 `configs/an7583.config`（MF）
- 额外 feeds：在 workflow 的 `Update & install feeds` 步骤里追加
- 想塞进固件的文件：仓库根目录建 `files/`（如 `files/etc/config/network`）

配置里加了**编译前硬校验**：subtarget 不对、设备没选中、关键插件没生效，都会在 5 分钟内直接报错退出，不会白跑几小时。

## 注意事项

- 刷机前务必备份光猫 `bosa` 和 `ri` 分区（含校准信息），变砖风险自担
- UBI 方案需先刷 OpenWrt U-Boot 或使用 [ubi-installer](https://github.com/dangowrt/owrt-ubi-installer)
- XG-PON 光口功能在 OpenWrt 下不可用
- PassWall2 与 SSR+ 共用 `xray-core`，如遇冲突可只保留一个
