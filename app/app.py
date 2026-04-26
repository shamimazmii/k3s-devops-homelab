import os
import socket
from datetime import datetime, timezone

from flask import Flask, jsonify, render_template_string

app = Flask(__name__)

HTML = """
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>k3s Flask Demo</title>
  <style>
    body { font-family: system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; margin: 0; background: #0f172a; color: #e2e8f0; }
    main { min-height: 100vh; display: grid; place-items: center; padding: 24px; }
    .card { max-width: 720px; width: 100%; background: #111827; border: 1px solid #334155; border-radius: 20px; padding: 32px; box-shadow: 0 24px 60px rgba(0,0,0,.35); }
    .badge { display: inline-block; padding: 6px 10px; border-radius: 999px; background: #064e3b; color: #a7f3d0; font-size: 14px; }
    h1 { font-size: clamp(30px, 5vw, 54px); margin: 20px 0 16px; }
    .grid { display: grid; gap: 16px; margin-top: 24px; }
    .box { background: #0b1120; border: 1px solid #1e293b; border-radius: 14px; padding: 18px; }
    .label { color: #94a3b8; font-size: 13px; text-transform: uppercase; letter-spacing: .08em; }
    .value { font-size: 18px; margin-top: 6px; word-break: break-word; }
    code { color: #67e8f9; }
  </style>
</head>
<body>
  <main>
    <section class="card">
      <span class="badge">Running on Kubernetes / k3s</span>
      <h1>Berjaya Deploy ke k3s!</h1>
      <p>Refresh browser beberapa kali. Kalau hostname bertukar, itu menunjukkan request kau sedang diagihkan ke replica Pod yang berbeza.</p>
      <div class="grid">
        <div class="box">
          <div class="label">Pod Hostname</div>
          <div class="value"><code>{{ hostname }}</code></div>
        </div>
        <div class="box">
          <div class="label">Server Time UTC</div>
          <div class="value"><code>{{ timestamp }}</code></div>
        </div>
        <div class="box">
          <div class="label">App Version</div>
          <div class="value"><code>{{ version }}</code></div>
        </div>
      </div>
    </section>
  </main>
</body>
</html>
"""


def payload():
    return {
        "message": "Berjaya Deploy ke k3s!",
        "hostname": socket.gethostname(),
        "timestamp_utc": datetime.now(timezone.utc).isoformat(),
        "version": os.getenv("APP_VERSION", "dev"),
    }


@app.get("/")
def index():
    data = payload()
    return render_template_string(
        HTML,
        hostname=data["hostname"],
        timestamp=data["timestamp_utc"],
        version=data["version"],
    )


@app.get("/api")
def api():
    return jsonify(payload())


@app.get("/healthz")
def healthz():
    return jsonify({"status": "ok"})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "8080")))
