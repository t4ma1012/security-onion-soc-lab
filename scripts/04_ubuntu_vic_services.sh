#!/bin/bash
# VIC = Ubuntu 22. Cài FTP (vsftpd) + web DVWA để phục vụ UC02/UC03/UC04.
# Cần internet (giữ card NAT khi chạy). Chạy với sudo.
set -e
sudo apt-get update
# FTP server + tài khoản test cho UC02 brute-force
sudo apt-get install -y vsftpd
sudo useradd -m ftpuser 2>/dev/null || true
echo 'ftpuser:Ftp@12345' | sudo chpasswd
sudo sed -i 's/^#\?write_enable=.*/write_enable=YES/' /etc/vsftpd.conf
sudo systemctl enable --now vsftpd
# Web + DVWA
sudo apt-get install -y apache2 mariadb-server php php-mysqli php-gd git
sudo rm -rf /var/www/html/DVWA
sudo git clone https://github.com/digininja/DVWA /var/www/html/DVWA
sudo cp /var/www/html/DVWA/config/config.inc.php.dist /var/www/html/DVWA/config/config.inc.php
sudo chown -R www-data:www-data /var/www/html/DVWA
echo "[*] Sau đó mở http://10.10.10.20/DVWA, bấm 'Create / Reset Database', set Security=Low."
echo "[*] FTP test: ftpuser / Ftp@12345 trên cổng 21."
