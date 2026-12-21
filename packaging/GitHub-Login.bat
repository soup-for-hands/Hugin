@echo off
cd /d "%~dp0"
echo Sign in with an account that can read soup-for-hands/Hugin.
"runtime\gh.exe" auth login --hostname github.com --web --git-protocol https
pause
