# UC05 — Checklist đọc khi quay Phần B (SOC Console)

> Mở file này song song khi quay, đọc/đi theo đúng thứ tự — không cần nhớ query.

## 0. Trước khi quay
- [ ] Đã quay xong Phần A (Kali chạy `demo_dos_flood.sh`) — biết giờ:phút:giây lúc flood chạy.
- [ ] (Khuyến nghị) Mở sẵn 1 cửa sổ console MS2 chạy `bash demo_victim_monitor.sh` từ trước — song song làm bằng chứng "nạn nhân" độc lập với SOC.
- [ ] Win+Alt+R bắt đầu quay.

## 1. Đăng nhập
- [ ] Mở `https://10.10.1.2` → đăng nhập SOC Console.

## 2. Hunt — conn.log (bằng chứng chính)
- [ ] Vào **Hunt**, time range = **Last 15 minutes**.
- [ ] Dán đúng query:
  ```
  event.dataset:conn AND source.ip:"10.10.10.10" AND destination.port:21
  ```
- [ ] Đọc khi query chạy xong: **"Đây là conn.log từ Zeek, lọc nguồn 10.10.10.10 tới cổng 21."**
- [ ] Chỉ vào histogram thời gian → đọc: **"Thấy số dòng tăng vọt đúng vào lúc tôi chạy flood — chỉ trong vài giây."**
- [ ] Mở 1 bản ghi bất kỳ trong khoảng tăng vọt, chỉ vào trường `conn_state` → đọc: **"`conn_state = S0` nghĩa là bắt tay SYN không hoàn tất — đúng đặc trưng SYN flood."**

## 3. Hunt — alert (bổ sung, không bắt buộc)
- [ ] (Nếu đã có custom rule) Đổi query:
  ```
  event.dataset:alert AND source.ip:"10.10.10.10"
  ```
- [ ] Nếu CÓ alert: đọc **"Custom rule cũng bắn alert, bổ sung cho conn.log."**
- [ ] Nếu KHÔNG có: đọc **"Không có alert cũng không sao — bằng chứng chính của UC05 là conn.log S0 tăng vọt, không phụ thuộc Suricata."** (đừng coi là lỗi, đừng quay lại nhiều lần)

## 4. (Nếu có quay song song) Màn hình MS2
- [ ] Chuyển sang cửa sổ `demo_victim_monitor.sh` → chỉ vào số SYN_RECV tăng vọt đúng khung giờ với conn.log.
- [ ] Đọc: **"Song song, phía nạn nhân MS2 cũng thấy số kết nối SYN_RECV tăng vọt — hai bằng chứng độc lập khớp nhau."**

## 5. Kết luận (đọc nguyên văn rồi dừng quay)
> "Phát hiện DoS/flood mô phỏng (1 nguồn) — MITRE T1498/T1499 — từ 10.10.10.10 tới 10.10.10.30:21.
> Bằng chứng chính: Zeek conn.log, S0 tăng vọt; custom alert (nếu có) là bổ sung.
> Chỉ một nguồn duy nhất → đây là DoS, không phải DDoS."
- [ ] Win+Alt+R dừng quay.

## Bằng chứng cần chụp/lưu vào `03_evidence/UC05_dos/`
- [ ] Ảnh terminal Kali lúc flood chạy (đồng hồ đếm giây đang chạy).
- [ ] Ảnh terminal MS2 lúc SYN_RECV tăng vọt (nếu có quay song song).
- [ ] Ảnh Hunt conn.log (histogram + 1 bản ghi `conn_state=S0` phóng to).
- [ ] Ảnh Alerts/custom rule (nếu có).
- [ ] 2 clip: Phần A + Phần B (và clip MS2 nếu quay riêng).
