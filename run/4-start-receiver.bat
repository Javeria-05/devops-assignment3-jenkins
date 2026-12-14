@echo off
cd /d "%~dp0.."
pip install flask requests
python receiver\receiver.py
pause
