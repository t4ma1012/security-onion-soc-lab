#!/bin/bash
# =====================================================================
#  UC05 - Theo doi "nan nhan" (MS2) trong luc bi SYN flood tu Kali
#  Chay TREN MS2 (Metasploitable2) - dang nhap msfadmin/msfadmin
#  Chay:  bash demo_victim_monitor.sh    (truoc KHI Kali bat dau flood)
#
#  In ra moi 1 giay: so ket noi dang o trang thai SYN_RECV tren cong 21.
#  Luc Kali chay demo_dos_flood.sh, so nay se TANG VOT -> bang chung
#  truc quan "nan nhan" dang bi ngap ket noi doc lap voi SOC Console.
#  Dung bang Ctrl+C.
# =====================================================================
PORT=21
echo "===================================================="
echo " UC05 - Theo doi SYN_RECV tren cong ${PORT} (MS2)"
echo " Binh thuong ~0. Luc bi flood tu Kali se tang vot."
echo " Dung: Ctrl+C"
echo "===================================================="
echo "Thoi gian  | So ket noi SYN_RECV cong ${PORT}"
while true; do
  # shortcut: khop ":<PORT>" o cot Local Address ($4) bang awk, du cho netstat cu tren MS2
  COUNT=$(netstat -ant 2>/dev/null | awk -v port="$PORT" '$4 ~ ":"port"$" && $6=="SYN_RECV"{c++} END{print c+0}')
  printf "%s | %s\n" "$(date +%H:%M:%S)" "$COUNT"
  sleep 1
done
