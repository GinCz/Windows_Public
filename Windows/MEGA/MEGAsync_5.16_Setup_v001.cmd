:: ==========================================================================================
:: FILE: MEGAsync_5.16_Setup_v001.cmd
:: DESCRIPTION: Hybrid Local/CDN Installer for MEGAsync v5.16 (Classic Red Tray Icon)
::              Locks auto-update (MEGAupdater.exe) to preserve the red icon permanently.
:: ==========================================================================================
@echo off
chcp 65001 >nul
cls

:: Auto-Elevate to Administrator (supports spaces and special chars in path)
fltmc >nul 2>&1
if errorlevel 1 (
    powershell -NoProfile -Command "Start-Process cmd.exe -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
title MEGAsync v5.16 Setup - Classic Red Tray Icon [v001]

:: PowerShell Parking Zone
for /L %%i in (1,1,4) do echo.
powershell -NoProfile -Command "Write-Host ' ░▒▓█░▒▓█░▒▓█░▒▓█░▒▓█  P O W E R S H E L L   P A R K I N G   Z O N E  █▓▒░█▓▒░█▓▒░█▓▒░█▓▒░' -ForegroundColor DarkGray"
for /L %%i in (1,1,3) do echo.

powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host ' MEGAsync v5.16 Turnkey Installer (Classic Red Tray Icon + Update Lock) [v001]' -ForegroundColor Yellow"
powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Yellow"
echo.

set "APP_VER=v001"
set "TARGET_FILE=MEGAsync_5.16.exe"
set "EXPECTED_SHA256=995E2FA47947C7101428A83506C01884AEBA314BB0B31874A66F17630177C0D7"
set "DOWNLOAD_URL=https://github.com/GinCz/Windows_Public/releases/download/megasync-v5.16/MEGAsync_5.16.exe"
set "LOCAL_EXE=%~dp0%TARGET_FILE%"
set "INSTALLER_PATH="
set "TEMP_DIR="

echo ==========================================================================================
echo   INSTALLER OVERVIEW:
echo   --------------------------------------------------------------------------------------
echo   * Target Version   : MEGAsync 5.16 (Classic Red Tray Icon)
echo   * Source Strategy  : Local folder first -^> Fast GitHub Releases CDN fallback
echo   * Integrity Check  : SHA-256 verification before execution
echo   * Post-Install     : Blocks MEGAupdater.exe so the red icon never resets
echo ==========================================================================================
echo.

:: Step 1: Check if MEGAsync_5.16.exe exists locally next to this script
if exist "%LOCAL_EXE%" (
    echo [+] Found local %TARGET_FILE%. Verifying SHA-256 integrity...
    powershell -NoProfile -Command "if ((Get-FileHash -Path '%LOCAL_EXE%' -Algorithm SHA256).Hash -eq '%EXPECTED_SHA256%') { exit 0 } else { exit 1 }"
    if not errorlevel 1 (
        powershell -NoProfile -Command "Write-Host '[OK] Local installer verified. Skipping download.' -ForegroundColor Green"
        set "INSTALLER_PATH=%LOCAL_EXE%"
        goto :run_install
    ) else (
        powershell -NoProfile -Command "Write-Host '[!] Local file hash mismatch. Falling back to CDN download...' -ForegroundColor DarkYellow"
    )
)

:: Step 2: Download from GitHub Releases CDN
set "TEMP_DIR=%TEMP%\megasync_516_%RANDOM%_%RANDOM%"
mkdir "%TEMP_DIR%" 2>nul
set "INSTALLER_PATH=%TEMP_DIR%\%TARGET_FILE%"

echo [+] Downloading %TARGET_FILE% (78.7 MB) from GitHub Releases CDN...
echo     URL: %DOWNLOAD_URL%
echo.

set "ps_tls=[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12"
set "ps_cmd=%ps_tls%; $ProgressPreference='SilentlyContinue'; $w = New-Object System.Net.WebClient; $w.DownloadFileAsync((New-Object System.Uri('%DOWNLOAD_URL%')), '%INSTALLER_PATH%'); while (-not $w.ResponseHeaders) { Start-Sleep -Milliseconds 50 }; $t = $w.ResponseHeaders['Content-Length']; $last = -1; while ($w.IsBusy) { Start-Sleep -Milliseconds 50; if ($t) { $c = (Get-Item '%INSTALLER_PATH%').Length; $p = [math]::Floor(($c / $t) * 100); $s = [math]::Floor(($p / 100) * 70); if ($s -gt $last) { if ($s -le 70) { $last = $s; $bar = '*' * $s + ' ' * (70 - $s); Write-Host ([char]13 + 'Progress: [' + $bar + '] ' + $p.ToString().PadLeft(3) + '%%') -NoNewline } } } else { Write-Host ([char]13 + 'Progress: [ Streaming Direct Download Data Flow... ]') -NoNewline } } Write-Host ([char]13 + 'Progress: [' + ('*' * 70) + '] 100%%')"

powershell -NoProfile -Command "%ps_cmd%"
if errorlevel 1 (
    echo.
    powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Red"
    powershell -NoProfile -Command "Write-Host ' ERROR: Download failed. Check internet connection or TLS 1.2 settings.' -ForegroundColor Red"
    powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Red"
    if defined TEMP_DIR rmdir /s /q "%TEMP_DIR%" 2>nul
    pause
    exit /b 1
)

echo.
echo [+] Verifying downloaded SHA-256 checksum...
powershell -NoProfile -Command "if ((Get-FileHash -Path '%INSTALLER_PATH%' -Algorithm SHA256).Hash -eq '%EXPECTED_SHA256%') { exit 0 } else { exit 1 }"
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host ' ERROR: SHA-256 verification failed! File may be corrupted.' -ForegroundColor Red"
    if defined TEMP_DIR rmdir /s /q "%TEMP_DIR%" 2>nul
    pause
    exit /b 1
)
powershell -NoProfile -Command "Write-Host '[OK] SHA-256 verified.' -ForegroundColor Green"

:run_install
echo.
echo [+] Stopping any running MEGAsync / MEGAupdater processes...
taskkill /f /im MEGAsync.exe >nul 2>&1
taskkill /f /im MEGAupdater.exe >nul 2>&1
timeout /t 1 /nobreak >nul

echo [+] Installing MEGAsync v5.16 silently (/S)...
start "" /wait "%INSTALLER_PATH%" /S
if errorlevel 1 (
    powershell -NoProfile -Command "Write-Host ' ERROR: Installer exited with an error.' -ForegroundColor Red"
    if defined TEMP_DIR rmdir /s /q "%TEMP_DIR%" 2>nul
    pause
    exit /b 1
)

echo [+] Locking auto-updates (disabling MEGAupdater.exe to preserve red icon)...
taskkill /f /im MEGAupdater.exe >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\MEGAupdater.exe" /v Debugger /t REG_SZ /d "rundll32.exe" /f >nul 2>&1

for %%D in ("%LOCALAPPDATA%\MEGAsync" "%ProgramFiles(x86)%\MEGAsync" "%ProgramFiles%\MEGAsync") do (
    if exist "%%~D\MEGAupdater.exe" (
        if exist "%%~D\MEGAupdater.exe.bak" del /f /q "%%~D\MEGAupdater.exe.bak" >nul 2>&1
        ren "%%~D\MEGAupdater.exe" "MEGAupdater.exe.bak" >nul 2>&1
    )
)

:: Ensure MEGAsync is running
tasklist /fi "imagename eq MEGAsync.exe" 2>nul | find /i "MEGAsync.exe" >nul
if errorlevel 1 (
    if exist "%LOCALAPPDATA%\MEGAsync\MEGAsync.exe" start "" "%LOCALAPPDATA%\MEGAsync\MEGAsync.exe"
)

:: Cleanup temp folder if used
if defined TEMP_DIR (
    if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" 2>nul
)

echo.
powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Green"
powershell -NoProfile -Command "Write-Host ' SUCCESS: MEGAsync v5.16 installed and auto-update locked! (Classic Red Icon)' -ForegroundColor Green"
powershell -NoProfile -Command "Write-Host '==========================================================================================' -ForegroundColor Green"
timeout /t 5 /nobreak >nul
exit /b 0

:: = Rooted by VladiMIR + AI | v001 | github.com/GinCz =
