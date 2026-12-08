# UC04 — Hướng dẫn quay demo SQL Injection vào DVWA

## Chuẩn bị (2 phút — làm 1 LẦN DUY NHẤT, trước khi quay)
1. Mở VMware. Bật **Security Onion (so-eval)**, **Kali**, **Ubuntu 22 (VIC)**.
2. Trong VIC, kiểm tra DVWA đã cài (`04_ubuntu_vic_services.sh`). Nếu DVWA chưa từng setup:
   - Trên trình duyệt máy thật (hoặc trong VM), mở `http://10.10.10.20/DVWA/setup.php` → bấm **"Create / Reset Database"**.
   - Đăng nhập `admin / password` → vào **DVWA Security** → chọn **Low** → Submit.
   - (Việc này script UC04 cũng tự làm lại mỗi lần chạy nên không bắt buộc làm tay, chỉ cần DB đã được tạo 1 lần.)
3. Vào **Kali**, có sẵn `demo_sqli_dvwa.sh` trong Terminal.

## Phần A — Quay tấn công trên Kali (~1 phút)
1. Click cửa sổ VMware (Kali) → Win+Alt+R bắt đầu quay.
2. Chạy: `bash demo_sqli_dvwa.sh`
3. Script: đăng nhập DVWA → đặt Security=Low → gửi 1 request chứa payload `UNION SELECT NULL,NULL-- -` vào tham số `id` → gửi 1 request đối chứng `id=1` bình thường.
4. Nói: **"Gửi một tham số chứa cú pháp SQL (UNION SELECT) vào ô nhập của DVWA — đây là một SQL injection attempt. Payload này có thể xem trực tiếp trong HTTP vì DVWA chạy HTTP không mã hoá."**
5. (Tuỳ chọn) Mở `/tmp/uc04_sqli_response.html` bằng `cat` để cho thấy có dữ liệu/lỗi DBMS trả về hay không — đây là mức "khai thác thành công" nếu có.
6. Thấy "XONG phan SQL Injection" → Win+Alt+R dừng quay.

## Phần B — Quay SOC Console (~1–2 phút)
1. Mở `https://10.10.1.2` → Win+Alt+R bắt đầu quay.
2. Vào **Hunt**, Last 15 minutes, chạy lần lượt:
   - `event.dataset:http AND source.ip:"10.10.10.10" AND destination.ip:"10.10.10.20"` (**http.log**) → thấy 2 request tới `/vulnerabilities/sqli/`.
   - Mở request có `uri` chứa `UNION`/`SELECT`/`--` → chỉ vào trường `uri` cho thấy payload, so với request đối chứng `id=1` không có payload.
3. (Tuỳ chọn) Vào **Alerts** xem có cảnh báo SQLi (rule ET WEB_SERVER) không — không có vẫn kết luận được bằng http.log (bằng chứng chính là "attempt", không phụ thuộc alert).
4. Nói: **"http.log ghi lại URI chứa chuỗi SQL injection — chứng minh có hành vi thử, bất kể khai thác có thành công hay không."**
5. Kết luận rồi Win+Alt+R dừng quay:
   > "Phát hiện SQL Injection attempt vào DVWA trên 10.10.10.20, từ 10.10.10.10. Bằng chứng chính: Zeek http.log (uri chứa payload); Suricata alert (nếu có) là bổ sung."

## Bằng chứng lưu vào `03_evidence/UC04_sqli/`
- Ảnh terminal Kali chạy script.
- Nội dung `/tmp/uc04_sqli_response.html` (nếu có dữ liệu/lỗi DBMS đáng chú ý).
- Ảnh Hunt http.log (uri payload) + request đối chứng.
- Ảnh Alerts (nếu có).
- 2 clip: Phần A + Phần B.

## Ghi chú
- Nếu script báo "KHÔNG lấy được user_token": DVWA chưa setup DB lần đầu → làm bước "Chuẩn bị" ở trên.
- Số cột UNION SELECT (2 cột NULL,NULL) khớp với truy vấn gốc DVWA security=low mặc định; nếu DVWA phiên bản khác lỗi cú pháp, mục tiêu NSM (thấy payload trong http.log) vẫn đạt — không cần sửa.
- File chi tiết lý thuyết/MITRE: `01_SECURITY_ONION_LAB_2.md` mục UC04.
