# UC06 — Hướng dẫn quay demo HTTP Data Exfiltration

## Chuẩn bị (1 phút)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali (đóng vai điểm nhận ngoài)**, **Ubuntu 22 (VIC, giả định đã bị chiếm)**.
2. Trên **Kali**: có sẵn `atk_sink.py`.
3. Trên **VIC**: có sẵn `vic_demo_exfil.sh`.

## Phần A — Quay trên Kali (vai điểm nhận) rồi quay trên VIC (vai máy bị chiếm) (~1–2 phút)
1. **Trên Kali**: mở Terminal, click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
   - Chạy: `python3 -I atk_sink.py` (để chạy nền, mở thêm 1 terminal khác hoặc Ctrl+Z rồi `bg`).
   - Nói: **"Đây là máy đóng vai điểm nhận bên ngoài, đang mở cổng 8080 chờ nhận dữ liệu."**
2. **Trên VIC**: click cửa sổ VMware (VIC) (nếu muốn tách clip, dừng quay Kali trước, bấm Win+Alt+R lại ở VIC).
   - Chạy: `bash vic_demo_exfil.sh`
   - Script: encode chuỗi test bằng base64 → POST tới `http://10.10.10.10:8080/upload`.
   - Nói: **"Giả định máy VIC đã bị chiếm, kẻ tấn công gửi dữ liệu nội bộ (đã encode base64, chỉ là dữ liệu test) ra ngoài qua HTTP — mô phỏng exfiltration, MITRE T1048.003."**
   - Quay lại terminal Kali, chỉ dòng `[sink] /upload len=... body=...` → chứng minh điểm nhận đã nhận được dữ liệu.
3. Win+Alt+R dừng quay.

## Phần B — Quay SOC Console (~1–2 phút)
1. Mở `https://10.10.1.2` → Win+Alt+R bắt đầu quay.
2. Vào **Hunt**, Last 15 minutes, chạy lần lượt:
   - `event.dataset:http AND source.ip:"10.10.10.20" AND destination.ip:"10.10.10.10"` (**http.log**) → thấy `method=POST`, `uri=/upload`, `request_body_len` lớn bất thường so với GET bình thường.
3. Pivot sang **PCAP** của phiên này, mở CyberChef (hoặc copy chuỗi body), dùng **"From Base64"** để giải mã → thấy lại `lab-test-data-123`.
4. Nói: **"http.log cho thấy một POST bất thường tới đích ngoài; giải mã base64 từ PCAP xác nhận đúng nội dung dữ liệu test bị đưa ra — đây là mức 'xác nhận' (Pass), không chỉ là nghi ngờ."**
5. Kết luận rồi Win+Alt+R dừng quay:
   > "Phát hiện HTTP data exfiltration mô phỏng — MITRE T1048.003 — từ VIC (10.10.10.20) ra ngoài (10.10.10.10). Bằng chứng: http.log (POST bất thường) + PCAP giải mã CyberChef khớp dữ liệu gốc."

## Bằng chứng lưu vào `03_evidence/UC06_http_exfil/`
- Ảnh terminal Kali: dòng `[sink] ...` nhận được dữ liệu.
- Ảnh terminal VIC chạy script.
- Ảnh Hunt http.log (POST, request_body_len, uri=/upload).
- Ảnh CyberChef giải mã base64 khớp `lab-test-data-123`.
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nhớ dừng `atk_sink.py` (Ctrl+C) sau khi quay xong.
- Nếu PCAP không đủ body (khối exfil lớn hơn ~1MB bị cắt bởi stream depth): không áp dụng ở đây vì dữ liệu test rất nhỏ.
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC06.
