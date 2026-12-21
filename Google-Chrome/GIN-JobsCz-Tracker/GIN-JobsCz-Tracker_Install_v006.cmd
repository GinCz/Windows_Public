@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

cls
echo ============================================================================
echo   GIN Job Tracker - 1-Click Installer (Cent Browser / Google Chrome)
echo   Repository: https://github.com/GinCz/Windows_Public
echo ============================================================================
echo.

set "INSTALL_DIR=%LOCALAPPDATA%\GIN-JobsCz-Tracker"
set "MANIFEST_URL=https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker/manifest.json"
set "RAW_BASE=https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker"
set "TMP_MANIFEST=%TEMP%\gin_jt_manifest.json"
set "VER=v006"

echo [1/4] Checking latest version on GitHub...
curl.exe -fsSL "%MANIFEST_URL%" -o "%TMP_MANIFEST%"
if errorlevel 1 (
    echo [WARN] Could not fetch manifest.json, falling back to %VER%.
) else (
    for /f "tokens=2 delims=:," %%A in ('findstr /C:"version_name" "%TMP_MANIFEST%"') do (
        set "RAW_VER=%%~A"
        set "RAW_VER=!RAW_VER: =!"
        set "RAW_VER=!RAW_VER:"=!"
        if not "!RAW_VER!"=="" set "VER=!RAW_VER!"
    )
)
del /f /q "%TMP_MANIFEST%" >nul 2>&1
echo       Latest version: %VER%

set "ZIP_URL=%RAW_BASE%/GIN-JobsCz-Tracker_%VER%.zip"
set "TMP_ZIP=%TEMP%\GIN-JobsCz-Tracker_%VER%.zip"

echo [2/4] Downloading %ZIP_URL%...
curl.exe -fsSL "%ZIP_URL%" -o "%TMP_ZIP%"
if errorlevel 1 (
    echo [ERROR] Download failed. Check internet connection or GitHub availability.
    pause
    exit /b 1
)

echo [3/4] Installing to "%INSTALL_DIR%"...
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
tar.exe -xf "%TMP_ZIP%" -C "%INSTALL_DIR%"
if errorlevel 1 (
    echo [ERROR] Extraction failed. Ensure Windows 10/11 tar.exe is available.
    del /f /q "%TMP_ZIP%" >nul 2>&1
    pause
    exit /b 1
)
del /f /q "%TMP_ZIP%" >nul 2>&1

echo [4/4] Copying folder path to clipboard...
echo|set /p="%INSTALL_DIR%" | clip.exe

echo.
echo ============================================================================
echo   INSTALLED SUCCESSFULLY (%VER%)!
echo   Folder: %INSTALL_DIR% (copied to clipboard!)
echo ============================================================================
echo.
echo   Next steps in Cent Browser / Chrome:
echo   1. Open: chrome://extensions/
echo   2. Enable "Developer mode" (top-right)
echo   3. Click "Load unpacked" and press Ctrl+V, then Enter
echo   4. Pin the icon to the top-right toolbar
echo.
echo   Future updates: Right-click the icon -^> "Update from GitHub"
echo ============================================================================

set "CENT_EXE=%LOCALAPPDATA%\CentBrowser\Application\chrome.exe"
if exist "%CENT_EXE%" (
    start "" "%CENT_EXE%" "chrome://extensions/"
) else (
    if exist "%ProgramFiles%\CentBrowser\Application\chrome.exe" (
        start "" "%ProgramFiles%\CentBrowser\Application\chrome.exe" "chrome://extensions/"
    )
)

pause
exit /b 0
