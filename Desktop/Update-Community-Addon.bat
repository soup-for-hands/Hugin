@echo off
cd /d "%~dp0"
where py >nul 2>nul || (echo Install Python 3.10+ from python.org first. & pause & exit /b 1)
echo This checks for community forever-db updates every hour while the window is open.
echo It will not overwrite the separate ForeverDB.net Companion addon or touch WTF.
py -3 update_addons.py --community --watch
pause
