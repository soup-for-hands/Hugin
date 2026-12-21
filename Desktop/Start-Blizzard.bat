@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
echo The EU house 113 mapping is provisional. Verify against the in-game AH.
echo Enter your own Blizzard Developer Portal API credentials. Not saved.
py -3 forge_desktop.py --provider blizzard --region eu --house 113
pause
