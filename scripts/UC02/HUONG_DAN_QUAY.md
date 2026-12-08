# UC02 — Hướng dẫn quay demo Brute-force FTP (làm trong vài phút)

> Vì sao bạn tự quay: VMware Workstation **bỏ qua thao tác chuột/bàn phím do tự động hoá bơm vào**
> (dùng raw input), nên Claude không điều khiển được bên trong máy ảo. Phần dưới đây làm thủ công rất nhanh.

## Chuẩn bị (1 phút)
1. Mở VMware. Bật các máy: **Security Onion (so-eval)**, **Kali**, **Metasploitable2 (MS2)**.
   - MS2 lúc kiểm kê đang TẮT → nhớ Power On. Đợi tới khi hiện dòng `metasploitable login:`.
2. Vào **Kali**, mở **Terminal**.
3. Chép file `demo_bruteforce_ftp.sh` vào Kali (xem mục "Đưa script sang Kali" ở cuối).

## Cách quay không lộ cửa sổ khác (Game Bar)
- Game Bar **chỉ quay 1 cửa sổ đang chọn**, nên không dính cửa sổ nào khác.
- Bấm **Win + Alt + R** để **bắt đầu**/ **dừng** quay cửa sổ đang active.
  (Lần đầu nếu hỏi, tick "Yes, this is a game".)
- Clip lưu ở `C:\Users\t4ma\Videos\Captures`.
- Mẹo: click vào cửa sổ **VMware** trước rồi mới Win+Alt+R (để quay đúng VMware).

## Phần A — Quay tấn công trên Kali (~1–2 phút)
1. Click vào cửa sổ VMware (đang ở Kali), bấm **Win+Alt+R** để bắt đầu quay.
2. Trong terminal Kali chạy:
   ```
   sudo bash demo_bruteforce_ftp.sh
   ```
3. Script tự chạy lần lượt: ping → nmap (thấy 21/ftp) → tạo wordlist → hydra brute-force →
   dòng `[21][ftp] host: 10.10.10.30  login: msfadmin  password: msfadmin` → login FTP (reply 230).
4. Khi thấy dòng "XONG phan tan cong", bấm **Win+Alt+R** để dừng quay.

## Phần B — Quay phát hiện trên SOC Console (~2 phút)
1. Mở trình duyệt (trên máy thật hoặc trong 1 VM), vào **https://10.10.1.2**
   → đăng nhập **analyst@so.local**.
2. Click vào cửa sổ trình duyệt, bấm **Win+Alt+R** bắt đầu quay.
3. Vào **Hunt**, đặt khoảng thời gian **Last 15 minutes**, chạy lần lượt các truy vấn:
   - `source.ip:"10.10.10.10" AND destination.port:21`
     → nhiều phiên kết nối tới cổng 21 từ Kali (dấu hiệu dò mật khẩu).
   - `event.dataset:ftp AND source.ip:"10.10.10.10"`  (log **ftp.log** của Zeek)
     → nhiều dòng **reply_code 530** (login sai) lặp lại, và **230** ở cuối (login đúng).
   - `event.dataset:conn AND source.ip:"10.10.10.10" AND destination.port:21`  (**conn.log**)
     → nhiều phiên ngắn cùng nguồn → đích:21.
4. Mở 1 bản ghi ftp.log, chỉ vào trường `reply_code` (530 rồi 230). Đây là **bằng chứng chính**.
5. (Tuỳ chọn) Vào **Alerts** xem có cảnh báo Suricata dạng FTP/brute-force không.
   - Có thì bổ sung; không có vẫn kết luận được bằng Zeek ftp.log/conn.log (đúng như thiết kế UC02 trong đề).
6. (Tuỳ chọn) Pivot sang **PCAP** 1 phiên để thấy lệnh `USER/PASS` dạng cleartext.
7. Nói kết luận + MITRE, rồi **Win+Alt+R** dừng quay:
   - "Phát hiện trinh sát (nmap) — **MITRE T1046** và dò mật khẩu FTP (hydra) — **MITRE T1110**
      từ 10.10.10.10 tới 10.10.10.30. Bằng chứng chính: Zeek ftp.log (530 lặp) + conn.log."

## Bằng chứng nên lưu (vào 03_evidence/UC02_ftp_bruteforce/)
- Ảnh output nmap (thấy 21/ftp).
- Ảnh hydra tìm ra msfadmin/msfadmin.
- Ảnh Hunt: ftp.log nhiều 530; conn.log nhiều phiên:21.
- Ảnh Alerts (nếu có).
- 2 clip: Phần A (tấn công) + Phần B (SOC).

## Đưa script sang Kali (chọn 1 cách)
- **Cách nhanh:** trong terminal Kali, gõ nguyên nội dung bằng `nano demo_bruteforce_ftp.sh` rồi dán.
- **Hoặc:** nếu Kali vào được internet/USB/shared folder thì copy file này sang.
- **VMware Shared Folder (nên dùng):** VM > Settings > Options > Shared Folders > Always enabled > Add, trỏ tới thư mục LAB trên Windows; trong Kali `sudo vmhgfs-fuse .host:/ /mnt/hgfs -o allow_other` → file ở `/mnt/hgfs/LAB/scripts/UC02/`.

## Ghi chú
- Nếu ping MS2 fail: MS2 chưa bật, hoặc IP 10.10.10.30 chưa đặt → chạy lại `05_ms2_network.sh` trong MS2.
- Hydra tìm được msfadmin/msfadmin vì đây là tài khoản có sẵn trên Metasploitable2.
