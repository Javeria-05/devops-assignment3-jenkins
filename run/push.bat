@echo off
cd /d "%~dp0.."
git rm -q --ignore-unmatch jenkins/.env.example run/2-start-controller.bat run/3-start-agent.bat
git add .
git commit -m "Configure Jenkins with JCasC: controller image, auto-connecting agent, pipeline job"
git push
git log --oneline -3
git log --oneline -3 > "%~dp0output\git-log.txt"
pause
