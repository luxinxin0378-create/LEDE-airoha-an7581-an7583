#!/bin/sh
# EC20 / 老移远模块拨号回退脚本
# ------------------------------------------------------------
# 场景：QModem 自带的 quectel-CM-M 在 EC20 老固件上拨号报
#   QMUXError = 0xe / call_end_reason_verbose = 231（IP_VERSION_MISMATCH）
# 原因：它用 QMI 写 profile，老固件写不进去，IP 类型永远是 IPV4。
#
# 本脚本用原版 quectel-CM（AT 写 profile）拨号，并在失败时依次尝试：
#   1) 纯 IPv4（最稳，推荐）
#   2) IPV4V6 双栈
#   3) 写入 AT+CGDCONT / AT+QICSGP 后重试
#
# 用法：
#   ec20-dial.sh                  # 自动选择 zui 活跃的 wwan 接口
#   ec20-dial.sh -s 3gnet -i wwan0
#
APN="${APN:-3gnet}"
IFACE=""
CM=/usr/bin/quectel-CM

while [ $# -gt 0 ]; do
	case "$1" in
		-s) APN="$2"; shift 2 ;;
		-i) IFACE="$2"; shift 2 ;;
		*) shift ;;
	esac
done

[ -x "$CM" ] || { echo "错误：找不到 $CM（请确认 quectel-cm 包已安装）"; exit 1; }

# 自动找 wwan 接口
if [ -z "$IFACE" ]; then
	for d in /sys/class/net/wwan*; do
		[ -e "$d" ] || continue
		case "$(basename "$d")" in
			*.*) continue ;;
		esac
		IFACE="$(basename "$d")"
		break
	done
fi
[ -n "$IFACE" ] || { echo "错误：没有找到 wwan 接口，模块可能没插好"; exit 1; }

echo "== 使用接口 $IFACE，APN=$APN =="

# 清理旧状态
killall quectel-CM-M 2>/dev/null
killall quectel-CM 2>/dev/null
sleep 1
ip addr flush dev "$IFACE" 2>/dev/null
ip link set dev "$IFACE" down 2>/dev/null
ip link set dev "$IFACE" up 2>/dev/null

# EC20 需要 raw-ip 模式，否则拨通了也没有流量
[ -w "/sys/class/net/$IFACE/qmi/raw_ip" ] && echo Y > "/sys/class/net/$IFACE/qmi/raw_ip"

# 用 AT 把 profile 写成 IPV4V6（对 EC20 有效）
if command -v picocom >/dev/null 2>&1 && [ -c /dev/ttyUSB2 ]; then
	AT_PORT=/dev/ttyUSB2
	( stty -F "$AT_PORT" 115200 raw -echo 2>/dev/null
	  printf 'AT+CGDCONT=1,"IPV4V6","%s"\r\n' "$APN" > "$AT_PORT"
	  sleep 1
	  printf 'AT+QICSGP=1,3,"%s","","",0\r\n' "$APN" > "$AT_PORT"
	  sleep 1 ) >/dev/null 2>&1
	echo "已尝试通过 AT 把 profile 1 设为 IPV4V6 / $APN"
fi

# 依次尝试：纯 IPv4 → 双栈
for mode in "-4" ""; do
	echo
	echo "== 尝试拨号：quectel-CM $mode -s $APN -i $IFACE =="
	if [ -n "$mode" ]; then
		timeout 60 "$CM" $mode -s "$APN" -i "$IFACE"
	else
		timeout 60 "$CM" -s "$APN" -i "$IFACE"
	fi
	sleep 2
	if ip -4 addr show dev "$IFACE" 2>/dev/null | grep -q "inet "; then
		echo "== 拨号成功 =="
		ip -4 addr show dev "$IFACE"
		ip route | grep "$IFACE"
		exit 0
	fi
	echo "本模式未拿到 IP，继续尝试下一个"
done

echo
echo "== 全部尝试失败 =="
echo "建议下一步："
echo "  1) 检查 SIM：AT+CPIN? 应返回 READY"
echo "  2) 检查注册：AT+CREG? / AT+CEREG? 应为 1 或 5"
echo "  3) 手动改 profile：picocom -b 115200 /dev/ttyUSB2"
echo "     AT+CGDCONT=1,\"IPV4V6\",\"$APN\""
echo "     AT+CFUN=1,1"
echo "  4) 若模块固件过老（如 EC20CEFAR02A03M4G 2016），可考虑 PPP 拨号"
exit 1
