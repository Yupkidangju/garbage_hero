@echo off
setlocal
set "ENGINE=godot.exe"
if defined GODOT_PATH (
  if exist "%GODOT_PATH%" (
    set "ENGINE=%GODOT_PATH%"
  ) else (
    echo [WARN] GODOT_PATH="%GODOT_PATH%" not found. Falling back to godot.exe on PATH.
  )
)
for /f "delims=" %%V in ('"%ENGINE%" --version 2^>nul') do set "VER=%%V"
echo %VER% | findstr /b /c:"4.7.2" >nul
if errorlevel 1 (
  echo [WARN] Expected Godot 4.7.2, detected "%VER%".
)
"%ENGINE%" --headless --path "%~dp0game" --import
if errorlevel 1 (
  pause
  exit /b 1
)
start "" "%ENGINE%" --path "%~dp0game"
