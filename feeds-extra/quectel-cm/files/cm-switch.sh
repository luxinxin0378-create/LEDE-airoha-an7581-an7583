#!/bin/sh
# ---------------------------------------------------------------------------
# QModem QMI 拨号后端切换工具
#
# 背景：
#   qmodem 的 modem_dial.sh 里有这么一行（第 1219 行附近）：
#       cmd_line="quectel-CM"
#       [ -e "/usr/bin/quectel-CM-M" ] && cmd_line="quectel-CM-M" && tom_modified=1
#   也就是说：只要 /usr/bin/quectel-CM-M 存在，qmodem 就优先用 Tom 魔改版；
#   把它挪走，qmodem 会自动回落到原版 /usr/bin/quectel-CM，不需要改任何配置。
#
# 用法：
#   cm-switch.sh status      查看当前用的是哪个
#   cm-switch.sh original    切到原版 quectel-CM（EC20 等老模块推荐）
#   cm-switch.sh tom         切回 QModem 自带的 quectel-CM-M
# ---------------------------------------------------------------------------

TOM=/usr/bin/quectel-CM-M
ORIG=/usr/bin/quectel-CM
STASH=/usr/local/lib/qmodem-cm
SERVICE=/etc/init.d/qmodem_network

restart_dial() {
    if [ -x "$SERVICE" ]; then
        "$SERVICE" restart >/dev/null 2>&1 && echo "已重启 $SERVICE"
    else
        # 兜底：手动杀掉拨号进程，qmodem 的守护会重新拉起
        killall quectel-CM-M 2>/dev/null
        killall quectel-CM 2>/dev/null
        echo "已结束拨号进程（qmodem 会自动重拨）"
    fi
}

case "$1" in
    original)
        if [ ! -x "$ORIG" ]; then
            echo "错误：未找到原版 $ORIG，本固件可能没有编入 quectel-cm 包"
            exit 1
        fi
        mkdir -p "$STASH"
        if [ -e "$TOM" ]; then
            mv -f "$TOM" "$STASH/quectel-CM-M"
            echo "已把 quectel-CM-M 移到 $STASH/，qmodem 将使用原版 quectel-CM"
        else
            echo "quectel-CM-M 已不在 /usr/bin，当前就是原版"
        fi
        restart_dial
        ;;
    tom)
        if [ ! -e "$STASH/quectel-CM-M" ]; then
            echo "错误：$STASH/quectel-CM-M 不存在，无法恢复 Tom 版"
            exit 1
        fi
        mv -f "$STASH/quectel-CM-M" "$TOM"
        echo "已恢复 quectel-CM-M，qmodem 将使用 Tom 魔改版"
        restart_dial
        ;;
    status|"")
        echo "原版  $ORIG : $([ -x "$ORIG" ] && echo 已安装 || echo 未安装)"
        echo "Tom版 $TOM : $([ -e "$TOM" ] && echo 存在 || echo 已移走)"
        if [ -e "$TOM" ]; then
            echo "当前生效：quectel-CM-M（Tom 魔改版，走 QMI 写 profile）"
        elif [ -x "$ORIG" ]; then
            echo "当前生效：quectel-CM（原版，走 AT+QICSGP 写 profile）"
        else
            echo "当前生效：无可用拨号程序"
        fi
        ;;
    *)
        echo "用法: $0 [status|original|tom]"
        exit 1
        ;;
esac
