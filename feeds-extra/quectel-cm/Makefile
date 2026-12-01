#
# Quectel Connect Manager —— 直接使用 QWRT 固件里的二进制（不编译源码）
#
# 背景：
#   QModem 自带的 quectel-CM-M（Tom 魔改版）走 QMI WDS_MODIFY_PROFILE_SETTINGS 写 PDP profile，
#   EC20 老固件对这条 QMI 请求支持不完整，IP 类型改不动（一直 IPV4），拨号报：
#     QMUXError = 0xe / call_end_reason_verbose = 231（IP_VERSION_MISMATCH）
#   而 QWRT（HG5585F-CT，同为 airoha an7581 + musl aarch64）里的 qmodem 在 EC20 上可以直接拨通。
#
# 做法（方案 A）：
#   从 QWRT 固件 rootfs 中原样提取两个二进制，不打磨、不重编：
#     quectel-CM     V1.6.8 原版       bf98672786cd3c5869fc7021c712a38d  （AT 写 profile，EC20 兼容）
#     quectel-CM-M   V1.6.5 Tom 补丁   ede7e461a2acec7ddc27cdc85ffdaa73  （支持 -D / -F）
#   保持与 QWRT 完全一致的文件名与位置，qmodem 的 modem_dial.sh 会自动优先用 -M
#   （它需要 -D 参数，只有 -M 这个版本认），行为与 QWRT 上验证过的一致。
#
# 注意：
#   qmodem 自带的 application/quectel_CM_5G_M 也装 /usr/bin/quectel-CM-M，
#   会与本包抢同一路径，因此 configs 里把 qmodem 的 CM 选择项改成 USING_NORMAL_QUECTEL_CM，
#   即“依赖本包”，不再编 qmodem 自带的那份。
#

include $(TOPDIR)/rules.mk

PKG_NAME:=quectel-cm
PKG_VERSION:=1.6.8
PKG_RELEASE:=1

PKG_LICENSE:=Proprietary
PKG_MAINTAINER:=local

include $(INCLUDE_DIR)/package.mk

define Package/quectel-cm
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Quectel Connect Manager (QWRT binaries, AT profile + -D/-F patched)
  DEPENDS:=+libjson-c +libgcc
endef

define Package/quectel-cm/description
 Quectel Connect Manager binaries taken verbatim from the QWRT HG5585F-CT
 firmware (aarch64/musl, verified working with EC20 on airoha an7581):
   /usr/bin/quectel-CM    QConnectManager_Linux_V1.6.8 (AT-based profile)
   /usr/bin/quectel-CM-M  QConnectManager_Linux_V1.6.5 + Tom patch (-D/-F)
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
endef

define Build/Configure
endef

define Build/Compile
endef

define Package/quectel-cm/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./files/quectel-CM $(1)/usr/bin/quectel-CM
	$(INSTALL_BIN) ./files/quectel-CM-M $(1)/usr/bin/quectel-CM-M
	$(INSTALL_DIR) $(1)/etc/qmodem
	$(INSTALL_BIN) ./files/ec20-dial.sh $(1)/etc/qmodem/ec20-dial.sh
	$(INSTALL_BIN) ./files/cm-switch.sh $(1)/etc/qmodem/cm-switch.sh
	$(INSTALL_DIR) $(1)/usr/local/lib/qmodem-cm
endef

$(eval $(call BuildPackage,quectel-cm))
