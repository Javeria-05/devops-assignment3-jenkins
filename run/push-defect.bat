@echo off
cd /d "%~dp0.."
git add .
git commit -m "Introduce defect: registration number check removed"
git push
git log --oneline -3
pause
