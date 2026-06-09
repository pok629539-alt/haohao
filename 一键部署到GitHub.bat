@echo off
chcp 65001 >nul
echo.
echo ========================================
echo    崔昊作品集 - GitHub 一键部署
echo ========================================
echo.
powershell -ExecutionPolicy Bypass -File "%~dp0部署到GitHub.ps1"
pause
