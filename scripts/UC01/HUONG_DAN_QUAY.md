# UC01 — Hướng dẫn quay demo Port Scan / Reconnaissance

## Chuẩn bị (1 phút)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali**, **MS2** (MS2 nhớ Power On, đợi tới `metasploitable login:`).
2. Vào **Kali**, mở Terminal, có sẵn `demo_portscan.sh` (xem ../UC02/HUONG_DAN_QUAY.md mục "Đưa script sang Kali" nếu chưa có).

## Cách quay: Win+Alt+R (Game Bar), quay đúng cửa sổ đang active. Clip ở `C:\Users\t4ma\Videos\Captures`.

## Phần A — Quay tấn công trên Kali (~1 phút)
1. Click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
2. Chạy: `sudo bash demo_portscan.sh`
3. Script: ping MS2 → `sudo nmap -sS -p 1-1024 -T4 10.10.10.30` → thấy danh sách cổng mở (21/ftp, 80/http, ...).
4. Nói: **"Máy tấn công Kali quét 1024 cổng đầu của MS2 để tìm dịch vụ đang mở — đây là bước trinh sát, MITRE T1046."**
5. Thấy "XONG phan quet cong" → Win+Alt+R dừng quay.

## Phần B — Quay SOC Console (~1–2 phút)
1. Mở `https://10.10.1.2`, đăng nhập `analyst@so.local` → Win+Alt+R bắt đầu quay.
2. Vào **Hunt**, khoảng thời gian **Last 15 minutes**, chạy lần lượt:
   - `source.ip:"10.10.10.10" AND destination.ip:"10.10.10.30"` → nhiều kết nối tới nhiều cổng khác nhau trong thời gian ngắn.
   - `event.dataset:conn AND source.ip:"10.10.10.10" AND destination.ip:"10.10.10.30"` (**conn.log**) → mở 1 bản ghi, chỉ vào `conn_state` = **S0** (SYN không được trả lời) hoặc **REJ** (bị từ chối).
3. Nói: **"Một nguồn (Kali) kết nối tới rất nhiều cổng đích trong thời gian ngắn, phần lớn conn_state là S0/REJ — đặc trưng của quét cổng."**
4. (Tuỳ chọn) Vào **Alerts** xem có cảnh báo dạng scan không — **không có cũng kết luận được** bằng Zeek conn.log (đúng như thiết kế: Suricata chỉ bổ sung, conn.log là bằng chứng chính).
5. Kết luận rồi Win+Alt+R dừng quay:
   > "Phát hiện trinh sát/quét cổng — **MITRE T1046** — từ 10.10.10.10 tới 10.10.10.30. Bằng chứng chính: Zeek conn.log, nhiều S0/REJ từ một nguồn tới nhiều cổng."

## Bằng chứng lưu vào `03_evidence/UC01_portscan/`
- Ảnh output nmap (danh sách cổng mở).
- Ảnh Hunt: query nhiều cổng từ 1 nguồn.
- Ảnh 1 bản ghi conn.log (trường conn_state).
- Ảnh Alerts (nếu có).
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nếu không thấy cổng nào mở: kiểm tra MS2 đã bật, IP đúng 10.10.10.30 (chạy lại `05_ms2_network.sh` trong MS2).
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC01.
