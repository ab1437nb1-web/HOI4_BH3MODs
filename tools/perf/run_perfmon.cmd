@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0BH3_HOI4_PerfMon.ps1" %*
if errorlevel 1 pause
