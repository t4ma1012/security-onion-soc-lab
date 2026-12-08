# RUNBOOK — Thứ tự dựng lab (đọc cái này trước)

Mục tiêu IP:
- Security Onion: quản lý 10.10.1.2 (VMnet1), sniff không IP (VMnet10)
- Kali (ATK): 10.10.1.10 (VMnet1), 10.10.10.10 (VMnet10)
- Ubuntu 22 (VIC): 10.10.1.20 (VMnet1), 10.10.10.20 (VMnet10)
- MS2: 10.10.10.30 (VMnet10)
- Máy thật (host): 10.10.1.1 (VMnet1)

## B1. Gắn card mạng (làm trong VMware, bằng chuột)
Với **Kali** và **Ubuntu 22**: VM > Settings > Add > Network Adapter > Custom:
  - thêm 1 card = VMnet1, thêm 1 card = VMnet10. Giữ card NAT (VMnet8) để tải phần mềm, gỡ sau.
Với **MS2**: đổi card đang có thành Custom VMnet10 (MS2 không cần internet).
Security Onion: đã có đủ 3 card (VMnet1/VMnet10/NAT) — không cần thêm.

## B2. Đặt IP tĩnh trong từng máy
- Kali: chạy `02_kali_atk_network.sh`
- Ubuntu 22: chạy `03_ubuntu_vic_network.sh`
- MS2: chạy `05_ms2_network.sh`
(Script tự dò tên card theo địa chỉ MAC/thứ tự, nhưng NÊN kiểm tra lại bằng `ip -brief a`.)

## B3. Kiểm tra "nhìn thấy traffic" (visibility) trên Security Onion
- Chạy `06_visibility_test.sh` (một bên bắt gói trên card sniff, một bên ping).

## B4. Dịch vụ trên VIC (Ubuntu 22): FTP + web DVWA + Elastic Agent
- Chạy `04_ubuntu_vic_services.sh` (FTP + tài khoản test + web DVWA).
- Elastic Agent: enroll từ SOC Console (xem `07_elastic_agent_huongdan.md`).

## B5. Tường lửa Security Onion
- Xem `08_so_firewall_huongdan.md` (dùng lệnh so-firewall hoặc giao diện SOC).

## B6. Gỡ card NAT khỏi Security Onion (và ATK/VIC nếu không cần internet nữa)

## Phụ lục — Kiểm tra mạng Security Onion (quan trọng)
SO hiện hiển thị web interface ở 192.168.94.133 (IP NAT). Cần xác nhận card quản lý của SO
là VMnet1 = 10.10.1.2 (theo thiết kế). Trên console SO chạy:
    ip -brief a
- Nếu card quản lý đang là NAT → cân nhắc để máy thật truy cập SOC qua 10.10.1.2 (VMnet1).
- Card sniff (nối VMnet10) phải KHÔNG có IP.
Ghi lại kết quả vào 02_configs/ để đối chiếu thiết kế.
