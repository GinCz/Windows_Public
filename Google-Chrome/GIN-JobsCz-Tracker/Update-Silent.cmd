@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

set "INSTALL_DIR=%LOCALAPPDATA%\GIN-JobsCz-Tracker"
set "MANIFEST_URL=https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker/manifest.json"
set "RAW_BASE=https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker"
set "TMP_MANIFEST=%TEMP%\gin_jt_manifest_upd.json"
set "VER=v007"

echo [GIN Job Tracker] Updating from GitHub...
curl.exe -fsSL "%MANIFEST_URL%" -o "%TMP_MANIFEST%"
if errorlevel 1 exit /b 1

for /f "tokens=2 delims=:," %%A in ('findstr /C:"version_name" "%TMP_MANIFEST%"') do (
    set "RAW_VER=%%~A"
    set "RAW_VER=!RAW_VER: =!"
    set "RAW_VER=!RAW_VER:"=!"
    if not "!RAW_VER!"=="" set "VER=!RAW_VER!"
)
del /f /q "%TMP_MANIFEST%" >nul 2>&1

set "ZIP_URL=%RAW_BASE%/GIN-JobsCz-Tracker_%VER%.zip"
set "TMP_ZIP=%TEMP%\GIN-JobsCz-Tracker_%VER%_upd.zip"

curl.exe -fsSL "%ZIP_URL%" -o "%TMP_ZIP%"
if errorlevel 1 exit /b 1

if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
tar.exe -xf "%TMP_ZIP%" -C "%INSTALL_DIR%"
del /f /q "%TMP_ZIP%" >nul 2>&1

set "CENT_EXE=%LOCALAPPDATA%\CentBrowser\Application\chrome.exe"
if not exist "%CENT_EXE%" set "CENT_EXE=%ProgramFiles%\CentBrowser\Application\chrome.exe"
if not exist "%CENT_EXE%" set "CENT_EXE=%ProgramFiles(x86)%\CentBrowser\Application\chrome.exe"

if exist "%CENT_EXE%" (
    taskkill /IM chrome.exe /T >nul 2>&1
    timeout /t 2 /nobreak >nul
    start "" "%CENT_EXE%" --restore-last-session
)
exit /b 0
