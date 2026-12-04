#!/usr/bin/env python3
"""Minimal HTTP server hosting a download page for builds/islet_bloom.apk on port 8888."""

import hashlib
import html
import os
import sys
from http import HTTPStatus
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
APK_PATH = os.path.join(PROJECT_ROOT, "builds", "islet_bloom.apk")
PORT = int(os.environ.get("APK_SERVER_PORT", "8888"))


def _file_info(path: str) -> tuple[int, str]:
    size = os.path.getsize(path)
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while chunk := f.read(1024 * 1024):
            h.update(chunk)
    return size, h.hexdigest()


class ApkDownloadHandler(BaseHTTPRequestHandler):
    apk_size: int = 0
    apk_sha256: str = ""

    def do_HEAD(self) -> None:
        self._handle(send_body=False)

    def do_GET(self) -> None:
        self._handle(send_body=True)

    def _handle(self, send_body: bool) -> None:
        req_path = self.path.split("?", 1)[0]
        if req_path in ("/", "/index.html"):
            size_mb = self.apk_size / (1024 * 1024)
            body = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Nocturne Express — Android APK Download</title>
  <style>
    body {{
      margin: 0;
      min-height: 100vh;
      display: grid;
      place-items: center;
      font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif;
      background: linear-gradient(180deg, #78c2e8 0%, #dbf0f5 100%);
      color: #2c3d3c;
      padding: 20px;
    }}
    .card {{
      max-width: 440px;
      width: 100%;
      background: #faf5ec;
      border: 2px solid #d6c7ab;
      border-radius: 22px;
      padding: 28px 24px;
      box-shadow: 0 14px 32px rgba(20, 35, 38, 0.16);
      text-align: center;
    }}
    h1 {{ margin: 0 0 6px; font-size: 2rem; }}
    p.sub {{ margin: 0 0 20px; color: #5f6f6a; }}
    .btn {{
      display: inline-block;
      width: 100%;
      box-sizing: border-box;
      padding: 16px 20px;
      border-radius: 16px;
      background: #479e73;
      color: #fff;
      font-weight: 700;
      font-size: 1.15rem;
      text-decoration: none;
      border: 2px solid #38805c;
    }}
    .btn:hover {{ background: #54b283; }}
    .meta {{
      margin-top: 18px;
      font-size: 0.85rem;
      color: #5f6f6a;
      word-break: break-all;
      line-height: 1.5;
    }}
  </style>
</head>
<body>
  <main class="card">
    <h1>Nocturne Express</h1>
    <p class="sub">Orient Express Mystery Puzzle • Landscape Mobile APK (arm64-v8a + x86_64)</p>
    <a class="btn" href="/islet_bloom.apk" download="nocturne_express.apk">Download APK ({size_mb:.1f} MB)</a>
    <div class="meta">
      <div>Package: <code>com.isletbloom.game</code></div>
      <div>Size: {self.apk_size:,} bytes</div>
      <div>SHA-256: <code>{html.escape(self.apk_sha256[:16])}…</code></div>
    </div>
  </main>
</body>
</html>
""".encode("utf-8")
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            if send_body:
                self.wfile.write(body)
            return

        if req_path == "/islet_bloom.apk":
            if not os.path.isfile(APK_PATH):
                self.send_error(HTTPStatus.NOT_FOUND, "APK not found")
                return
            size = os.path.getsize(APK_PATH)
            self.send_response(HTTPStatus.OK)
            self.send_header("Content-Type", "application/vnd.android.package-archive")
            self.send_header("Content-Disposition", 'attachment; filename="islet_bloom.apk"')
            self.send_header("Content-Length", str(size))
            self.end_headers()
            if send_body:
                with open(APK_PATH, "rb") as f:
                    while chunk := f.read(256 * 1024):
                        self.wfile.write(chunk)
            return

        self.send_error(HTTPStatus.NOT_FOUND, "Not Found")


def main() -> int:
    if not os.path.isfile(APK_PATH):
        print(f"ERROR: Missing APK at {APK_PATH}", file=sys.stderr)
        return 1

    size, digest = _file_info(APK_PATH)
    ApkDownloadHandler.apk_size = size
    ApkDownloadHandler.apk_sha256 = digest

    server = ThreadingHTTPServer(("0.0.0.0", PORT), ApkDownloadHandler)
    print(f"Serving Islet Bloom APK ({size} bytes) at http://0.0.0.0:{PORT}/", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()
    return 0


if __name__ == "__main__":
    sys.exit(main())
