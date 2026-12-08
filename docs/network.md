# Cấu hình mạng VMware (host-level) — ĐÃ KIỂM CHỨNG

Nguồn: đọc trực tiếp trong Virtual Network Editor lúc 2026-11-21 00:47 (UTC+7).

| VMnet | Type | Host virtual adapter | DHCP | Subnet | Mask | Vai trò |
|---|---|---|---|---|---|---|
| **VMnet1** | Host-only | **Có** (→ host = 10.10.1.1) | **Tắt** | 10.10.1.0 | 255.255.255.0 | Management |
| **VMnet8** | NAT | Có | Bật | 192.168.94.0 | 255.255.255.0 | NAT tạm thời (tải package) |
| **VMnet10** | Host-only (Custom) | **KHÔNG** (isolated) | **Tắt** | 10.10.10.0 | 255.255.255.0 | Lab isolated, no-gateway |

## Kết luận
- Nền tảng mạng host **đã đúng 100% so với thiết kế** — KHÔNG cần sửa, KHÔNG cần quyền admin.
- VMnet1: host-only + host adapter (host có IP 10.10.1.1) + DHCP tắt → đặt IP tĩnh cho VM. Đúng.
- VMnet10: host-only, KHÔNG host adapter, DHCP tắt → mạng lab cô lập, không gateway. Đúng tiêu chí đồ án.
- VMnet8 NAT giữ để tải package; gỡ khỏi SO sau khi cài xong (theo thiết kế).
