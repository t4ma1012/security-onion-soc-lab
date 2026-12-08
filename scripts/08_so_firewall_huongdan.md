# Tường lửa Security Onion — cho đúng thiết kế

Mục tiêu: chỉ MÁY THẬT (10.10.1.1) được vào SOC Console/SSH; ATK/VIC chỉ được mở cổng Elastic Agent.

Cách 1 — Giao diện SOC (dễ):
- SOC Console → **Administration → Configuration → Firewall → Host Groups**.
- Thêm 10.10.1.1 vào nhóm **analyst** (được vào 443/22).
- Thêm 10.10.1.10 (ATK) và 10.10.1.20 (VIC) vào nhóm **elastic_agent_endpoint** (chỉ mở cổng agent).
- KHÔNG thêm ATK/VIC vào nhóm analyst.

Cách 2 — Dòng lệnh trên SO:
- `sudo so-firewall` (xem trợ giúp), hoặc chỉnh trong giao diện là đủ cho lab.

Kiểm chứng (từ ATK): `curl -k --max-time 5 https://10.10.1.2` phải BỊ CHẶN (timeout).
[NEED CONFIRMATION] tên nhóm host group chính xác theo phiên bản SO 3.3.
