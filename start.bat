@echo off
cd /d "%~dp0"
start "svgoutline-server" cmd /k "python -m http.server 8091 || python3 -m http.server 8091"
timeout /t 1 /nobreak >nul
start "" http://localhost:8091
