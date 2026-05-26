@echo off
setlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0PREPARAR_AMBIENTE.ps1"

exit /b %ERRORLEVEL%
