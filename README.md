# LEDE-airoha-an7581-an7583

基于 [coolsnowwolf/lede](https://github.com/coolsnowwolf/lede)（Lean 大雕源码）的 GitHub Actions 云编译，目标平台为 Airoha AN7581 / AN7583。

## 编译设备

| 设备 | SoC | Profile |
|---|---|---|
| 诺基亚贝尔 XG-040G-MD（XG-PON 光猫） | AN7581 | `nokia_xg-040g-md-ubi` |
| 诺基亚 XG-040G-MF（XG-PON 光猫） | AN7583 | `nokia_xg-040g-mf-ubi` |
| 烽火 HG5585F-CT（WiFi6 光猫） | AN7581 | `fiberhome_hg5585f-ct` |
| 烽火 HG5585F-CU（WiFi6 光猫） | AN7581 | `fiberhome_hg5585f-cu` |

## 使用方法

1. 进入仓库 **Actions** 页
2. 选择 **Build LEDE (airoha an7581/an7583)** 工作流
3. 点击 **Run workflow** 手动触发（可勾选 SSH 调试）
4. 编译完成后：
   - 固件在 Release（`build_<时间戳>`）中下载
   - 同时可从 Actions Artifacts 下载 `openwrt-firmware-an7581-an7583`

## 自定义配置

- 固件配置：修改 `configs/an7581.config`（MD/CT/CU）或 `configs/an7583.config`（MF）
- 想放入固件的文件：仓库根目录建 `files/` 目录（如 `files/etc/config/network`）

## 注意事项

- 刷机前务必备份光猫 `bosa` 和 `ri` 分区（含校准信息），变砖风险自担
- 刷机方法参考 OpenWrt 官方对应 commit 的说明（UBI 方案需先刷 OpenWrt U-Boot / 使用 ubi-installer）
- XG-PON 光口功能在 OpenWrt 下不可用
