@echo off
cd /d "%~dp0.."
git add .
git commit -m "Fix defect: restore registration number check"
git push
git log --oneline -3
pause
