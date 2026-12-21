@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
echo Downloading public community forever-db release (about 26 MB compressed).
py -3 forge_desktop.py --refresh-community
pause
