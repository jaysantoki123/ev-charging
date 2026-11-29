@echo off
set PATH=C:\laragon\bin\nodejs\node-v14;%PATH%
cd /d "%~dp0"
echo Starting VoltNetwork Node MVC Backend...
npm run dev
pause
