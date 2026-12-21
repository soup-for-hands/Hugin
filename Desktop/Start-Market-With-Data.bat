@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
echo This starts the free market collector and refreshes the community knowledge index every 12 hours.
py -3 forge_desktop.py --provider umbral --region eu --rules pvp --side horde --auto-community
pause
