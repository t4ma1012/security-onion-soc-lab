#!/bin/bash
# =====================================================================
#  UC03 - DEMO FTP File Access and Transfer Monitoring
#  Chay TREN MAY KALI (ATK) 10.10.10.10  -->  MS2 (Victim) 10.10.10.30:21
#  Dung lai credential msfadmin/msfadmin da tim duoc o UC02 (co san tren MS2).
#  Chay:  bash demo_ftp_file_monitor.sh
#  CHU Y: day la giam sat hanh vi truy cap/truyen file tren phien FTP DA XAC THUC,
#  KHONG khai thac lo hong FTP.
# =====================================================================
set -u
TARGET=10.10.10.30
USER_FTP=msfadmin
PASS_FTP=msfadmin
CYN='\e[1;36m'; YEL='\e[1;33m'; GRN='\e[1;32m'; NC='\e[0m'
say(){ echo -e "\n${CYN}==> $*${NC}"; }

clear
echo -e "${YEL}=====================================================${NC}"
echo -e "${YEL}  UC03 - DEMO FTP FILE ACCESS/TRANSFER MONITORING${NC}"
echo -e "${YEL}  Kali 10.10.10.10  -->  MS2 ${TARGET}:21${NC}"
echo -e "${YEL}=====================================================${NC}"
sleep 2

say "Buoc 1/3 - Dang nhap FTP bang credential hop le, liet ke file (LIST)"
echo -e "${YEL}ftp -n ${TARGET} <<EOF ... user ${USER_FTP} ${PASS_FTP} ; ls ; EOF${NC}"
ftp -n "$TARGET" <<EOF
user $USER_FTP $PASS_FTP
ls
EOF
sleep 2

say "Buoc 2/3 - Tao 1 file test de tai xuong (vi MS2 co the khong co file san co ro ten)"
echo "lab-uc03-test-$(date +%s)" > /tmp/uc03_test.txt
echo "File se duoc UPLOAD (STOR) roi DOWNLOAD lai (RETR) de sinh ca 2 huong trong ftp.log"
sleep 1

say "Buoc 3/3 - STOR (upload) va RETR (download) file test -> sinh ftp.log RETR/STOR + files.log"
echo -e "${YEL}ftp -n ${TARGET} <<EOF ... user ... ; put uc03_test.txt ; get uc03_test.txt uc03_test_down.txt ; EOF${NC}"
ftp -n "$TARGET" <<EOF
user $USER_FTP $PASS_FTP
put /tmp/uc03_test.txt uc03_test.txt
get uc03_test.txt /tmp/uc03_test_down.txt
EOF
sleep 2

say "XONG phan FTP file monitoring."
echo -e "${GRN}Da sinh lenh LIST/STOR/RETR qua FTP toi ${TARGET} -> Zeek ghi vao ftp.log + files.log.${NC}"
echo -e "${GRN}Gio mo SOC Console https://10.10.1.2 de xem Security Onion ghi nhan.${NC}"
