@echo off
cd /d "%~dp0..\jenkins"
if not exist "%~dp0output" mkdir "%~dp0output"
docker compose up -d jenkins-controller
echo Waiting for Jenkins to start...
timeout /t 60 /nobreak >nul
echo.
echo Initial admin password:
docker exec fa23-bse-063-jenkins-controller cat /var/jenkins_home/secrets/initialAdminPassword
docker exec fa23-bse-063-jenkins-controller cat /var/jenkins_home/secrets/initialAdminPassword > "%~dp0output\initial-password.txt"
echo.
docker ps
docker ps > "%~dp0output\docker-ps.txt" 2>&1
pause
