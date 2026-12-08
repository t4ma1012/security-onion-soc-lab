# UC01 — Port Scan / Reconnaissance (kịch bản quay demo)

> Lưu ý: đây là bản nháp cũ. Để **chạy** dùng `demo_portscan.sh`, để **quay** theo `HUONG_DAN_QUAY.md` (nội dung đã gộp vào 2 file đó).

Phạm vi: CHỈ trong lab cô lập VMnet10. ATK = Kali 10.10.10.10, mục tiêu = MS2 10.10.10.30.

## Đoạn 1 — Tạo traffic quét (trên Kali)
    sudo nmap -sS -p 1-1024 -T4 10.10.10.30
Thuyết minh: "Máy ATK quét 1000 cổng đầu của MS2 để tìm dịch vụ đang mở."

## Đoạn 2 — Tìm dấu vết trên SOC Console
- Vào Hunt, chọn khoảng thời gian 15 phút gần nhất.
- Query: source.ip:10.10.10.10
- Query: source.ip:10.10.10.10 | groupby destination.port
Thuyết minh: "Một nguồn kết nối tới rất nhiều cổng khác nhau trong thời gian ngắn."

## Đoạn 3 — Bằng chứng Zeek conn.log
- Mở 1 bản ghi, chỉ vào conn_state (S0 / REJ).
Thuyết minh: "S0 = gửi SYN không được trả lời; REJ = bị từ chối. Nhiều bản ghi kiểu này từ một nguồn là đặc trưng quét cổng."

## Đoạn 4 — Alerts + kết luận
- Xem Alerts có cảnh báo dạng scan không (có thì bổ sung; không có vẫn kết luận được bằng Zeek).
Kết luận: "Phát hiện hành vi reconnaissance từ 10.10.10.10 tới 10.10.10.30. Bằng chứng chính: Zeek conn.log; Suricata alert là bổ sung nếu rule khớp."

## Bằng chứng cần lưu vào 03_evidence/UC01_portscan/
- Ảnh output nmap, ảnh Hunt groupby, ảnh 1 bản ghi conn.log, ảnh Alerts.
