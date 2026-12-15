@echo off
cd /d "%~dp0..\jenkins"
docker compose down -v
docker compose up -d --build
echo.
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
if not exist "%~dp0output" mkdir "%~dp0output"
docker ps > "%~dp0output\docker-ps.txt" 2>&1
echo DONE > "%~dp0output\start-done.txt"
pause
