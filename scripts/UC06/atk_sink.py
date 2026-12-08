#!/usr/bin/env python3
# UC06 - DEMO HTTP Data Exfiltration: diem nhan (sink) TREN KALI (ATK) 10.10.10.10
# Chay: python3 -I atk_sink.py    (cong 8080, chi dung trong lab co lap)
# SimpleHTTPRequestHandler goc chi xu ly GET/HEAD, KHONG co do_POST -> phai dung listener nay
# de nhan duoc body cua VIC gui toi (xem dinh chinh trong 01_SECURITY_ONION_LAB_2.md UC06).
from http.server import BaseHTTPRequestHandler, HTTPServer

class Sink(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get('Content-Length', 0))
        body = self.rfile.read(length)
        print(f"[sink] {self.path} len={length} body={body[:64]!r}")
        self.send_response(200); self.end_headers(); self.wfile.write(b"OK")

if __name__ == "__main__":
    print("UC06 sink dang lang nghe tren 10.10.10.10:8080 (Ctrl+C de dung)")
    HTTPServer(("10.10.10.10", 8080), Sink).serve_forever()
