@echo off
setlocal
title Levi's Downloader - Builder
cd /d "%~dp0"

echo ===================================================
echo   Levi's Downloader - Release Build
echo ===================================================
echo.
rem Output: release\LevisDownloader-win-x64.zip (a folder app: LevisDownloader.exe + _internal\).
rem The zip name never changes, so .../releases/latest/download/LevisDownloader-win-x64.zip always works,
rem and the app's quiet updater looks for exactly this name.

set "PATH=C:\Program Files\nodejs;%PATH%"

echo [*] Step 1/4: Building the UI with Vite...
pushd app_frontend\youtube-downloader
call npm.cmd run build
if errorlevel 1 (
    echo [ERROR] UI build failed!
    popd & goto fail
)
popd

echo [*] Step 2/4: Copying the UI to app_backend\web...
rem Kept apart from PyInstaller's own output folder: the old build copied the UI into app_backend\dist,
rem where the previous exe also lived, so every release bundled the one before it (~100 MB more each time).
if exist "app_backend\web" rmdir /s /q "app_backend\web"
xcopy /E /Y /I /Q "app_frontend\youtube-downloader\dist\*" "app_backend\web\" >nul

echo [*] Step 3/4: Checking the bundled tools...
if not exist "app_backend\tools\aria2c.exe" (
    echo [WARN] app_backend\tools\aria2c.exe is missing: this build has no Turbo downloads.
    echo        Put aria2c.exe there ^(https://github.com/aria2/aria2/releases^) and build again.
)
for %%T in (yt-dlp.exe ffmpeg.exe ffprobe.exe) do (
    if exist "app_backend\tools\%%T" echo [INFO] app_backend\tools\%%T is not bundled: the app downloads it on the first start.
)

echo [*] Step 4/4: Building the app folder with PyInstaller...
python -m pip install --user --quiet pyinstaller
pushd app_backend
python -m PyInstaller LevisDownloader.spec --noconfirm --clean --distpath ..\release\build --workpath ..\release\work
if errorlevel 1 (
    echo [ERROR] PyInstaller build failed!
    popd & goto fail
)
popd

if exist "release\LevisDownloader-win-x64.zip" del "release\LevisDownloader-win-x64.zip"
powershell -NoProfile -Command "Compress-Archive -Path 'release\build\LevisDownloader\*' -DestinationPath 'release\LevisDownloader-win-x64.zip' -CompressionLevel Optimal"
if errorlevel 1 goto fail

echo.
echo [SUCCESS] release\LevisDownloader-win-x64.zip
powershell -NoProfile -Command "$z = Get-Item 'release\LevisDownloader-win-x64.zip'; '  Size:    {0:N1} MB' -f ($z.Length / 1MB); '  SHA-256: ' + (Get-FileHash $z.FullName).Hash"
echo.
echo   Test it: unzip it somewhere and run LevisDownloader.exe.
echo   Release: bump CURRENT_VERSION in app_backend\backend.py first, then
echo     gh release create vX.Y.Z release\LevisDownloader-win-x64.zip --title "vX.Y.Z" --notes "..."
echo.
if /i not "%~1"=="nopause" pause
exit /b 0

:fail
if /i not "%~1"=="nopause" pause
exit /b 1
