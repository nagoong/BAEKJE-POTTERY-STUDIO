@echo off
setlocal
cd /d "%~dp0"
set "PORT=4173"
set "HOST=127.0.0.1"

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js was not found. Install Node.js, then run this file again.
  pause
  exit /b 1
)

curl --silent --fail http://127.0.0.1:4173/api/health >nul 2>&1
if not errorlevel 1 goto open_browser

start "BAEKJE POTTERY STUDIO server" /D "%~dp0" cmd /k node server.js
set "WAIT_COUNT=0"

:wait_for_server
curl --silent --fail http://127.0.0.1:4173/api/health >nul 2>&1
if not errorlevel 1 goto open_browser
set /a WAIT_COUNT+=1
if %WAIT_COUNT% geq 20 goto server_failed
timeout /t 1 /nobreak >nul
goto wait_for_server

:open_browser
start "" "http://127.0.0.1:4173/"
exit /b 0

:server_failed
echo The local server did not start. Check the server window for errors.
pause
exit /b 1
