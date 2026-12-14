@echo off
cd /d "%~dp0..\jenkins"
docker compose up -d jenkins-controller
echo Waiting for Jenkins to start...
timeout /t 40 /nobreak >nul
echo.
echo Initial admin password:
docker exec fa23-bse-063-jenkins-controller cat /var/jenkins_home/secrets/initialAdminPassword
echo.
docker ps
pause
