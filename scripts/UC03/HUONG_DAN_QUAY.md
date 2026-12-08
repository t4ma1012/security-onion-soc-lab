# UC03 — Hướng dẫn quay demo FTP File Access and Transfer Monitoring

> Lưu ý: UC này **không khai thác lỗ hổng FTP**, chỉ giám sát hành vi truy cập/truyền file trên phiên FTP **đã xác thực** (dùng lại msfadmin/msfadmin tìm được ở UC02).

## Chuẩn bị (1 phút)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali**, **MS2** (Power On).
2. Vào **Kali**, có sẵn `demo_ftp_file_monitor.sh` trong Terminal.
3. Khuyến nghị: quay UC03 **ngay sau UC02** (đã login FTP 1 lần ở UC02) để mạch kịch bản tự nhiên: "có credential rồi, giờ xem SO giám sát việc dùng FTP đó thế nào."

## Phần A — Quay tấn công/thao tác trên Kali (~1 phút)
1. Click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
2. Chạy: `bash demo_ftp_file_monitor.sh`
3. Script: đăng nhập FTP bằng msfadmin/msfadmin → `ls` (LIST) → upload file test (STOR) → download lại (RETR).
4. Nói: **"Sau khi có tài khoản hợp lệ, kẻ tấn công liệt kê và truyền file qua FTP — đây là hành vi dùng dịch vụ, không phải khai thác lỗ hổng. Mục tiêu là xem SOC ghi nhận được gì."**
5. Thấy "XONG phan FTP file monitoring" → Win+Alt+R dừng quay.

## Phần B — Quay SOC Console (~1–2 phút)
1. Mở `https://10.10.1.2` → Win+Alt+R bắt đầu quay.
2. Vào **Hunt**, Last 15 minutes, chạy lần lượt:
   - `event.dataset:ftp AND source.ip:"10.10.10.10"` (**ftp.log**) → thấy các dòng `command` = **LIST**, **STOR**, **RETR**, `arg` = tên file `uc03_test.txt`, `reply_code` = **226** (transfer complete).
   - `event.dataset:files AND source.ip:"10.10.10.10"` (**files.log**, nếu có) → metadata file (kích thước, loại) đi qua FTP.
3. Mở 1 bản ghi ftp.log có RETR, chỉ vào `command`, `arg`, `reply_code`.
4. Nói: **"Zeek ghi lại từng lệnh FTP cùng tên file, cho biết chính xác file nào bị truy cập/truyền — đây là NSM metadata, không phải nội dung file."**
5. Kết luận rồi Win+Alt+R dừng quay:
   > "Giám sát được hành vi truy cập và truyền file qua FTP (LIST/STOR/RETR) từ 10.10.10.10 tới 10.10.10.30. Bằng chứng: Zeek ftp.log (command+arg+reply_code 226) và files.log."

## Bằng chứng lưu vào `03_evidence/UC03_ftp_file_monitoring/`
- Ảnh terminal Kali: LIST, STOR, RETR.
- Ảnh Hunt ftp.log (dòng RETR/STOR + tên file + reply_code 226).
- Ảnh files.log (nếu có).
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nếu không thấy ftp.log dù có traffic FTP: kiểm tra Zeek có parse FTP không / lại test visibility (`06_visibility_test.sh`).
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC03.
