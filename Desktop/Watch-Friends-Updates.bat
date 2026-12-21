@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
echo Only use a trusted shared folder containing forge-latest.json and its FORGE release ZIP.
set /p Shared="Shared folder path: "
py -3 update_addons.py --shared "%Shared:"=%" --watch
pause
