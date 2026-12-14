@echo off
docker stop fa23-bse-063-jenkins-agent
docker ps -a --format "table {{.Names}}\t{{.Status}}"
pause
