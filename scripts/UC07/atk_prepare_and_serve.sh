#!/bin/bash
# =====================================================================
#  UC07 - DEMO Malware delivery & C2 (mo phong) - PHAN TREN ATK (Kali 10.10.10.10)
#  Tao file test vo hai + phuc vu qua HTTP (vai C2 server mo phong).
#  Chay:  bash atk_prepare_and_serve.sh
#  CHU Y: file testfile.bin la nhi phan VO HAI (/dev/urandom), KHONG phai malware thuc.
#  UC nay KHONG xay dung ma doc/reverse shell. Trong tam la PHAT HIEN.
# =====================================================================
set -u
CYN='\e[1;36m'; YEL='\e[1;33m'; GRN='\e[1;32m'; NC='\e[0m'
say(){ echo -e "\n${CYN}==> $*${NC}"; }

clear
echo -e "${YEL}=====================================================${NC}"
echo -e "${YEL}  UC07 - DEMO MALWARE DELIVERY & C2 (MO PHONG, VO HAI)${NC}"
echo -e "${YEL}=====================================================${NC}"
sleep 2

say "Buoc 1/3 - Tao file test 64KB (vo hai) + hash SHA-256 goc de doi chieu voi files.log sau"
head -c 65536 /dev/urandom > testfile.bin
sha256sum testfile.bin | tee testfile.sha256
echo "QUAN TRONG: ghi lai gia tri hash tren, dung de so sanh voi files.log tren SOC (neu hashing da bat)."
sleep 2

say "Buoc 2/3 - Tao endpoint /beacon don gian (tra 200 OK, mo phong C2 nhan beacon)"
mkdir -p www_root
cp testfile.bin www_root/
: > www_root/beacon
sleep 1

say "Buoc 3/3 - Phuc vu HTTP tren 10.10.10.10:8000 (bind vao NIC lab, Ctrl+C de dung)"
echo -e "${YEL}python3 -m http.server 8000 --bind 10.10.10.10 --directory www_root${NC}"
cd www_root && python3 -m http.server 8000 --bind 10.10.10.10
