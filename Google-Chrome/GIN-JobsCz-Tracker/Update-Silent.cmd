@echo off
chcp 65001 >nul
setlocal EnableExtensions EnableDelayedExpansion

:: Re-launch from %TEMP% so %INSTALL_DIR%\Update-Silent.cmd is never locked during extraction
if /I not "%~dp0"=="%TEMP%\" (
    copy /Y "%~f0" "%TEMP%\gin_jt_update_runner.cmd" >nul
    start "" /B cmd.exe /c ""%TEMP%\gin_jt_update_runner.cmd""
    exit /b 0
)

set "INSTALL_DIR=%LOCALAPPDATA%\GIN-JobsCz-Tracker"
set "RAW_ROOT=https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker"
set "LOG_FILE=%TEMP%\gin_jt_update.log"
echo [%DATE% %TIME%] Starting update > "%LOG_FILE%"

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
  "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13; " ^
  "$InstallDir = Join-Path $env:LOCALAPPDATA 'GIN-JobsCz-Tracker'; " ^
  "$RawRoot = 'https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker'; " ^
  "$TmpMan = Join-Path $env:TEMP 'gin_jt_manifest_upd.json'; " ^
  "& curl.exe -fsSL --retry 3 \"$RawRoot/manifest.json?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())\" -o $TmpMan; " ^
  "if ($LASTEXITCODE -ne 0) { throw 'Failed to download manifest.json' }; " ^
  "$Ver = (Get-Content $TmpMan -Raw -Encoding UTF8 | ConvertFrom-Json).version_name; " ^
  "Remove-Item $TmpMan -Force -ErrorAction SilentlyContinue; " ^
  "Write-Host \"[GIN Job Tracker] Updating to $Ver...\" -ForegroundColor Yellow; " ^
  "$TmpZip = Join-Path $env:TEMP \"GIN-JobsCz-Tracker_$Ver.zip\"; " ^
  "& curl.exe -fsSL --retry 3 \"$RawRoot/GIN-JobsCz-Tracker_$Ver.zip?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())\" -o $TmpZip; " ^
  "if ($LASTEXITCODE -ne 0) { throw \"Failed to download ZIP for $Ver\" }; " ^
  "Write-Host '[GIN Job Tracker] Closing Cent Browser...' -ForegroundColor Yellow; " ^
  "Get-Process chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; " ^
  "Start-Sleep -Seconds 2; " ^
  "Expand-Archive -Path $TmpZip -DestinationPath $InstallDir -Force; " ^
  "Remove-Item $TmpZip -Force -ErrorAction SilentlyContinue; " ^
  "$CentExe = @((Join-Path $env:LOCALAPPDATA 'CentBrowser\Application\chrome.exe'),(Join-Path $env:ProgramFiles 'CentBrowser\Application\chrome.exe'),(Join-Path ${env:ProgramFiles(x86)} 'CentBrowser\Application\chrome.exe')) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1; " ^
  "$Ud = Join-Path $env:LOCALAPPDATA 'CentBrowser\User Data'; $Prof = 'Default'; " ^
  "if (Test-Path $Ud) { $p = Get-ChildItem -Path $Ud -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'Default' -or $_.Name -like 'Profile *' } | ForEach-Object { Get-Item (Join-Path $_.FullName 'Preferences') -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1; if ($p) { $Prof = $p.Directory.Name } }; " ^
  "if ($CentExe) { Start-Process -FilePath $CentExe -ArgumentList \"--profile-directory=`\"$Prof`\"\",'--restore-last-session' }" >> "%LOG_FILE%" 2>&1

exit /b 0
