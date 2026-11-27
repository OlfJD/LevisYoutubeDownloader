@echo off
setlocal
title Levi's Downloader - Dev Runner
cd /d "%~dp0"

echo ===================================================
echo   Levi's Downloader (Dev Version)
echo   Universal Downloader ^& Master Video-to-GIF Studio
echo ===================================================
echo.

where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not found in your PATH!
    echo Please ensure Python 3.8+ is installed.
    echo.
    pause
    exit /b 1
)

if not exist "app_backend\web\index.html" (
    echo [*] Building the UI once ^(app_backend\web is missing^)...
    set "PATH=C:\Program Files\nodejs;%PATH%"
    pushd app_frontend\youtube-downloader
    call npm.cmd install --no-audit --no-fund >nul
    call npm.cmd run build
    popd
    xcopy /E /Y /I /Q "app_frontend\youtube-downloader\dist\*" "app_backend\web\" >nul
)

echo [*] Launching Levi's Downloader Backend...
cd app_backend
python backend.py

if %errorlevel% neq 0 (
    echo.
    echo [!] Application exited with code %errorlevel%.
    pause
)
