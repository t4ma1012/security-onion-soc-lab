#!/bin/bash
# MS2 (Metasploitable2, Ubuntu 8.04). 1 card VMnet10 -> 10.10.10.30. Chạy bằng: sudo bash 05_ms2_network.sh
cat > /etc/network/interfaces <<IFACE
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet static
    address 10.10.10.30
    netmask 255.255.255.0
IFACE
/etc/init.d/networking restart
ifconfig eth0
