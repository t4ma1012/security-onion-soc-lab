# UC07 — Hướng dẫn quay demo Malware Delivery & C2 (mô phỏng, vô hại)

> Chỉ dùng file test vô hại (`testfile.bin` ngẫu nhiên) và beacon HTTP định kỳ vô hại. **Không** có mã độc/reverse shell thực. Trọng tâm là **phát hiện**.

## Chuẩn bị (1 phút)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali (vai C2 server mô phỏng)**, **Ubuntu 22 (VIC)**.
2. Kiểm tra VIC có **Elastic Agent** đã enroll (xem `07_elastic_agent_huongdan.md`) — UC này cần đối chiếu network/host log.
3. Trên Kali: có sẵn `atk_prepare_and_serve.sh`. Trên VIC: có sẵn `vic_download_and_beacon.sh`.

## Phần A — Quay trên Kali rồi VIC (~2–3 phút quay chính, phần beacon chạy nền 5 phút)
1. **Trên Kali**: click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
   - Chạy: `bash atk_prepare_and_serve.sh` → tạo `testfile.bin` 64KB + in **hash SHA-256 gốc** (chụp màn hình giá trị này, cần để đối chiếu) → bắt đầu phục vụ HTTP cổng 8000.
   - Nói: **"Máy Kali đóng vai một C2 server mô phỏng, phục vụ 1 file test vô hại và nhận các kết nối beacon."**
   - Để terminal này chạy, không Ctrl+C.
2. **Trên VIC**: mở terminal mới, chạy `bash vic_download_and_beacon.sh`.
   - Script tải `testfile.bin` (so hash) → bắt đầu vòng lặp gửi request `/beacon` mỗi 30 giây, lặp 10 lần (~5 phút).
   - Nói: **"VIC tải một file từ ATK qua HTTP, sau đó mô phỏng hành vi beacon — kết nối định kỳ và vô hại tới cùng một đích, đặc trưng quan sát được của kênh C2."**
3. **Mẹo quay không lãng phí thời gian:** sau khi thấy 2–3 lần `beacon #1`, `#2`, `#3` in ra đúng cách mỗi 30s, có thể **dừng quay phần A ở đây** (Win+Alt+R) — không cần quay hết 5 phút chờ, để script tự chạy nền cho đủ số liệu trong SOC.

## Phần B — Quay SOC Console (~2 phút, nên quay SAU khi vòng lặp beacon đã chạy ít nhất 2–3 phút)
1. Mở `https://10.10.1.2` → Win+Alt+R bắt đầu quay.
2. Vào **Hunt**, Last 15 minutes, chạy lần lượt:
   - `event.dataset:files AND source.ip:"10.10.10.10"` (**files.log**) → bản ghi `fuid`, `mime_type`, `seen_bytes` của `testfile.bin`; nếu hashing đã bật, so `hash` với giá trị gốc đã chụp ở Phần A.
   - `event.dataset:conn AND source.ip:"10.10.10.20" AND destination.ip:"10.10.10.10"` (**conn.log**) → nhiều kết nối **cách đều ~30 giây**, duration/bytes tương tự nhau — mẫu beacon.
   - (Nếu Elastic Agent có trên VIC) xem **Host log** của VIC tương ứng thời điểm curl chạy — đối chiếu network↔endpoint.
3. Chỉ vào timestamp các dòng conn.log để cho thấy khoảng cách ~30s đều nhau.
4. Nói: **"files.log cho thấy file đã truyền qua mạng; conn.log cho thấy các kết nối cách đều — đây là đặc điểm beacon quan sát được, không khẳng định tuyệt đối là C2 thật nếu chỉ dựa một kết nối lạ."**
5. Kết luận rồi Win+Alt+R dừng quay:
   > "Phát hiện (a) tải file qua HTTP được Zeek ghi files.log, (b) mẫu beacon định kỳ ~30s trong conn.log từ VIC tới ATK — đặc điểm quan sát được của C2 (T1071/T1105), mô phỏng vô hại trong lab."

## Bằng chứng lưu vào `03_evidence/UC07_file_c2/`
- Ảnh hash gốc (Bước 1 trên Kali) + ảnh hash tải về (VIC) để so sánh.
- Ảnh terminal VIC: các dòng `beacon #1, #2, ...` kèm giờ.
- Ảnh Hunt files.log (fuid/mime_type/hash nếu có).
- Ảnh Hunt conn.log (nhiều kết nối cách đều).
- Ảnh host log Elastic Agent trên VIC (nếu có).
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nhớ dừng cả 2 script (Ctrl+C) sau khi quay xong; khôi phục snapshot VIC nếu cần.
- Nếu không có hash trong files.log: kết luận "hashing chưa bật", không phải lỗi phát hiện — vẫn giữ bằng chứng metadata.
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC07.
