@echo off
cd /d "%~dp0.."
echo Installing receiver dependencies...
python -m pip install --quiet flask requests
echo.
python receiver\receiver.py
pause
