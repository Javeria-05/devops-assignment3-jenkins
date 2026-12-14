import json
import os
import xml.etree.ElementTree as ET
from datetime import datetime, timezone

tests = []
try:
    root = ET.parse("report.xml").getroot()
    for tc in root.iter("testcase"):
        result, msg = "passed", None
        for tag in ("failure", "error"):
            el = tc.find(tag)
            if el is not None:
                result = "failed"
                msg = el.get("message") or (el.text or "")[:500]
        if tc.find("skipped") is not None:
            result = "skipped"
        tests.append({"name": tc.get("name"), "result": result, "failure_message": msg})
except Exception as e:
    tests.append({"name": "test-execution", "result": "failed",
                  "failure_message": f"Could not read test results: {e}"})

passed = sum(t["result"] == "passed" for t in tests)
failed = sum(t["result"] == "failed" for t in tests)

report = {
    "job_name": os.getenv("JOB_NAME", "local"),
    "build_number": os.getenv("BUILD_NUMBER", "local"),
    "build_url": os.getenv("BUILD_URL", "local"),
    "agent_name": os.getenv("NODE_NAME", "local"),
    "branch": os.getenv("GIT_BRANCH", "local"),
    "commit_sha": os.getenv("GIT_COMMIT", "local"),
    "timestamp": datetime.now(timezone.utc).isoformat(),
    "tests": tests,
    "total": len(tests),
    "passed": passed,
    "failed": failed,
    "overall_status": "passed" if failed == 0 and tests else "failed",
}

with open("report.json", "w", encoding="utf-8") as f:
    json.dump(report, f, indent=2)

lines = [f"Job: {report['job_name']}  Build: #{report['build_number']}  Agent: {report['agent_name']}",
         f"Commit: {report['commit_sha']}",
         f"Overall: {report['overall_status'].upper()}",
         f"Total: {report['total']}  Passed: {passed}  Failed: {failed}", ""]
for t in tests:
    line = f"- {t['name']}: {t['result']}"
    if t["failure_message"]:
        line += f" ({t['failure_message'][:150]})"
    lines.append(line)
with open("summary.txt", "w", encoding="utf-8") as f:
    f.write("\n".join(lines) + "\n")
print("\n".join(lines))
