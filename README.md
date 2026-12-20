# Assignment Submission Portal – Jenkins CI (CSC418 Assignment 3)

**Student:** Javeria Irum (FA23-BSE-063) · **Instructor:** Mr. Muhammad Kamran

A Flask portal where students submit their name, registration number, assignment title and submission URL. Every push to GitHub is tested automatically by a **Jenkins pipeline** that runs on a **Jenkins Agent**. The Controller only schedules the work. The test report is archived in Jenkins and sent to a local Flask report receiver.

## Architecture

| Component | Name | Role |
|---|---|---|
| Jenkins Controller container | `fa23-bse-063-jenkins-controller` | Jobs, build queue, scheduling, build history (0 built-in executors) |
| Jenkins Agent container | `fa23-bse-063-jenkins-agent` | Runs the pipeline (1 executor, Python 3) |
| Agent node / label | `fa23-bse-063-linux` | Pipeline runs only on this label |
| Pipeline job | `fa23-bse-063-assignment-pipeline` | Pipeline from SCM (this repository) |
| Controller volume | `fa23-bse-063-jenkins-home` | Jenkins data |
| Agent workspace volume | `fa23-bse-063-agent-workspace` | Agent workspace |
| Docker network | `fa23-bse-063-jenkins-network` | Controller ↔ Agent |
| Report receiver | `receiver/receiver.py` | Runs on the host (outside Docker), `0.0.0.0:5001` |

Resource limits: Controller 1.5 CPU / 1536 MB, Agent 1 CPU / 1 GB (see `jenkins/docker-compose.yml`).

## Project Structure

```
app.py                     Flask application (validation, save, list)
templates/, static/        HTML and CSS
tests/test_app.py          Automated tests (pytest)
scripts/generate_report.py Builds report.json from the real test results
scripts/send_report.py     Sends report.json to the receiver
receiver/receiver.py       Flask report receiver (port 5001)
Jenkinsfile                Declarative pipeline
jenkins/docker-compose.yml Controller + Agent containers, volumes, network, limits
jenkins/agent/Dockerfile   Agent image (inbound-agent + Python 3)
```

## Run the Application Locally

```bash
pip install -r requirements.txt
python app.py            # http://127.0.0.1:5000
python -m pytest -v      # run the tests
```

## Start the Report Receiver (before every build)

```bash
python receiver/receiver.py
```
Reports are saved to `receiver/test-report.json` (latest) and `receiver/reports/` (one file per build).

## Jenkins Setup (Docker Desktop, Windows 11)

The Controller is configured automatically with **Jenkins Configuration as Code (JCasC)** (`jenkins/controller/casc.yaml`):

- Built-in node executors set to **0** (the Controller never runs builds)
- Admin user `admin` (password read from `jenkins/admin-login.txt`, not committed)
- Permanent agent node `fa23-bse-063-linux`, label `fa23-bse-063-linux`, 1 executor, remote root `/home/jenkins/agent`, inbound over WebSocket
- Pipeline job `fa23-bse-063-assignment-pipeline` (Pipeline script from SCM, branch `main`, `Jenkinsfile`) with SCM polling every minute

The Agent image (`jenkins/agent/Dockerfile`) adds Python 3 and Git to `jenkins/inbound-agent`. On start, `start-agent.sh` fetches the node secret from the Controller and connects automatically.

1. Create `jenkins/admin-login.txt` (see `admin-login.example.txt`):
   ```
   JENKINS_ADMIN_PASSWORD=<your password>
   ```
2. Build and start both containers:
   ```bash
   cd jenkins
   docker compose up -d --build
   ```
3. Open http://localhost:8081 and sign in as `admin`.

Helper scripts for Windows are in the `run/` folder (`start-jenkins.bat`, `4-start-receiver.bat`, `stop-agent.bat`, `start-agent.bat`, `show-stats.bat`, ...).

## Pipeline Stages

| Stage | What it does |
|---|---|
| Checkout | Checks out the revision that triggered the build |
| Environment Check | Prints job name, build number, agent name |
| Install Dependencies | Creates a venv and installs `requirements.txt` |
| Test | Runs pytest (JUnit XML). A failed test marks the build **FAILED**, but the next stages still run |
| Generate Report | Builds `report.json` with the real passed/failed counts |
| Archive Artifacts | Archives `report.json`, `report.xml`, `summary.txt` and publishes JUnit results |
| Send Report | POSTs the report to `http://host.docker.internal:5001/report` |

**Trigger:** SCM polling every minute (`pollSCM('* * * * *')`). A push to GitHub starts a build automatically.

## Test Cases

| Test | Expected result |
|---|---|
| Complete details and valid URL | Saved successfully |
| Missing registration number | Rejected |
| Invalid submission URL | Rejected and not saved |

## Useful Commands

```bash
docker ps                                   # both containers running
docker stats --no-stream                    # CPU / memory usage
docker stop fa23-bse-063-jenkins-agent      # stop the agent (builds wait in the queue)
docker start fa23-bse-063-jenkins-agent     # restart the agent (queued build runs)
docker exec fa23-bse-063-jenkins-agent ls /home/jenkins/agent/workspace
```


