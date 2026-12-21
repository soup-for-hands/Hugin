@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
py -3 forge_desktop.py --provider offline
pause
