@echo off
cd /d "%~dp0..\jenkins"
docker compose up -d --build jenkins-agent
echo.
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo.
docker logs --tail 15 fa23-bse-063-jenkins-agent
pause
