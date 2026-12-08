#!/bin/bash
# ATK = Kali. Đặt IP tĩnh theo MAC (chắc chắn đúng card). Chạy: bash 02_kali_atk_network.sh
set -e
mac_if(){ for d in /sys/class/net/*; do [ "$(cat $d/address 2>/dev/null)" = "$1" ] && { basename "$d"; return; }; done; }
MGMT=$(mac_if 00:0c:29:25:09:0d)   # VMnet1  -> 10.10.1.10
LAB=$(mac_if 00:0c:29:25:09:17)    # VMnet10 -> 10.10.10.10
echo "[*] VMnet1 iface=$MGMT ; VMnet10 iface=$LAB"
sudo nmcli -t -f NAME,DEVICE con show | awk -F: -v a="$MGMT" -v b="$LAB" '$2==a||$2==b{print $1}' | while read c; do sudo nmcli con delete "$c"; done
sudo nmcli con add type ethernet ifname "$MGMT" con-name atk-mgmt ipv4.method manual ipv4.addresses 10.10.1.10/24
sudo nmcli con add type ethernet ifname "$LAB"  con-name atk-lab  ipv4.method manual ipv4.addresses 10.10.10.10/24
sudo nmcli con up atk-mgmt; sudo nmcli con up atk-lab
echo "[*] Kết quả:"; ip -brief a
