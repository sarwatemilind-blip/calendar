@echo off
setlocal
cd /d "%~dp0"
set PORT=8908
where py >nul 2>nul
if %errorlevel%==0 (set PY=py) else (
  where python >nul 2>nul
  if %errorlevel%==0 (set PY=python) else (
    echo Python is required to run the local server.
    pause
    exit /b 1
  )
)
start "" "http://127.0.0.1:%PORT%/index.html?v=36"
timeout /t 1 /nobreak >nul
%PY% -m http.server %PORT% --bind 127.0.0.1
