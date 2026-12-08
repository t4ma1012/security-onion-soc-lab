# SOC Part B — Playbook hoàn chỉnh + Khắc phục sensor (UC05/06/07)

## 0) QUAN TRỌNG — Khôi phục Zeek sensor TRƯỚC
Cú flood 258k gói (UC05 lần đầu, --flood) đã làm **Zeek sensor quá tải**. Bằng chứng:
UC01–04 (trước flood) ghi đầy đủ; mọi traffic SAU flood (UC05 nhẹ, UC06) đều **0** trong SOC,
dù pipeline vẫn chạy. => sensor đang "mù", cần restart.

Trên **máy Security Onion** (console hoặc SSH vào SO), chạy:
```
sudo so-status          # xem dịch vụ nào FAIL (nhất là zeek)
sudo so-zeek-restart    # khởi động lại Zeek
# nếu vẫn thiếu: sudo so-sensor-restart
```
Đợi ~1–2 phút, chạy lại `sudo so-status` tới khi zeek OK. Sau đó chạy lại các UC còn thiếu.

## Quy ước quay Part B (mọi UC)
- Mở https://192.168.94.133/#/hunt , đăng nhập, Last 15 minutes.
- F11 fullscreen, bấm "Cancel" trên thanh "Claude..." nếu có, Snipping Tool quay full màn hình.

## UC05 — DoS / SYN flood (dùng script ĐÃ SỬA: -i u500 -c 5000, KHÔNG --flood)
Query: event.dataset:zeek.conn AND source.ip:10.10.10.10 AND destination.port:21
-> Total Found cao (hàng nghìn), timeline dồn 1-2 giây. Mở 1 bản ghi: connection.state = S0/S1.
Thuyết minh: "Hàng nghìn kết nối SYN tới cổng 21 từ 1 nguồn dồn trong 1-2 giây = SYN flood.
  1 nguồn -> DoS, KHÔNG phải DDoS. MITRE T1498/T1499. Bằng chứng: Zeek conn.log."
Ý cho báo cáo: --flood (~50k goi/s) làm sensor RỚT GÓI nên NSM không thấy gì;
  phải dùng tốc độ có kiểm soát để ghi được. Bài học: flood cực mạnh có thể làm mù NSM.

## UC06 — HTTP Data Exfiltration (chạy lại sau restart)
Chạy: Kali `python3 -I atk_sink.py` (nền) ; VIC `bash vic_demo_exfil.sh`.
Query chính: event.dataset:zeek.http AND source.ip:10.10.10.20 AND destination.ip:10.10.10.10
  -> mở bản ghi: http.method=POST, http.uri=/upload, http.request.body.length (lớn).
Nếu http trống nhưng conn có (Zeek chưa nhận 8080 là HTTP):
  source.ip:10.10.10.20 AND destination.ip:10.10.10.10 AND destination.port:8080  (xem conn.log).
Highlight: POST, /upload, request.body.length.
Thuyết minh: "VIC (giả định bị chiếm) POST dữ liệu base64 ra ngoài tới ATK 10.10.10.10:8080 —
  http.log thấy POST /upload bất thường. Pivot PCAP, giải base64 bằng CyberChef ra 'lab-test-data-123'.
  HTTP data exfiltration — MITRE T1048.003. Bằng chứng: http.log + PCAP giải mã."

## UC07 — Malware Delivery & C2 (2 máy; để beacon chạy >=3 phút)
Chạy: Kali `bash atk_prepare_and_serve.sh` (CHỤP dòng hash SHA-256) ;
      VIC  `bash vic_download_and_beacon.sh` (để chạy >=3 phút = ~6 beacon).
Query 1 (file tải qua mạng):
  event.dataset:zeek.files AND source.ip:10.10.10.10
  -> bản ghi testfile.bin: mime_type, seen_bytes, (hash nếu bật) -> so với hash gốc đã chụp.
Query 2 (mẫu beacon):
  event.dataset:zeek.conn AND source.ip:10.10.10.20 AND destination.ip:10.10.10.10 AND destination.port:8000
  -> nhiều kết nối CÁCH ĐỀU ~30s (nhìn cột Timestamp / timeline). Đây là mẫu beacon.
Highlight: khoảng cách ~30s giữa các Timestamp ; files.log (fuid/mime).
Thuyết minh: "VIC tải 1 file từ ATK qua HTTP (Zeek files.log ghi lại, hash khớp bản gốc),
  rồi kết nối định kỳ ~30s tới cùng đích — đặc trưng quan sát được của kênh C2.
  MITRE T1071 (Application Layer Protocol) + T1105 (Ingress Tool Transfer). Mô phỏng vô hại."

## (Tùy chọn) Script phụ đề tự chạy — dán vào Console trình duyệt (F12 > Console)
Sửa mảng STEPS (thời điểm ms, câu phụ đề). Bấm nút cam "BẮT ĐẦU" sau khi bật quay.
```javascript
(function(){
 var s=document.getElementById('__s')||document.body.appendChild(Object.assign(document.createElement('div'),{id:'__s'}));
 s.style.cssText='position:fixed;left:0;right:0;bottom:0;z-index:2147483647;background:rgba(0,0,0,.84);color:#fff;font:600 28px Arial;text-align:center;padding:20px';s.style.display='none';
 function set(t){s.textContent=t||'';s.style.display=t?'block':'none';}
 var b=document.getElementById('__b');if(b)b.remove();
 b=document.createElement('button');b.id='__b';b.textContent='▶ BẮT ĐẦU';
 b.style.cssText='position:fixed;left:50%;top:50%;transform:translate(-50%,-50%);z-index:2147483647;background:#e8590c;color:#fff;border:0;border-radius:14px;padding:26px 44px;font:700 26px Arial;cursor:pointer';
 document.body.appendChild(b);
 // SỬA Ở ĐÂY: {t: thoi_diem_ms, text:'cau phu de'}
 var STEPS=[
  {t:0,    text:'UC0x — ... (gioi thieu)'},
  {t:5000, text:'Query: ... (giai thich)'},
  {t:11000,text:'Bang chung chinh: ...'},
  {t:17000,text:'Ket luan + MITRE ...'},
  {t:23000,text:'✓ Xong UC0x'}
 ];
 b.onclick=function(){b.remove();STEPS.forEach(function(x){setTimeout(function(){set(x.text);},x.t);});};
})();
```
Muốn khung đỏ 1 trường: thêm vào bước đó:
`[...document.querySelectorAll('div,span,td')].find(e=>e.children.length===0&&e.textContent.trim()==='GIA_TRI').style.outline='3px solid #ff3b30';`
