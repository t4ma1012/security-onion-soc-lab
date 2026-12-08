# UC05 — Hướng dẫn quay demo DoS/Flood mô phỏng (1 nguồn)

> **Nhớ nói rõ khi quay:** đây là **DoS/flood mô phỏng từ 1 nguồn**, **KHÔNG phải DDoS** (DDoS cần nhiều nguồn phân tán). Giảng viên hay vặn điểm này.

## Chuẩn bị (1 phút)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali**, **MS2** (Power On).
2. **(Khuyến nghị) Chụp snapshot MS2 trước khi chạy** — flood có thể làm MS2 chậm/treo tạm, cần khôi phục nhanh.
3. Vào **Kali**, có sẵn `demo_dos_flood.sh`. Cần `sudo` vì hping3 gửi SYN raw cần quyền root.
4. (Tuỳ chọn, giúp video thuyết phục hơn) Đăng nhập **MS2** (`msfadmin`/`msfadmin`), copy sẵn `demo_victim_monitor.sh` vào đó — không cần network ngoài, chỉ cần có sẵn trong máy.

## Phần A — Quay tấn công trên Kali (~15–20 giây)
1. (Tuỳ chọn) Mở trước 1 cửa sổ MS2 chạy `bash demo_victim_monitor.sh` — để thấy song song cổng 21 bắt đầu dồn SYN_RECV.
2. Click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
3. Chạy: `sudo bash demo_dos_flood.sh`
4. Script tự in đồng hồ đếm giây + câu thoại ngay trên màn hình trong lúc gửi (~8 giây), đọc theo đúng câu đó — không cần nhớ.
5. Script tự dừng sau khi gửi đủ số gói (không phụ thuộc Ctrl+C).
6. Thấy "XONG phan DoS/flood" → Win+Alt+R dừng quay.

## Phần B — Quay SOC Console (~1–2 phút)
Làm theo đúng thứ tự trong `soc_hunt_checklist.md` (mở file đó song song khi quay — có sẵn query để copy-paste và câu thoại mẫu). Tóm tắt:
1. Mở `https://10.10.1.2` → Win+Alt+R bắt đầu quay.
2. Hunt, Last 15 minutes, query `event.dataset:conn AND source.ip:"10.10.10.10" AND destination.port:21` → chỉ histogram tăng vọt + 1 bản ghi `conn_state=S0`.
3. (Nếu có custom rule) thử thêm `event.dataset:alert AND source.ip:"10.10.10.10"`.
4. Kết luận rồi Win+Alt+R dừng quay:
   > "Phát hiện DoS/flood mô phỏng (1 nguồn) — MITRE T1498/T1499 — từ 10.10.10.10 tới 10.10.10.30:21. Bằng chứng chính: Zeek conn.log, S0 tăng vọt; custom alert (nếu có) là bổ sung."

## Bằng chứng lưu vào `03_evidence/UC05_dos/`
Danh sách đầy đủ + checklist Phần B: xem `soc_hunt_checklist.md`. Tóm tắt:
- Ảnh terminal Kali chạy flood (đang đếm giây).
- Ảnh terminal MS2 lúc SYN_RECV tăng vọt (nếu có quay song song bằng `demo_victim_monitor.sh`).
- Ảnh Hunt conn.log (số dòng S0 tăng vọt theo thời gian).
- Ảnh Alerts/custom rule (nếu có).
- Ảnh SOC Dashboards đỉnh lưu lượng (nếu xem được).
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nếu MS2 phản hồi chậm/treo tạm sau flood: khôi phục bằng snapshot đã chụp ở bước Chuẩn bị.
- Nếu không thấy alert: không phải lỗi — mục 10/UC05 trong thiết kế ghi rõ Pass chính dựa vào conn.log, không phụ thuộc Suricata.
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC05.
