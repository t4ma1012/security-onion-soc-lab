# Danh sách 7 Use Case — máy nào mở, chạy file gì, hướng dẫn quay ở đâu

Luôn cần: **Security Onion (so-eval)** bật, SOC Console `https://10.10.1.2` (`analyst@so.local`).
Chọn 3 UC mạnh nhất để demo kỹ nếu thiếu thời gian (theo thiết kế): **UC02, UC04, UC05**; các UC còn lại quay nhanh vẫn được, nhiều bằng chứng hơn cho báo cáo.

Mỗi UC là 1 folder riêng `scripts/UCxx/`, gồm script demo + `HUONG_DAN_QUAY.md`.

| UC | Tên | Máy cần mở thêm | Chạy trên máy nào | File chạy | Hướng dẫn quay |
|---|---|---|---|---|---|
| UC01 | Port Scan / Reconnaissance | Kali, MS2 | Kali (ATK) | `UC01/demo_portscan.sh` | `UC01/HUONG_DAN_QUAY.md` |
| UC02 | Brute-force FTP | Kali, MS2 | Kali (ATK) | `UC02/demo_bruteforce_ftp.sh` | `UC02/HUONG_DAN_QUAY.md` |
| UC03 | FTP File Access/Transfer Monitoring | Kali, MS2 | Kali (ATK) | `UC03/demo_ftp_file_monitor.sh` | `UC03/HUONG_DAN_QUAY.md` |
| UC04 | SQL Injection (DVWA) | Kali, Ubuntu 22 (VIC) | Kali (ATK) | `UC04/demo_sqli_dvwa.sh` | `UC04/HUONG_DAN_QUAY.md` |
| UC05 | DoS/Flood 1 nguồn | Kali, MS2 | Kali (ATK), cần `sudo` | `UC05/demo_dos_flood.sh` | `UC05/HUONG_DAN_QUAY.md` |
| UC06 | HTTP Data Exfiltration | Kali, Ubuntu 22 (VIC) | Kali: `UC06/atk_sink.py` · VIC: `UC06/vic_demo_exfil.sh` | 2 file (chạy cả 2 máy) | `UC06/HUONG_DAN_QUAY.md` |
| UC07 | Malware Delivery & C2 (mô phỏng) | Kali, Ubuntu 22 (VIC) + Elastic Agent trên VIC | Kali: `UC07/atk_prepare_and_serve.sh` · VIC: `UC07/vic_download_and_beacon.sh` | 2 file (chạy cả 2 máy) | `UC07/HUONG_DAN_QUAY.md` |

## Thứ tự quay gợi ý (gộp chuẩn bị, tiết kiệm thời gian bật/tắt máy)
1. Bật Security Onion, Kali, MS2, Ubuntu 22 (VIC) — bật hết 1 lần đầu, để chạy suốt buổi.
2. UC01 → UC02 → UC03 (đều Kali→MS2, làm liền mạch vì UC03 dùng lại credential của UC02).
3. UC04 → UC06 → UC07 (đều liên quan Ubuntu 22/VIC và/hoặc DVWA).
4. UC05 (làm riêng, vì cần snapshot MS2 trước/sau do có thể làm MS2 chậm/treo tạm).
5. Sau mỗi UC: lưu bằng chứng vào đúng thư mục `03_evidence/UCxx_.../` (đã tạo sẵn).

## Quy ước quay chung (mọi UC)
- Quay bằng **Win+Alt+R** (Game Bar), chỉ quay 1 cửa sổ đang active — click đúng cửa sổ (VMware hoặc trình duyệt) trước khi bấm.
- Mỗi UC có 2 clip: **Phần A** (chạy script tấn công/thao tác, nói 1 câu mô tả hành vi + MITRE) và **Phần B** (SOC Console, chạy Hunt query, chỉ vào field bằng chứng, đọc câu kết luận in sẵn trong file hướng dẫn).
- Nói đúng theo câu kết luận trong từng `UCxx/HUONG_DAN_QUAY.md` để khớp với báo cáo (MITRE ID, tên log, Pass/Fail không phụ thuộc Alert khi chưa xác minh rule).
