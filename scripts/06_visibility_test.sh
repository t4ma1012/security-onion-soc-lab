#!/bin/bash
# Chạy TRÊN Security Onion. Kiểm tra card sniff (VMnet10) có thấy traffic ATK<->VIC không.
# Tìm tên card sniff: card KHÔNG có IP, nối VMnet10.
echo "[*] Card mạng của SO:"; ip -brief a
echo "[*] Thay SNIFF_IF cho đúng (card không IP, nối VMnet10):"
SNIFF_IF="ens35"  # [NEED CONFIRMATION]
echo "[*] Bắt gói ICMP giữa 10.10.10.10 và 10.10.10.20 trong 20 giây."
echo "    (Mở máy ATK/VIC và chạy: ping 10.10.10.20 từ ATK)"
sudo timeout 20 tcpdump -i "$SNIFF_IF" -nn icmp and host 10.10.10.10 and host 10.10.10.20
echo "[*] Nếu thấy gói ICMP => SO nhìn thấy traffic lab (visibility OK)."
echo "[*] Nếu KHÔNG thấy => cần xem lại promiscuous/mirror (mục 7 trong tài liệu)."
