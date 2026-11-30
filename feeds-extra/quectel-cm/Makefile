#
# 原版 Quectel Connect Manager（quectel-CM V1.6.0.24）
#
# 为什么需要它：
#   QModem 3.4.x 默认编译的是 "Tom customized Quectel CM"（/usr/bin/quectel-CM-M），
#   它通过 QMI WDS_MODIFY_PROFILE_SETTINGS 写 PDP profile。
#   EC20 老固件（如 EC20CEFAR02A03M4G / 2016）对这条 QMI 请求支持不完整，
#   导致 profile 里的 IP 类型改不动（一直是 IPV4），拨号时报：
#     QMUXError = 0xe / call_end_reason_type = 2 / call_end_reason_verbose = 231
#     （231 = IP_VERSION_MISMATCH）
#   原版 quectel-CM 走 AT+QICSGP 写 profile，在 EC20 上兼容性好得多。
#
# 两个版本并存，互不冲突：-M 装到 /usr/bin/quectel-CM-M，本包装到 /usr/bin/quectel-CM
#

include $(TOPDIR)/rules.mk

PKG_NAME:=quectel-cm
PKG_VERSION:=1.6.0.24
PKG_RELEASE:=1

PKG_LICENSE:=Proprietary
PKG_BUILD_PARALLEL:=1

include $(INCLUDE_DIR)/package.mk

define Package/quectel-cm
  SECTION:=utils
  CATEGORY:=Utilities
  TITLE:=Quectel Connect Manager (original, AT-based profile)
  DEPENDS:=+libpthread
endef

define Package/quectel-cm/description
 Original Quectel Connect Manager (QConnectManager_Linux_V1.6.0.24).
 Writes PDP profile via AT+QICSGP instead of QMI, which works around the
 IP_VERSION_MISMATCH (verbose call end reason 231) seen on older EC20 modules
 when using the QModem bundled quectel-CM-M.
endef

define Build/Prepare
	mkdir -p $(PKG_BUILD_DIR)
	$(CP) ./src/* $(PKG_BUILD_DIR)/
endef

define Build/Compile
	( cd $(PKG_BUILD_DIR) && \
	  $(TARGET_CC) $(TARGET_CFLAGS) -Wall -O2 \
		QmiWwanCM.c GobiNetCM.c main.c MPQMUX.c QMIThread.c util.c \
		qmap_bridge_mode.c mbim-cm.c device.c atc.c atchannel.c at_tok.c udhcpc.c \
		-o quectel-CM $(TARGET_LDFLAGS) -lpthread -ldl -lrt )
endef

define Package/quectel-cm/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) $(PKG_BUILD_DIR)/quectel-CM $(1)/usr/bin/quectel-CM
	$(INSTALL_DIR) $(1)/etc/qmodem
	$(INSTALL_BIN) ./files/ec20-dial.sh $(1)/etc/qmodem/ec20-dial.sh
	$(INSTALL_BIN) ./files/cm-switch.sh $(1)/etc/qmodem/cm-switch.sh
	$(INSTALL_DIR) $(1)/usr/local/lib/qmodem-cm
endef

$(eval $(call BuildPackage,quectel-cm))
