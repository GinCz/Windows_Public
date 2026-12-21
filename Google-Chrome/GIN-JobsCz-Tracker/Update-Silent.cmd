@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

set "INSTALL_DIR=%LOCALAPPDATA%\GIN-JobsCz-Tracker"
set "RAW_ROOT=https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker"
set "MANIFEST_URL=%RAW_ROOT%/manifest.json?t=%RANDOM%%RANDOM%"
set "TMP_MANIFEST=%TEMP%\gin_jt_manifest_upd.json"
set "VER=v009"

echo [GIN Job Tracker] Checking latest version on GitHub...
curl.exe -fsSL --retry 2 "%MANIFEST_URL%" -o "%TMP_MANIFEST%"
if errorlevel 1 exit /b 1

for /f "tokens=2 delims=:," %%A in ('findstr /C:"version_name" "%TMP_MANIFEST%"') do (
    set "RAW_VER=%%~A"
    set "RAW_VER=!RAW_VER: =!"
    set "RAW_VER=!RAW_VER:"=!"
    if not "!RAW_VER!"=="" set "VER=!RAW_VER!"
)
del /f /q "%TMP_MANIFEST%" >nul 2>&1

set "ZIP_URL=%RAW_ROOT%/GIN-JobsCz-Tracker_%VER%.zip?t=%RANDOM%%RANDOM%"
set "TMP_ZIP=%TEMP%\GIN-JobsCz-Tracker_%VER%_upd.zip"

echo [GIN Job Tracker] Downloading %VER%...
curl.exe -fsSL --retry 3 --retry-delay 1 "%ZIP_URL%" -o "%TMP_ZIP%"
if errorlevel 1 exit /b 1

echo [GIN Job Tracker] Closing Cent Browser...
taskkill /F /IM chrome.exe /T >nul 2>&1
timeout /t 2 /nobreak >nul

if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
tar.exe -xf "%TMP_ZIP%" -C "%INSTALL_DIR%"
del /f /q "%TMP_ZIP%" >nul 2>&1

set "CENT_EXE=%LOCALAPPDATA%\CentBrowser\Application\chrome.exe"
if not exist "%CENT_EXE%" set "CENT_EXE=%ProgramFiles%\CentBrowser\Application\chrome.exe"
if not exist "%CENT_EXE%" set "CENT_EXE=%ProgramFiles(x86)%\CentBrowser\Application\chrome.exe"

set "ACTIVE_PROFILE=Default"
for /f "usebackq delims=" %%P in (`powershell.exe -NoProfile -Command "$ud = Join-Path $env:LOCALAPPDATA 'CentBrowser\User Data'; if (Test-Path $ud) { $p = Get-ChildItem -Path $ud -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' } | ForEach-Object { Get-Item (Join-Path $_.FullName 'Preferences') -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if ($p) { $p.Directory.Name } }"`) do (
    if not "%%P"=="" set "ACTIVE_PROFILE=%%P"
)

if exist "%CENT_EXE%" (
    echo [GIN Job Tracker] Relaunching Cent Browser in profile "%ACTIVE_PROFILE%"...
    start "" "%CENT_EXE%" --profile-directory="%ACTIVE_PROFILE%" --restore-last-session
)
exit /b 0
