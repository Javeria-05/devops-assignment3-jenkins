import json
import os
from datetime import datetime

from flask import Flask, jsonify, request

BASE = os.path.dirname(os.path.abspath(__file__))
LATEST = os.path.join(BASE, "test-report.json")
HISTORY = os.path.join(BASE, "reports")

app = Flask(__name__)


@app.route("/report", methods=["POST"])
def receive_report():
    data = request.get_json(silent=True)
    if data is None:
        return jsonify(error="Request body must be JSON"), 400

    os.makedirs(HISTORY, exist_ok=True)
    name = f"report-build-{data.get('build_number', 'x')}-{data.get('overall_status', 'unknown')}.json"
    for path in (LATEST, os.path.join(HISTORY, name)):
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, indent=2)

    print(f"[{datetime.now():%H:%M:%S}] Report received: job {data.get('job_name')} "
          f"build #{data.get('build_number')} on {data.get('agent_name')} -> "
          f"{str(data.get('overall_status')).upper()} "
          f"(passed {data.get('passed')}, failed {data.get('failed')})", flush=True)
    return jsonify(saved=True, file=name), 200


@app.route("/report", methods=["GET"])
def latest_report():
    if not os.path.exists(LATEST):
        return jsonify(message="No report received yet"), 404
    with open(LATEST, encoding="utf-8") as f:
        return jsonify(json.load(f))


if __name__ == "__main__":
    print("Report receiver listening on http://0.0.0.0:5001/report")
    app.run(host="0.0.0.0", port=5001)
