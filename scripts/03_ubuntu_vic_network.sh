#!/bin/bash
# VIC = Ubuntu 22. Đặt IP tĩnh theo MAC. Chạy: bash 03_ubuntu_vic_network.sh
set -e
mac_if(){ for d in /sys/class/net/*; do [ "$(cat $d/address 2>/dev/null)" = "$1" ] && { basename "$d"; return; }; done; }
MGMT=$(mac_if 00:0c:29:55:3b:b2)   # VMnet1  -> 10.10.1.20
LAB=$(mac_if 00:0c:29:55:3b:bc)    # VMnet10 -> 10.10.10.20
echo "[*] VMnet1 iface=$MGMT ; VMnet10 iface=$LAB"
sudo nmcli -t -f NAME,DEVICE con show | awk -F: -v a="$MGMT" -v b="$LAB" '$2==a||$2==b{print $1}' | while read c; do sudo nmcli con delete "$c"; done
sudo nmcli con add type ethernet ifname "$MGMT" con-name vic-mgmt ipv4.method manual ipv4.addresses 10.10.1.20/24
sudo nmcli con add type ethernet ifname "$LAB"  con-name vic-lab  ipv4.method manual ipv4.addresses 10.10.10.20/24
sudo nmcli con up vic-mgmt; sudo nmcli con up vic-lab
echo "[*] Kết quả:"; ip -brief a
