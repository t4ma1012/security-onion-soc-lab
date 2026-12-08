#!/bin/bash
# =====================================================================
#  UC01 - DEMO Port Scan / Reconnaissance
#  Chay TREN MAY KALI (ATK) 10.10.10.10  -->  MS2 (Victim) 10.10.10.30
#  Chay:  sudo bash demo_portscan.sh   (nmap -sS can quyen root)
#  Chi dung trong lab co lap VMnet10.
# =====================================================================
set -u
TARGET=10.10.10.30
CYN='\e[1;36m'; YEL='\e[1;33m'; GRN='\e[1;32m'; RED='\e[1;31m'; NC='\e[0m'
say(){ echo -e "\n${CYN}==> $*${NC}"; }

if [ "$(id -u)" -ne 0 ]; then
  echo -e "${RED}Can quyen root (nmap -sS). Chay lai: sudo bash demo_portscan.sh${NC}"; exit 1
fi

clear
echo -e "${YEL}=====================================================${NC}"
echo -e "${YEL}  UC01 - DEMO PORT SCAN tren Metasploitable2${NC}"
echo -e "${YEL}  Kali 10.10.10.10  -->  MS2 ${TARGET}${NC}"
echo -e "${YEL}=====================================================${NC}"
sleep 2

say "Buoc 1/2 - Ping kiem tra MS2 con song"
ping -c 3 "$TARGET" || echo "KHONG ping duoc MS2 -> kiem tra MS2 da bat chua."
sleep 2

say "Buoc 2/2 - Quet 1024 cong dau (nmap SYN scan). MITRE T1046 - Network Service Discovery."
echo -e "${YEL}nmap -sS -p 1-1024 -T4 ${TARGET}${NC}"
sleep 1
nmap -sS -p 1-1024 -T4 "$TARGET"
sleep 2

say "XONG phan quet cong."
echo -e "${GRN}nmap vua gui SYN toi hang tram cong -> MS2 se co nhieu dong conn_state S0/REJ trong conn.log.${NC}"
echo -e "${GRN}Gio mo SOC Console https://10.10.1.2 de xem Security Onion phat hien.${NC}"
