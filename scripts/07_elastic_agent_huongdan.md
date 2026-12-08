# Elastic Agent trên VIC/ATK — hướng dẫn enroll (làm trên SOC Console)

Elastic Agent dùng để SO thu "host log" (phục vụ UC07 và đối chiếu network↔host).

Cách enroll (khuyến nghị, không gõ tay token):
1. Mở trình duyệt trên máy thật, vào SOC Console: https://10.10.1.2 (đăng nhập analyst@so.local).
2. Vào menu **Downloads** (hoặc **Administration → Agents / Elastic Fleet**).
3. SO cung cấp sẵn **lệnh cài Elastic Agent** cho Linux (đã kèm Fleet URL + token).
4. Copy lệnh đó, dán vào terminal của **VIC (Ubuntu 22)** và **ATK (Kali)**, chạy với sudo.
5. Agent cần nói chuyện với SO qua mạng **quản lý VMnet1** (10.10.1.2) → đảm bảo VIC/ATK đã có IP 10.10.1.20 / 10.10.1.10 trước.
6. Quay lại SOC Console → **Grid / Agents** kiểm tra agent đã "online".

Lưu ý: cổng Fleet/agent cụ thể do SO cấp trong lệnh — không cần nhớ. [NEED CONFIRMATION] nếu agent không online, kiểm tra tường lửa SO cho IP của VIC/ATK (xem 08).
