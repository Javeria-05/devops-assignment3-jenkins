@echo off
cd /d "%~dp0.."
git init
git add .
git commit -m "Assignment 3: Jenkins CI pipeline with controller-agent setup"
git branch -M main
git remote remove origin 2>nul
git remote add origin https://github.com/Javeria-05/devops-assignment3-jenkins.git
git push -u origin main
pause
