@echo off
docker start fa23-bse-063-jenkins-agent
docker ps --format "table {{.Names}}\t{{.Status}}"
pause
