import os
import sys

import requests

url = os.getenv("RECEIVER_URL", "http://host.docker.internal:5001/report")
with open("report.json", encoding="utf-8") as f:
    body = f.read()

try:
    r = requests.post(url, data=body, headers={"Content-Type": "application/json"}, timeout=10)
    print(f"Report sent to {url}: HTTP {r.status_code} {r.text.strip()}")
    r.raise_for_status()
except Exception as e:
    print(f"Could not send report to {url}: {e}")
    sys.exit(1)
