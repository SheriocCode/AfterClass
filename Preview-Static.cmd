@echo off
setlocal
set "ENGINE=E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64.exe"
if exist "%~dp0Godot_v4.6.1-stable_win64.exe" set "ENGINE=%~dp0Godot_v4.6.1-stable_win64.exe"
if not exist "%ENGINE%" (
  echo Place Godot_v4.6.1-stable_win64.exe next to this file.
  pause
  exit /b 1
)
start "" "%ENGINE%" --path "%~dp0." --script res://tests/xiaoman_review.gd -- --inspect
endlocal
