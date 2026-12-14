@echo off
echo === Agent workspace ===
docker exec fa23-bse-063-jenkins-agent ls -la /home/jenkins/agent/workspace
echo.
docker exec fa23-bse-063-jenkins-agent ls -la /home/jenkins/agent/workspace/fa23-bse-063-assignment-pipeline
pause
