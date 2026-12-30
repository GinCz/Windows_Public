<# :
@echo off
chcp 65001 >nul 2>&1
setlocal DisableDelayedExpansion
title GIN-Win-Optimizer v079 - Windows 7/8/10/11 Ultimate Optimizer [ VladiMIR ^& Antigravity ]

:: Detect PowerShell location (supports x86, x64, Sysnative on 32-bit processes in 64-bit OS)
set "PS_EXE=powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"

:: Auto-Elevation: Ensure Full Administrator Privileges on Windows 7 / 8 / 10 / 11 (32-bit and 64-bit)
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [*] Elevating to Administrator privileges for GIN-Win-Optimizer v079...
    copy /y "%~f0" "%TEMP%\GIN-Win-Optimizer_v079.cmd" >nul 2>&1
    if exist "%TEMP%\GIN-Win-Optimizer_v079.cmd" (
        "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd.exe -ArgumentList '/c ""%TEMP%\GIN-Win-Optimizer_v079.cmd""' -Verb RunAs"
    ) else (
        "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "Start-Process cmd.exe -ArgumentList '/c ""%~f0""' -Verb RunAs"
    )
    exit /b
)

:: Immediately kill UAC to absolute zero in registry (EnableLUA=0, slider to bottom, no prompts ever)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLUA /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorAdmin /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ConsentPromptBehaviorUser /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v PromptOnSecureDesktop /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v FilterAdministratorToken /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableInstallerDetection /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v ValidateAdminCodeSignatures /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" /v EnableLinkedConnections /t REG_DWORD /d 1 /f >nul 2>&1

:: Immediately suppress Windows 10/11 Taskbar Search Box/Pill at launch
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v SearchOnTaskbarMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v SearchOnTaskbarMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v SearchboxTaskbarMode /t REG_DWORD /d 0 /f >nul 2>&1

:: Immediately hide Task View button from Windows 10/11 Taskbar
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v ShowTaskViewButton /t REG_DWORD /d 0 /f >nul 2>&1

:: Immediately force Never Combine Taskbar Buttons & Disable Grouping (Windows 10 32-bit, 64-bit & Windows 11)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f >nul 2>&1

reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f >nul 2>&1

if defined PROCESSOR_ARCHITEW6432 (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:32 >nul 2>&1
)
if "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:64 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v TaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v MMTaskbarGlomLevel /t REG_DWORD /d 2 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:32 >nul 2>&1
    reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v NoTaskGrouping /t REG_DWORD /d 1 /f /reg:32 >nul 2>&1
)

:: Immediately force System Tray to Always Show All Icons (disable auto-tray hiding chevron)
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoAutoTray /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer" /v EnableAutoTray /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoAutoTray /t REG_DWORD /d 1 /f >nul 2>&1

:: Immediately configure Windows 7 Blue Theme (Aero Blue Accent, Light Apps, Dark System surfaces)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v SystemUsesLightTheme /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v AppsUseLightTheme /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v ColorPrevalence /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v EnableTransparency /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorPrevalence /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v EnableWindowColorization /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v AccentColor /t REG_DWORD /d 4290405401 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorizationColor /t REG_DWORD /d 3289998522 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorizationAfterglow /t REG_DWORD /d 3289998522 /f >nul 2>&1

:: Immediately set default folder view to List and sort by Type across all folders
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v FolderType /t REG_SZ /d Generic /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v LogicalViewMode /t REG_DWORD /d 4 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v Mode /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v IconSize /t REG_DWORD /d 16 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v GroupView /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell" /v SortByList /t REG_SZ /d "prop:System.ItemTypeText;System.ItemNameDisplay;" /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v FFlags /t REG_DWORD /d 1092616193 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v Mode /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v LogicalViewMode /t REG_DWORD /d 4 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v IconSize /t REG_DWORD /d 16 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v GroupView /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}" /v SortByList /t REG_SZ /d "prop:System.ItemTypeText;System.ItemNameDisplay;" /f >nul 2>&1

:: Pass script path safely through environment variable to avoid quote escaping issues
set "GIN_OPT_SCRIPT=%~f0"

:: Launch GUI cleanly in background (hidden console) for single-window experience across Win 7 / 8 / 10 / 11
start "" "%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -Command "try { $p = $env:GIN_OPT_SCRIPT; if (-not $p -or -not (Test-Path $p)) { $p = '%~f0' }; $raw = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8); Invoke-Expression $raw } catch { Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.MessageBox]::Show($_.Exception.ToString(), 'Optimizer Error') }"
exit /b
#>
# ==============================================================================
#  GIN-WIN-OPTIMIZER PLUS                                          v079
#  Windows 7/8/10/11 Ultimate Optimizer & Deep Cleaner
#  Author: Vladimir Bulantsev (GinCz) & AI [VladiMIR + AI]
#  License: Freeware (Lifetime Free for Personal & Business Use)
#  Telegram Support: https://t.me/GinCz
# ==============================================================================
# ==============================================================================
#  SELF-HEALING & ENVIRONMENT CLEANUP (Removes past artifacts & phantom icons)
# ==============================================================================
try {
    # 1. Purge rogue phantom Desktop\NameSpace key (removes blank white ghost icon from Desktop)
    Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "HKCU:\Software\Classes\CLSID\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "HKLM:\SOFTWARE\Classes\CLSID\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue

    # 2. Clean stray redirection artifacts (e.g. 'v027)', temporary fix scripts, rogue v072 HKCU folder)
    $cleanPaths = @(
        (Get-Location).Path,
        [Environment]::GetFolderPath('Desktop'),
        'D:\MEGA\DOCS\desktop',
        'D:\MEGA\WIN-FLASH\Util-WINDOWS',
        'V:\WIN-FLASH\Util-WINDOWS'
    ) | Select-Object -Unique
    foreach ($cp in $cleanPaths) {
        if ($cp -and (Test-Path $cp)) {
            Get-ChildItem -Path $cp -Filter "*v029)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Get-ChildItem -Path $cp -Filter "*v030)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Get-ChildItem -Path $cp -Filter "*v031)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Get-ChildItem -Path $cp -Filter "*v032)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Get-ChildItem -Path $cp -Filter "*v033)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Get-ChildItem -Path $cp -Filter "*v034)*" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
            Remove-Item -Path (Join-Path $cp "Fix-Phantom-Desktop-Icon.cmd") -Force -ErrorAction SilentlyContinue
            $strayHkcu = Join-Path $cp "HKCU"
            if (Test-Path (Join-Path $strayHkcu "Software\Microsoft")) {
                Remove-Item -Path $strayHkcu -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }

    # 2.0 Autonomous Immediate Task Scheduler & Autostart Purge (Lenovo Vantage, Office, Driver Booster, Updaters, License checks)
    try {
        $startupPatt = @(
            "Driver Booster*", "*DriverBooster*", "*IObit*",
            "*Intel PTT EK*", "*Intel PTT*",
            "*MicrosoftEdgeUpdate*", "*GoogleUpdate*", "*BraveUpdate*", "*CentBrowserUpdate*"
        )
        foreach ($sp in $startupPatt) {
            Get-ScheduledTask -TaskName $sp -ErrorAction SilentlyContinue | ForEach-Object {
                if ($_.TaskName -notmatch '^(GIN|RustDesk)') {
                    Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue | Out-Null
                    Unregister-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
                }
            }
        }
        # Explicit purge of AMD, Office Click-to-Run & WindowsUpdate Scheduled Start tasks (v077)
        $exactPurgeTasks = @(
            "\AMDInstallLauncher",
            "\AMDLinkUpdate",
            "\AMDScoSupportTypeUpdate",
            "\ModifyLinkUpdate",
            "\StartCN",
            "\Microsoft\Office\Office Automatic Updates 2.0",
            "\Microsoft\Office\Office ClickToRun Service Monitor",
            "\Microsoft\Office\Office Feature Updates",
            "\Microsoft\Office\Office Feature Updates Logon",
            "\Microsoft\Windows\WindowsUpdate\Scheduled Start"
        )
        foreach ($et in $exactPurgeTasks) {
            schtasks.exe /change /tn "$et" /disable 2>$null | Out-Null
            schtasks.exe /delete /tn "$et" /f 2>$null | Out-Null
        }
        # Strip redundant AMD/Realtek autostart entries and background universal audio daemon (keep Audiosrv, FMAPOService, AMD Crash Defender, AMD External Events, bowser)
        foreach ($rk in @("HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run")) {
            Remove-ItemProperty -Path $rk -Name "AMDNoiseSuppression" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path $rk -Name "RtkAudUService" -Force -ErrorAction SilentlyContinue
        }
        if (Get-Service -Name "RtkAudioUniversalService" -ErrorAction SilentlyContinue) {
            sc.exe config RtkAudioUniversalService start= disabled 2>$null | Out-Null
        }

        # [v077 #3] Purge duplicate PowerShell Run entries + OneDriveSetup from HKCU/HKLM/HKU
        foreach ($rk in @("HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run")) {
            foreach ($rv in @("GIN-NeverCombineTaskbar", "GIN-FolderViewListSortType", "OneDriveSetup")) {
                Remove-ItemProperty -Path $rk -Name $rv -Force -ErrorAction SilentlyContinue
            }
        }
        Get-ChildItem "Registry::HKEY_USERS" -ErrorAction SilentlyContinue | ForEach-Object {
            $hp = "Registry::$($_.Name)\SOFTWARE\Microsoft\Windows\CurrentVersion\Run"
            if (Test-Path $hp) {
                Remove-ItemProperty -Path $hp -Name "OneDriveSetup" -Force -ErrorAction SilentlyContinue
            }
        }

        # [v077 #4] Disable browser background tasks & auto-updates (Cent, Brave, Firefox, Comet)
        foreach ($bsvc in @("brave", "BraveElevationService", "bravem", "edgeupdate", "edgeupdatem")) {
            if (Get-Service -Name $bsvc -ErrorAction SilentlyContinue) {
                sc.exe config "$bsvc" start= disabled 2>$null | Out-Null
                Stop-Service -Name $bsvc -Force -ErrorAction SilentlyContinue
            }
        }
        New-Item -Path "HKLM:\SOFTWARE\Policies\BraveSoftware\Brave" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\BraveSoftware\Brave" -Name "BackgroundModeEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\BraveSoftware\Update" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\BraveSoftware\Update" -Name "AutoUpdateCheckPeriodMinutes" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\BraveSoftware\Update" -Name "UpdateDefault" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\Mozilla\Firefox" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Mozilla\Firefox" -Name "DisableAppUpdate" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\Google\Chrome" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Chrome" -Name "BackgroundModeEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\Google\Update" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Update" -Name "AutoUpdateCheckPeriodMinutes" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Google\Update" -Name "UpdateDefault" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\Perplexity\Comet" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Perplexity\Comet" -Name "BackgroundModeEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        foreach ($rk in @("HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")) {
            (Get-ItemProperty -Path $rk -ErrorAction SilentlyContinue).PSObject.Properties | Where-Object {
                $_.Name -match "BraveUpdate|CentBrowser|Firefox|Mozilla|Comet|Perplexity|MicrosoftEdgeAutoLaunch|GoogleChromeAutoLaunch"
            } | ForEach-Object { Remove-ItemProperty -Path $rk -Name $_.Name -Force -ErrorAction SilentlyContinue }
        }

        # [v077 #6] Enforce Office Click-to-Run auto-update disable + Manual service
        New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate" -Force | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate" -Name "enableautomaticupdates" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        if (Test-Path "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration") {
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration" -Name "UpdatesEnabled" -Value "False" -Type String -Force -ErrorAction SilentlyContinue
        }
        if (Get-Service -Name "ClickToRunSvc" -ErrorAction SilentlyContinue) {
            sc.exe config ClickToRunSvc start= demand 2>$null | Out-Null
        }

        # [v077 #7] On AMD CPUs: disable Intel ghost services + phantom SessionSvc + broken AmneziaVPNSplitTunnel
        $cpuName = (Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty Name)
        if ($cpuName -match "AMD") {
            foreach ($isvc in @("AESMService", "LMS", "WMIRegistrationService", "esifsvc", "igccservice", "RstMwService", "SessionSvc")) {
                if (Get-Service -Name $isvc -ErrorAction SilentlyContinue) {
                    sc.exe config "$isvc" start= disabled 2>$null | Out-Null
                    Stop-Service -Name $isvc -Force -ErrorAction SilentlyContinue
                }
            }
        }
        $amzSvc = Get-CimInstance Win32_Service -Filter "Name='AmneziaVPNSplitTunnel'" -ErrorAction SilentlyContinue
        if ($amzSvc) {
            $amzBin = ($amzSvc.PathName -replace '"','').Trim()
            if (-not $amzBin -or -not (Test-Path ($amzBin -split '\s+')[0])) {
                sc.exe config AmneziaVPNSplitTunnel start= disabled 2>$null | Out-Null
            }
        }

        # [v077 #8] Disable USB Selective Suspend (AC + DC) for USB-C hub stability
        powercfg.exe /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null | Out-Null
        powercfg.exe /setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null | Out-Null
        powercfg.exe /setactive SCHEME_CURRENT 2>$null | Out-Null
    } catch {}

    # 2.1 Autonomous Purge of Legacy Start Menu Applets (Accessibility, Accessories, Speech, Math, Steps, Fax, Character Map)
    try {
        $startRoots = @(
            "C:\ProgramData\Microsoft\Windows\Start Menu\Programs",
            "$env:APPDATA\Microsoft\Windows\Start Menu\Programs",
            "C:\Users\Default\AppData\Roaming\Microsoft\Windows\Start Menu\Programs"
        )
        $junkShortcuts = @("Speech Recognition.lnk", "Math Input Panel.lnk", "Steps Recorder.lnk", "Windows Fax and Scan.lnk", "Character Map.lnk")
        foreach ($root in $startRoots) {
            if (-not (Test-Path $root)) { continue }
            foreach ($fn in @("Accessibility", "Accessories")) {
                $dirPath = Join-Path $root $fn
                if (Test-Path $dirPath) {
                    foreach ($junk in $junkShortcuts) {
                        Get-ChildItem -Path $dirPath -Filter $junk -Recurse -Force -ErrorAction SilentlyContinue | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                    }
                    $sysTools = Join-Path $dirPath "System Tools"
                    if ((Test-Path $sysTools) -and (Get-ChildItem $sysTools -Force -ErrorAction SilentlyContinue).Count -eq 0) {
                        Remove-Item -Path $sysTools -Force -Recurse -ErrorAction SilentlyContinue
                    }
                    if ($fn -eq "Accessibility") {
                        Remove-Item -Path $dirPath -Force -Recurse -ErrorAction SilentlyContinue
                    }
                    if ($fn -eq "Accessories") {
                        $rem = Get-ChildItem -Path $dirPath -Recurse -File -Force -ErrorAction SilentlyContinue
                        if ($rem.Count -eq 0 -or ($rem | Where-Object { $_.Name -notmatch "(?i)Notepad|Paint|Wordpad|Remote Desktop|Snipping" }).Count -eq 0) {
                            Remove-Item -Path $dirPath -Force -Recurse -ErrorAction SilentlyContinue
                        }
                    }
                }
            }
        }
    } catch {}

    # 3. Autonomous Taskbar Unpin: Purge Microsoft Edge and Internet Explorer from Taskbar (AppsFolder COM + shortcuts)
    try {
        $ruUnpin = [char]0x043E + [char]0x0442 + [char]0x043A + [char]0x0440 + [char]0x0435 + [char]0x043F + [char]0x0438 + [char]0x0442 + [char]0x044C
        $ruPanel = [char]0x043F + [char]0x0430 + [char]0x043D + [char]0x0435 + [char]0x043B
        $appsFolder = (New-Object -ComObject Shell.Application).NameSpace("shell:::{4234d49b-0245-4df3-b780-3893943456e1}")
        if ($appsFolder) {
            foreach ($item in $appsFolder.Items()) {
                if ($item.Name -like "*Edge*" -or $item.Path -like "*Edge*" -or $item.Path -like "*iexplore*" -or $item.Name -like "*Internet Explorer*") {
                    foreach ($verb in $item.Verbs()) {
                        $cleanVerb = ($verb.Name -replace "&", "").Trim()
                        if (($cleanVerb -match "(?i)unpin.*taskbar") -or ($cleanVerb -match "(?i)odepnout.*panel") -or ($cleanVerb -match "$ruUnpin.*$ruPanel")) {
                            $verb.DoIt()
                        }
                    }
                }
            }
        }
    } catch {}

    # 4. Autonomous Taskbar Default Layout Lock: Deploy empty PinList to permanently prevent Windows from ever auto-pinning Edge
    try {
        $layoutXml = "<?xml version=`"1.0`" encoding=`"utf-8`"?>`r`n<LayoutModificationTemplate xmlns=`"http://schemas.microsoft.com/Start/2014/LayoutModification`" xmlns:defaultlayout=`"http://schemas.microsoft.com/Start/2014/FullDefaultLayout`" xmlns:start=`"http://schemas.microsoft.com/Start/2014/StartLayout`" xmlns:taskbar=`"http://schemas.microsoft.com/Start/2014/TaskbarLayout`" Version=`"1`">`r`n  <CustomTaskbarLayoutCollection PinListPlacement=`"Replace`">`r`n    <defaultlayout:TaskbarLayout>`r`n      <taskbar:TaskbarPinList />`r`n    </defaultlayout:TaskbarLayout>`r`n  </CustomTaskbarLayoutCollection>`r`n</LayoutModificationTemplate>"
        $layoutPaths = @(
            "$env:LOCALAPPDATA\Microsoft\Windows\Shell\LayoutModification.xml",
            "C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml"
        )
        foreach ($lp in $layoutPaths) {
            $ldir = [System.IO.Path]::GetDirectoryName($lp)
            if (-not (Test-Path $ldir)) { New-Item -Path $ldir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
            [System.IO.File]::WriteAllText($lp, $layoutXml, [System.Text.Encoding]::UTF8)
        }
    } catch {}

    # 5. Autonomous Windows Update Policy: Disable auto-updates & notifications (Level 2), preserve manual Check for updates
    $wuCommands = @(
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AutoInstallMinorUpdates" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "DetectionFrequencyEnabled" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoRebootWithLoggedOnUsers" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:32',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DoNotConnectToWindowsUpdateInternetLocations" /f /reg:64',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /f /reg:64',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetDisableUXWUAccess" /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "ExcludeWUDriversInQualityUpdate" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "ExcludeWUDriversInQualityUpdate" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "CachedAUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "EnableFeaturedSoftware" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\MRT" /v "DontOfferThroughWUAU" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "DoNotCreateTaskbarShortcut" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "DoNotCreateDesktopShortcut" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "CreateDesktopShortcutDefault" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "DoNotCreateTaskbarShortcut" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "DoNotCreateDesktopShortcut" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "DisableEdgeDesktopShortcutCreation" /t REG_DWORD /d 1 /f /reg:64'
    )
    # [v078] Remove KB5001716 / Update Health Tools and hard-block Windows 10 -> Windows 11 upgrade
    function Invoke-BlockWin11AndPurgeKB5001716 {
        try {
            $osBuild = [int][System.Environment]::OSVersion.Version.Build
            if ($osBuild -lt 10240 -or $osBuild -ge 22000) {
                return
            }
            $uninstallRoots = @(
                'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
                'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
            )
            Get-ItemProperty $uninstallRoots -ErrorAction SilentlyContinue | Where-Object {
                $_.DisplayName -match 'KB5001716|Update Health Tools|Windows 10 Update Assistant|Windows 11 Installation Assistant'
            } | ForEach-Object {
                if ($_.PSChildName -match '^\{[0-9A-Fa-f\-]+\}$') {
                    Start-Process "msiexec.exe" -ArgumentList "/x `"$($_.PSChildName)`" /qn /norestart" -Wait -WindowStyle Hidden -ErrorAction SilentlyContinue | Out-Null
                }
            }
            $hf = Get-HotFix -Id KB5001716 -ErrorAction SilentlyContinue
            if ($hf) {
                Start-Process "wusa.exe" -ArgumentList "/uninstall /kb:5001716 /quiet /norestart" -Wait -WindowStyle Hidden -ErrorAction SilentlyContinue | Out-Null
            }
            $uhs = Get-Service -Name "uhssvc" -ErrorAction SilentlyContinue
            if ($uhs) {
                Stop-Service -Name "uhssvc" -Force -ErrorAction SilentlyContinue
                Set-Service -Name "uhssvc" -StartupType Disabled -ErrorAction SilentlyContinue
            }
            foreach ($dir in @("C:\Windows10Upgrade", "C:\Program Files\Microsoft Update Health Tools", "C:\Program Files (x86)\Microsoft\Update Assistant")) {
                if (Test-Path $dir) {
                    Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
            $wuPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"
            $osUpgPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\OSUpgrade"
            New-Item -Path $wuPath -Force -ErrorAction SilentlyContinue | Out-Null
            New-Item -Path $osUpgPath -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $wuPath -Name "ProductVersion" -Value "Windows 10" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wuPath -Name "TargetReleaseVersion" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wuPath -Name "TargetReleaseVersionInfo" -Value "22H2" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wuPath -Name "DisableOSUpgrade" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $osUpgPath -Name "AllowOSUpgrade" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $osUpgPath -Name "ReservationsAllowed" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            foreach ($t in @(
                @{ Path = "\Microsoft\Windows\Application Experience\"; Name = "Microsoft Compatibility Appraiser" },
                @{ Path = "\Microsoft\Windows\Setup\"; Name = "EOSNotify" },
                @{ Path = "\Microsoft\Windows\Setup\"; Name = "EOSNotify2" }
            )) {
                if (Get-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue) {
                    Disable-ScheduledTask -TaskPath $t.Path -TaskName $t.Name -ErrorAction SilentlyContinue | Out-Null
                }
            }
        } catch {}
    }

    # Pre-enable UNC and LinkedConnections so launching from network shares never drops
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Force -ErrorAction SilentlyContinue | Out-Null
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLinkedConnections" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    # Enforce TOTAL Zero-UAC (EnableLUA=0, Slider to absolute minimum "Never Notify", zero prompts)
    $sysPol = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
    if (-not (Test-Path $sysPol)) { New-Item -Path $sysPol -Force -ErrorAction SilentlyContinue | Out-Null }
    Set-ItemProperty -Path $sysPol -Name "EnableLUA" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorAdmin" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorUser" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "PromptOnSecureDesktop" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "FilterAdministratorToken" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "EnableInstallerDetection" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "ValidateAdminCodeSignatures" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "EnableLinkedConnections" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path $sysPol -Name "EnableVirtualization" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    # Ensure LanmanWorkstation Parameters and ServiceDll are 100% intact (prevent Error 2 / dropping network drives)
    New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -ErrorAction SilentlyContinue | Out-Null
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "ServiceDll" -Value "%SystemRoot%\System32\wkssvc.dll" -Type ExpandString -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "AllowInsecureGuestAuth" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "RequireSecuritySignature" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
    New-Item -Path "HKLM:\SOFTWARE\Microsoft\Command Processor" -Force -ErrorAction SilentlyContinue | Out-Null
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Command Processor" -Name "DisableUNCCheck" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
    New-Item -Path "HKCU:\Software\Microsoft\Command Processor" -Force -ErrorAction SilentlyContinue | Out-Null
    Set-ItemProperty -Path "HKCU:\Software\Microsoft\Command Processor" -Name "DisableUNCCheck" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

    # Autonomous Taskbar Search Box Suppression (completely hide Search box/pill from Windows 10/11 Taskbar)
    $global:tbSearchCmds = @(
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarModePolicy" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64'
    )
    foreach ($cmd in $global:tbSearchCmds) {
        $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
        cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
        if ([Environment]::Is64BitOperatingSystem) {
            cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
        }
    }

    # Universal Helper: Promote all System Tray Icons to Taskbar (Windows 10 & 11)
    function global:Promote-AllTrayIcons {
        try {
            # 1. Machine-wide Policy: Disable auto-hiding tray icons (Windows 10/11)
            cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoAutoTray" /t REG_DWORD /d 1 /f /reg:64' 2>$null | Out-Null
            cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoAutoTray" /t REG_DWORD /d 1 /f /reg:32' 2>$null | Out-Null

            # 2. HKCU Settings
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "EnableAutoTray" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -Name "NoAutoTray" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            $hkcuNotify = "HKCU:\Control Panel\NotifyIconSettings"
            if (Test-Path $hkcuNotify) {
                Get-ChildItem -Path $hkcuNotify -ErrorAction SilentlyContinue | ForEach-Object {
                    Set-ItemProperty -Path $_.PSPath -Name "IsPromoted" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                }
            }

            # 3. All loaded user profiles in HKEY_USERS (S-1-5-21-*)
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uSid = $_.PSChildName
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\" /v \"EnableAutoTray\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\" /v \"NoAutoTray\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null

                $uNotify = "Registry::HKEY_USERS\$uSid\Control Panel\NotifyIconSettings"
                if (Test-Path $uNotify) {
                    Get-ChildItem -Path $uNotify -ErrorAction SilentlyContinue | ForEach-Object {
                        Set-ItemProperty -Path $_.PSPath -Name "IsPromoted" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                    }
                }
            }

            # 4. Default User Profile Hive
            try {
                $defHive = "C:\Users\Default\NTUSER.DAT"
                if (Test-Path $defHive) {
                    cmd.exe /c "reg.exe load HKLM\DefUserHive \"$defHive\"" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Explorer\" /v \"EnableAutoTray\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\" /v \"NoAutoTray\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                    $defNotify = "HKLM:\DefUserHive\Control Panel\NotifyIconSettings"
                    if (Test-Path $defNotify) {
                        Get-ChildItem -Path $defNotify -ErrorAction SilentlyContinue | ForEach-Object {
                            Set-ItemProperty -Path $_.PSPath -Name "IsPromoted" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                        }
                    }
                    [GC]::Collect()
                    Start-Sleep -Milliseconds 200
                    cmd.exe /c "reg.exe unload HKLM\DefUserHive" 2>$null | Out-Null
                }
            } catch {}

            # 5. Persistent Startup Hook: Keep newly spawned icons promoted at every user logon
            $runCmd = 'powershell.exe -WindowStyle Hidden -NoProfile -Command "Get-ChildItem ''HKCU:\Control Panel\NotifyIconSettings'' -ErrorAction SilentlyContinue | Set-ItemProperty -Name ''IsPromoted'' -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue"'
            cmd.exe /c "reg.exe add \"HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run\" /v \"GIN-PromoteTrayIcons\" /t REG_SZ /d \"$runCmd\" /f" 2>$null | Out-Null
        } catch {}
    }

    # Universal Helper: Suppress Task View Button & Enforce Never Combine Taskbar Buttons (Windows 10 32/64-bit & Windows 11)
    function global:Apply-TaskbarPreferences {
        try {
            $regSet = {
                param($regPath, $valName, $valData, $valType = "DWord")
                try {
                    if (-not (Test-Path $regPath)) {
                        New-Item -Path $regPath -Force -ErrorAction SilentlyContinue | Out-Null
                    }
                    Set-ItemProperty -Path $regPath -Name $valName -Value $valData -Type $valType -Force -ErrorAction SilentlyContinue | Out-Null
                } catch {}
            }

            # Helper to enforce all taskbar grouping prevention keys in a specific Explorer subkey
            $enforceKeys = {
                param($advPath, $polPath, $curPolPath)
                if ($advPath) {
                    & $regSet $advPath "ShowTaskViewButton" 0
                    & $regSet $advPath "TaskbarGlomLevel" 2
                    & $regSet $advPath "MMTaskbarGlomLevel" 2
                }
                if ($polPath) {
                    & $regSet $polPath "NoTaskGrouping" 1
                    & $regSet $polPath "TaskbarGlomLevel" 2
                    & $regSet $polPath "MMTaskbarGlomLevel" 2
                    & $regSet $polPath "ShowTaskViewButton" 0
                }
                if ($curPolPath) {
                    & $regSet $curPolPath "NoTaskGrouping" 1
                }
            }

            # 1. Current User (HKCU)
            & $enforceKeys "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
                           "HKCU:\Software\Policies\Microsoft\Windows\Explorer" `
                           "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"

            # 2. Machine-wide (HKLM)
            & $enforceKeys "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
                           "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" `
                           "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"

            # 3. Machine-wide Reflection for 64-bit / 32-bit (via reg.exe)
            if ([Environment]::Is64BitOperatingSystem) {
                foreach ($view in @("/reg:64", "/reg:32")) {
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"" /v ""ShowTaskViewButton"" /t REG_DWORD /d 0 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"" /v ""TaskbarGlomLevel"" /t REG_DWORD /d 2 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced"" /v ""MMTaskbarGlomLevel"" /t REG_DWORD /d 2 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer"" /v ""NoTaskGrouping"" /t REG_DWORD /d 1 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer"" /v ""TaskbarGlomLevel"" /t REG_DWORD /d 2 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer"" /v ""MMTaskbarGlomLevel"" /t REG_DWORD /d 2 /f $view" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add ""HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer"" /v ""NoTaskGrouping"" /t REG_DWORD /d 1 /f $view" 2>$null | Out-Null
                }
            } else {
                # Pure 32-bit Windows 10
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "ShowTaskViewButton" /t REG_DWORD /d 0 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "TaskbarGlomLevel" /t REG_DWORD /d 2 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "MMTaskbarGlomLevel" /t REG_DWORD /d 2 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "NoTaskGrouping" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "TaskbarGlomLevel" /t REG_DWORD /d 2 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v "MMTaskbarGlomLevel" /t REG_DWORD /d 2 /f' 2>$null | Out-Null
                cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v "NoTaskGrouping" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
            }

            # 4. All loaded interactive user profiles in HKEY_USERS (S-1-5-21-*)
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uSid = $_.PSChildName
                & $enforceKeys "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
                               "Registry::HKEY_USERS\$uSid\Software\Policies\Microsoft\Windows\Explorer" `
                               "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
            }

            # 5. Default User Profile Hive (C:\Users\Default\NTUSER.DAT)
            try {
                $defHive = "C:\Users\Default\NTUSER.DAT"
                if (Test-Path $defHive) {
                    cmd.exe /c 'reg.exe load HKLM\DefUserHive "C:\Users\Default\NTUSER.DAT"' 2>$null | Out-Null
                    & $enforceKeys "HKLM:\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
                                   "HKLM:\DefUserHive\Software\Policies\Microsoft\Windows\Explorer" `
                                   "HKLM:\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer"
                    [GC]::Collect()
                    Start-Sleep -Milliseconds 150
                    cmd.exe /c "reg.exe unload HKLM\DefUserHive" 2>$null | Out-Null
                }
            } catch {}

            # 6. Persistent Logon Hook in Run: Keeps Never-Combine guaranteed at every user logon
            $runNeverCombine = 'powershell.exe -WindowStyle Hidden -NoProfile -Command "Set-ItemProperty -Path ''HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'' -Name ''TaskbarGlomLevel'' -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'' -Name ''MMTaskbarGlomLevel'' -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Policies\Microsoft\Windows\Explorer'' -Name ''NoTaskGrouping'' -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Policies\Microsoft\Windows\Explorer'' -Name ''TaskbarGlomLevel'' -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Policies\Microsoft\Windows\Explorer'' -Name ''MMTaskbarGlomLevel'' -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue"'
            # [v077] Disabled duplicate PS Run entry: Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "GIN-NeverCombineTaskbar" -Value $runNeverCombine -Force -ErrorAction SilentlyContinue
            # [v077] Disabled duplicate PS Run entry: Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "GIN-NeverCombineTaskbar" -Value $runNeverCombine -Force -ErrorAction SilentlyContinue
        } catch {}
    }
    # Universal Helper: Detect Windows Server (to skip desktop-only personalization on Server without Desktop Experience)
    function global:Test-IsWindowsServer {
        try {
            $os = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
            if ($os -and $os.ProductType -ne 1) { return $true }
        } catch {}
        return $false
    }

    # Universal Helper: Backup original Windows Update, Browser, Terminal & UI settings before applying v077 changes
    function global:Backup-GinOptimizerState {
        try {
            $ts = Get-Date -Format "yyyyMMdd_HHmmss"
            $bDir = "C:\GIN-Win-Optimizer-Backup\v079_$ts"
            if (-not (Test-Path $bDir)) { New-Item -Path $bDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
            cmd.exe /c "reg.exe export ""HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate"" ""$bDir\wu_policies.reg"" /y" 2>$null | Out-Null

            $svcBackup = @{}
            foreach ($s in @("wuauserv", "UsoSvc", "WaaSMedicSvc", "dosvc", "brave", "bravem", "BraveElevationService", "CentBrowserUpdate", "CentBrowserElevationService", "MozillaMaintenance")) {
                $regP = "HKLM:\SYSTEM\CurrentControlSet\Services\$s"
                if (Test-Path $regP) {
                    $svcBackup[$s] = (Get-ItemProperty -Path $regP -Name "Start" -ErrorAction SilentlyContinue).Start
                }
            }

            $taskBackup = @()
            foreach ($pat in @("BraveUpdate*", "CentBrowserUpdate*", "Firefox Default Browser Agent*", "*Mozilla*Maintenance*")) {
                Get-ScheduledTask -TaskName $pat -ErrorAction SilentlyContinue | ForEach-Object {
                    $taskBackup += @{ TaskName = $_.TaskName; TaskPath = $_.TaskPath; State = "$($_.State)" }
                }
            }

            $uiBackup = @{
                TextScaleFactor = (Get-ItemProperty -Path "HKCU:\Software\Microsoft\Accessibility" -Name "TextScaleFactor" -ErrorAction SilentlyContinue).TextScaleFactor
                SystemUsesLightTheme = (Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -ErrorAction SilentlyContinue).SystemUsesLightTheme
                AppsUseLightTheme = (Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -ErrorAction SilentlyContinue).AppsUseLightTheme
                SoundScheme = (Get-ItemProperty -Path "HKCU:\AppEvents\Schemes" -Name "(default)" -ErrorAction SilentlyContinue)."(default)"
            }

            $stateObj = @{ Timestamp = $ts; Version = "v079"; Services = $svcBackup; Tasks = $taskBackup; UI = $uiBackup }
            $stateJson = $stateObj | ConvertTo-Json -Depth 5
            [System.IO.File]::WriteAllText("$bDir\state_backup.json", $stateJson, (New-Object System.Text.UTF8Encoding($false)))

            # Backup Windows Terminal settings.json if present
            Get-ChildItem "C:\Users" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $uName = $_.Name
                $wtFiles = @(
                    "$($_.FullName)\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
                    "$($_.FullName)\AppData\Local\Microsoft\Windows Terminal\settings.json"
                )
                foreach ($wtf in $wtFiles) {
                    if (Test-Path $wtf) {
                        Copy-Item -Path $wtf -Destination "$bDir\wt_${uName}_settings.json" -Force -ErrorAction SilentlyContinue
                    }
                }
            }
            return $bDir
        } catch {
            return $null
        }
    }

    # Universal Helper: XP/Classic Blue Accent Theme (Aero/Luna Blue Accent, Light Apps, Dark System) - Skipped on Windows Server
    function global:Apply-Win7BlueTheme {
        if (Test-IsWindowsServer) { return }
        try {
            $accentBgr = 4290405401    # 0xFFBA6419 in ABGR (RGB #1964BA - Classic Windows 7 Aero Sky Blue)
            $colorArgb = 3289998522    # 0xC41964BA in ARGB (Rich translucent/solid Windows 7 Blue)
            $palette = [byte[]](
                0x69, 0xA9, 0xE8, 0x00,
                0x4A, 0x94, 0xDC, 0x00,
                0x2E, 0x7E, 0xD0, 0x00,
                0x19, 0x64, 0xBA, 0x00,
                0x13, 0x51, 0x98, 0x00,
                0x0E, 0x3F, 0x78, 0x00,
                0x0A, 0x2E, 0x59, 0x00,
                0x06, 0x1D, 0x3A, 0x00
            )

            # 1. Current User (HKCU)
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "ColorPrevalence" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\Windows\DWM" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorPrevalence" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "EnableWindowColorization" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "AccentColor" -Value $accentBgr -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorizationColor" -Value $colorArgb -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorizationAfterglow" -Value $colorArgb -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorizationColorBalance" -Value 89 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorizationAfterglowBalance" -Value 10 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "ColorizationBlurBalance" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" -Name "AccentColorMenu" -Value $accentBgr -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" -Name "StartColorMenu" -Value $accentBgr -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" -Name "AccentPalette" -Value $palette -Type Binary -Force -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "AutoColorization" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            # 2. Machine-wide DWM defaults
            cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\DWM" /v "ColorPrevalence" /t REG_DWORD /d 1 /f /reg:64' 2>$null | Out-Null
            cmd.exe /c 'reg.exe add "HKLM\SOFTWARE\Microsoft\Windows\DWM" /v "EnableWindowColorization" /t REG_DWORD /d 1 /f /reg:64' 2>$null | Out-Null
            cmd.exe /c "reg.exe add \"HKLM\SOFTWARE\Microsoft\Windows\DWM\" /v \"AccentColor\" /t REG_DWORD /d $accentBgr /f /reg:64" 2>$null | Out-Null
            cmd.exe /c "reg.exe add \"HKLM\SOFTWARE\Microsoft\Windows\DWM\" /v \"ColorizationColor\" /t REG_DWORD /d $colorArgb /f /reg:64" 2>$null | Out-Null

            # 3. All loaded interactive user profiles in HKEY_USERS (S-1-5-21-*)
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uSid = $_.PSChildName
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\" /v \"SystemUsesLightTheme\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\" /v \"AppsUseLightTheme\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\" /v \"EnableTransparency\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize\" /v \"ColorPrevalence\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null

                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\DWM\" /v \"ColorPrevalence\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\DWM\" /v \"EnableWindowColorization\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\DWM\" /v \"AccentColor\" /t REG_DWORD /d $accentBgr /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\DWM\" /v \"ColorizationColor\" /t REG_DWORD /d $colorArgb /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\DWM\" /v \"ColorizationAfterglow\" /t REG_DWORD /d $colorArgb /f" 2>$null | Out-Null

                cmd.exe /c "reg.exe add \"HKU\$uSid\Control Panel\Desktop\" /v \"AutoColorization\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                try {
                    $uAccent = "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent"
                    if (-not (Test-Path $uAccent)) { New-Item -Path $uAccent -Force -ErrorAction SilentlyContinue | Out-Null }
                    Set-ItemProperty -Path $uAccent -Name "AccentColorMenu" -Value $accentBgr -Type DWord -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $uAccent -Name "StartColorMenu" -Value $accentBgr -Type DWord -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $uAccent -Name "AccentPalette" -Value $palette -Type Binary -Force -ErrorAction SilentlyContinue
                } catch {}
            }

            # 4. Default User Profile Hive
            try {
                $defHive = "C:\Users\Default\NTUSER.DAT"
                if (Test-Path $defHive) {
                    cmd.exe /c "reg.exe load HKLM\DefUserHive \"$defHive\"" 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "SystemUsesLightTheme" /t REG_DWORD /d 0 /f' 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "AppsUseLightTheme" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "EnableTransparency" /t REG_DWORD /d 0 /f' 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v "ColorPrevalence" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\DWM" /v "ColorPrevalence" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
                    cmd.exe /c 'reg.exe add "HKLM\DefUserHive\Software\Microsoft\Windows\DWM" /v "EnableWindowColorization" /t REG_DWORD /d 1 /f' 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Microsoft\Windows\DWM\" /v \"AccentColor\" /t REG_DWORD /d $accentBgr /f" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Microsoft\Windows\DWM\" /v \"ColorizationColor\" /t REG_DWORD /d $colorArgb /f" 2>$null | Out-Null
                    [GC]::Collect()
                    Start-Sleep -Milliseconds 150
                    cmd.exe /c "reg.exe unload HKLM\DefUserHive" 2>$null | Out-Null
                }
            } catch {}

            # 5. Refresh system theme live
            try {
                cmd.exe /c "rundll32.exe user32.dll,UpdatePerUserSystemParameters 1, True" 2>$null | Out-Null
            } catch {}
        } catch {}
    }

    Promote-AllTrayIcons

    # Native Win32 Helper for TrustedInstaller-Safe HKLM FolderTypes (SeRestorePrivilege), Live DPI System Fonts, and Shell Refresh
    Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;

namespace GinNative {
    public static class Win32Desktop {
        [StructLayout(LayoutKind.Sequential, Pack = 1)]
        private struct LUID { public uint LowPart; public int HighPart; }
        [StructLayout(LayoutKind.Sequential, Pack = 1)]
        private struct TOKEN_PRIVILEGES { public uint PrivilegeCount; public LUID Luid; public uint Attributes; }

        [DllImport("kernel32.dll")] private static extern IntPtr GetCurrentProcess();
        [DllImport("kernel32.dll")] private static extern bool CloseHandle(IntPtr hObj);
        [DllImport("advapi32.dll", SetLastError = true)] private static extern bool OpenProcessToken(IntPtr ProcessHandle, uint DesiredAccess, out IntPtr TokenHandle);
        [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)] private static extern bool LookupPrivilegeValueW(string lpSystemName, string lpName, out LUID lpLuid);
        [DllImport("advapi32.dll", SetLastError = true)] private static extern bool AdjustTokenPrivileges(IntPtr TokenHandle, bool DisableAll, ref TOKEN_PRIVILEGES NewState, uint BufferLength, IntPtr PreviousState, IntPtr ReturnLength);

        [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] private static extern int RegOpenKeyExW(UIntPtr hKey, string lpSubKey, uint ulOptions, uint samDesired, out IntPtr phkResult);
        [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] private static extern int RegSetValueExW(IntPtr hKey, string lpValueName, uint Reserved, uint dwType, byte[] lpData, int cbData);
        [DllImport("advapi32.dll")] private static extern int RegCloseKey(IntPtr hKey);

        [DllImport("user32.dll")] private static extern IntPtr GetDC(IntPtr hWnd);
        [DllImport("user32.dll")] private static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);
        [DllImport("gdi32.dll")] private static extern int GetDeviceCaps(IntPtr hdc, int nIndex);
        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] private static extern bool SystemParametersInfoW(uint uiAction, uint uiParam, byte[] pvParam, uint fWinIni);
        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)] private static extern IntPtr SendMessageTimeoutW(IntPtr hWnd, uint Msg, IntPtr wParam, string lParam, uint fuFlags, uint uTimeout, out IntPtr lpdwResult);
        [DllImport("shell32.dll")] private static extern void SHChangeNotify(int wEventId, uint uFlags, IntPtr dwItem1, IntPtr dwItem2);

        private static bool _privsEnabled = false;
        public static void EnableBackupRestore() {
            if (_privsEnabled) return;
            IntPtr hTok;
            if (OpenProcessToken(GetCurrentProcess(), 0x0028, out hTok)) {
                string[] privs = new string[] { "SeBackupPrivilege", "SeRestorePrivilege", "SeTakeOwnershipPrivilege" };
                foreach (string p in privs) {
                    LUID luid;
                    if (LookupPrivilegeValueW(null, p, out luid)) {
                        TOKEN_PRIVILEGES tp = new TOKEN_PRIVILEGES { PrivilegeCount = 1, Luid = luid, Attributes = 0x00000002 };
                        AdjustTokenPrivileges(hTok, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
                    }
                }
                CloseHandle(hTok);
                _privsEnabled = true;
            }
        }

        private static void SetDword(IntPtr hKey, string name, int val) {
            byte[] b = BitConverter.GetBytes(val);
            RegSetValueExW(hKey, name, 0, 4, b, 4);
        }

        private static void SetSz(IntPtr hKey, string name, string val) {
            byte[] b = Encoding.Unicode.GetBytes((val ?? "") + "\0");
            RegSetValueExW(hKey, name, 0, 1, b, b.Length);
        }

        public static void ForceWriteHklmFolderType(string subKey, string sortBy, string colList) {
            EnableBackupRestore();
            UIntPtr HKLM = (UIntPtr)0x80000002;
            uint[] views = Environment.Is64BitOperatingSystem ? new uint[] { 0x0100, 0x0200 } : new uint[] { 0x0000 };
            foreach (uint vw in views) {
                IntPtr hKey;
                if (RegOpenKeyExW(HKLM, subKey, 0x00000004, 0x0002001F | vw, out hKey) == 0 && hKey != IntPtr.Zero) {
                    SetDword(hKey, "LogicalViewMode", 4);
                    SetDword(hKey, "Mode", 3);
                    SetDword(hKey, "IconSize", 16);
                    SetDword(hKey, "GroupView", 0);
                    SetSz(hKey, "GroupBy", "");
                    SetSz(hKey, "SortByList", sortBy);
                    if (!string.IsNullOrEmpty(colList)) {
                        SetSz(hKey, "ColumnList", colList);
                    }
                    RegCloseKey(hKey);
                }
            }
        }

        public static byte[] BuildLogFont(string face, double ptSize, int dpi, int weight) {
            byte[] buf = new byte[92];
            int lfHeight = -(int)Math.Round(ptSize * dpi / 72.0);
            BitConverter.GetBytes(lfHeight).CopyTo(buf, 0);
            BitConverter.GetBytes(weight).CopyTo(buf, 16);
            buf[23] = 1;
            buf[26] = 5;
            byte[] nameBytes = Encoding.Unicode.GetBytes(face ?? "Segoe UI");
            int copyLen = Math.Min(nameBytes.Length, 62);
            Array.Copy(nameBytes, 0, buf, 28, copyLen);
            return buf;
        }

        public static int GetSystemDpi(int regDpi) {
            int dpi = regDpi;
            try {
                IntPtr hdc = GetDC(IntPtr.Zero);
                if (hdc != IntPtr.Zero) {
                    int d = GetDeviceCaps(hdc, 90);
                    ReleaseDC(IntPtr.Zero, hdc);
                    if (d >= 96) dpi = Math.Max(dpi, d);
                }
            } catch {}
            return (dpi >= 96) ? dpi : 96;
        }

        public static void ApplyLiveFonts(string face, double iconPt, double capPt, int regDpi) {
            int dpi = GetSystemDpi(regDpi);
            byte[] iconLf = BuildLogFont(face, iconPt, dpi, 400);
            byte[] capLf = BuildLogFont(face, capPt, dpi, 400);
            SystemParametersInfoW(0x0022, 92, iconLf, 3);

            byte[] ncm = new byte[504];
            BitConverter.GetBytes(504).CopyTo(ncm, 0);
            if (SystemParametersInfoW(0x0029, 504, ncm, 0)) {
                int capPx = Math.Abs(BitConverter.ToInt32(capLf, 0));
                int iconPx = Math.Abs(BitConverter.ToInt32(iconLf, 0));
                int curCapH = BitConverter.ToInt32(ncm, 20);
                int curMenuH = BitConverter.ToInt32(ncm, 220);
                if (capPx + 10 > curCapH) BitConverter.GetBytes(capPx + 10).CopyTo(ncm, 20);
                if (iconPx + 8 > curMenuH) BitConverter.GetBytes(iconPx + 8).CopyTo(ncm, 220);
                Array.Copy(capLf, 0, ncm, 24, 92);
                Array.Copy(iconLf, 0, ncm, 124, 92);
                Array.Copy(iconLf, 0, ncm, 224, 92);
                Array.Copy(iconLf, 0, ncm, 316, 92);
                Array.Copy(iconLf, 0, ncm, 408, 92);
                SystemParametersInfoW(0x002A, 504, ncm, 3);
            }
            IntPtr res;
            SendMessageTimeoutW((IntPtr)0xFFFF, 0x001A, IntPtr.Zero, "WindowMetrics", 2, 500, out res);
        }

        public static void RefreshShell() {
            try {
                SHChangeNotify(0x08000000, 0x0000, IntPtr.Zero, IntPtr.Zero);
            } catch {}
        }
    }
}
'@ -ErrorAction SilentlyContinue

    function global:Set-GinThisPcIconName {
        param([string]$IconName)
        if ([string]::IsNullOrWhiteSpace($IconName)) { return }
        $clsid = "{20D04FE0-3AEA-1069-A2D8-08002B30309D}"
        $expSub = "Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\$clsid"
        $clsSub = "Software\Classes\CLSID\$clsid"
        $views = if ([Environment]::Is64BitOperatingSystem) { @([Microsoft.Win32.RegistryView]::Registry64, [Microsoft.Win32.RegistryView]::Registry32) } else { @([Microsoft.Win32.RegistryView]::Default) }
        foreach ($vw in $views) {
            try {
                $hkcu = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::CurrentUser, $vw)
                foreach ($sub in @($expSub, $clsSub)) {
                    $k = $hkcu.CreateSubKey($sub, $true)
                    if ($k) {
                        $k.SetValue("", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                        $k.SetValue("LocalizedString", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                        $k.Close()
                    }
                }
                $hkcu.Close()
            } catch {}
            try {
                $hku = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::Users, $vw)
                foreach ($sid in $hku.GetSubKeyNames()) {
                    if ($sid -match '^S-1-5-21-' -and $sid -notmatch '_Classes$') {
                        foreach ($sub in @("$sid\$expSub", "$sid\$clsSub")) {
                            try {
                                $uk = $hku.CreateSubKey($sub, $true)
                                if ($uk) {
                                    $uk.SetValue("", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                                    $uk.SetValue("LocalizedString", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                                    $uk.Close()
                                }
                            } catch {}
                        }
                    } elseif ($sid -match '^S-1-5-21-.*_Classes$') {
                        try {
                            $ck = $hku.CreateSubKey("$sid\CLSID\$clsid", $true)
                            if ($ck) {
                                $ck.SetValue("", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                                $ck.SetValue("LocalizedString", $IconName, [Microsoft.Win32.RegistryValueKind]::String)
                                $ck.Close()
                            }
                        } catch {}
                    }
                }
                $hku.Close()
            } catch {}
        }
        try { [GinNative.Win32Desktop]::RefreshShell() } catch {}
    }

    # Universal Helper: Set Default Folder View to List & Sort by Type (Universal Explorer View & Bags Multi-Profile Enforcement)
    function global:Apply-FolderViewListSortType {
        try {
            # 1. Purge stale per-folder view caches (Bags / BagMRU / Streams\Defaults)
            $purgeCache = {
                param($hivePrefix)
                try {
                    $bagsClasses = "$hivePrefix\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags"
                    $bagMruClasses = "$hivePrefix\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU"
                    $bagsWin = "$hivePrefix\Software\Microsoft\Windows\Shell\Bags"
                    $bagMruWin = "$hivePrefix\Software\Microsoft\Windows\Shell\BagMRU"
                    $strmDefaults = "$hivePrefix\Software\Microsoft\Windows\CurrentVersion\Explorer\Streams\Defaults"

                    if (Test-Path $bagMruClasses) { Remove-Item -Path $bagMruClasses -Recurse -Force -ErrorAction SilentlyContinue }
                    if (Test-Path $bagMruWin) { Remove-Item -Path $bagMruWin -Recurse -Force -ErrorAction SilentlyContinue }
                    if (Test-Path $strmDefaults) { Remove-Item -Path $strmDefaults -Recurse -Force -ErrorAction SilentlyContinue }

                    if (Test-Path $bagsClasses) {
                        Get-ChildItem -Path $bagsClasses -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -ne "AllFolders" } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                    }
                    if (Test-Path $bagsWin) {
                        Get-ChildItem -Path $bagsWin -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -ne "AllFolders" } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                    }
                } catch {}
            }

            # 2. Configure AllFolders\Shell template across Classes and Standard Windows Shell
            $applyAllFolders = {
                param($hivePrefix)
                try {
                    $folderGuids = @(
                        "{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}", # Generic
                        "{7D49D726-3C21-4F05-99AA-FDC2C9474656}", # Documents
                        "{B36BF504-8659-472C-8212-D5FA9EDC879F}", # Pictures
                        "{94D6DDCC-4A68-4175-A374-BD5838EBE0B0}", # Music
                        "{5FA2927E-4556-43E9-82D7-5047BCE63C29}", # Videos
                        "{885A186E-A440-4ADA-812B-DB871B942259}", # Downloads
                        "{7FDE1A1E-8B31-49A5-93B8-6BE14CFA4943}", # Generic Search Results
                        "{24CCB8A6-C45A-477D-9375-CC38D186CF7F}", # Network Shares
                        "{672ECD72-7812-4C53-9D03-F4B7236624CA}", # Open With
                        "{CD502335-EC3A-4F02-9A10-83D8977E590C}", # User Files
                        "{5F4E287C-63CE-4662-9966-BF345D14E3D2}", # Generic Library
                        "{36011842-D407-4500-8034-5A01E8136EB6}", # Document Library
                        "{4DCAAE92-7062-4941-B4A9-94794CA0703C}", # Picture Library
                        "{4F01DE0-4450-47BA-9FDD-E0E1EDA41730}",  # Music Library
                        "{631958A6-D879-4188-B66D-33044030D6A5}", # Video Library
                        "{D6791A63-E7E2-4FF7-B822-258D332BB266}", # Storage Provider Generic
                        "{FBB34770-C92A-4B15-83C7-98594190B184}", # Storage Provider Documents
                        "{0B2BAE60-4CD0-40EA-8C89-E1D15DEB36D0}", # Storage Provider Pictures
                        "{3F2A726C-CE5E-4933-7FC3-30F31BAB76F8}", # Storage Provider Music
                        "{4D3427C7-7AE2-426B-9A89-93E65E450F30}"  # Storage Provider Videos
                    )

                    foreach ($baseBags in @(
                        "$hivePrefix\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders",
                        "$hivePrefix\Software\Microsoft\Windows\Shell\Bags\AllFolders"
                    )) {
                        foreach ($sub in @("Shell", "ComDlg", "ComDlg32")) {
                            $subPath = "$baseBags\$sub"
                            if (-not (Test-Path $subPath)) {
                                New-Item -Path $subPath -Force -ErrorAction SilentlyContinue | Out-Null
                            }
                            Set-ItemProperty -Path $subPath -Name "FolderType" -Value "Generic" -Type String -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $subPath -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $subPath -Name "Mode" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $subPath -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $subPath -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $subPath -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue

                            foreach ($fg in $folderGuids) {
                                $gPath = "$subPath\$fg"
                                if (-not (Test-Path $gPath)) {
                                    New-Item -Path $gPath -Force -ErrorAction SilentlyContinue | Out-Null
                                }
                                Set-ItemProperty -Path $gPath -Name "FFlags" -Value 0x41200001 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $gPath -Name "Mode" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $gPath -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $gPath -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $gPath -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $gPath -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue
                            }
                        }
                    }
                } catch {}
            }

            # 3. Configure FolderTypes (HKCU & HKU)
            $applyFolderTypes = {
                param($hivePrefix)
                try {
                    $ftRoot = "$hivePrefix\Software\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes"
                    if (-not (Test-Path $ftRoot)) {
                        $tempReg = "$env:TEMP\GIN_FolderTypes.reg"
                        cmd.exe /c "reg.exe export ""HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes"" ""$tempReg"" /y" 2>$null | Out-Null
                        if (Test-Path $tempReg) {
                            $targetRegHive = if ($hivePrefix -match '^HKCU:?$') { "HKEY_CURRENT_USER" } elseif ($hivePrefix -eq "HKLM:\DefUserHive") { "HKEY_LOCAL_MACHINE\DefUserHive" } else { ($hivePrefix -replace '^Registry::', '') }
                            (Get-Content -Path $tempReg) -replace 'HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes', "$targetRegHive\Software\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes" | Set-Content -Path $tempReg -Encoding Unicode
                            cmd.exe /c "reg.exe import ""$tempReg"" /reg:64" 2>$null | Out-Null
                            Remove-Item -Path $tempReg -Force -ErrorAction SilentlyContinue
                        }
                    }

                    if (Test-Path $ftRoot) {
                        Get-ChildItem -Path $ftRoot -ErrorAction SilentlyContinue | ForEach-Object {
                            $ftKey = $_.PSPath
                            Set-ItemProperty -Path $ftKey -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $ftKey -Name "Mode" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $ftKey -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $ftKey -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $ftKey -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue
                            Set-ItemProperty -Path $ftKey -Name "GroupBy" -Value "" -Type String -Force -ErrorAction SilentlyContinue

                            $topViews = "$ftKey\TopViews"
                            if (Test-Path $topViews) {
                                Set-ItemProperty -Path $topViews -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $topViews -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $topViews -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $topViews -Name "GroupBy" -Value "" -Type String -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $topViews -Name "GroupAscending" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                                Set-ItemProperty -Path $topViews -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

                                Get-ChildItem -Path $topViews -ErrorAction SilentlyContinue | ForEach-Object {
                                    $tvKey = $_.PSPath
                                    Set-ItemProperty -Path $tvKey -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                                    Set-ItemProperty -Path $tvKey -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                                    Set-ItemProperty -Path $tvKey -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue
                                    Set-ItemProperty -Path $tvKey -Name "GroupBy" -Value "" -Type String -Force -ErrorAction SilentlyContinue
                                    Set-ItemProperty -Path $tvKey -Name "GroupAscending" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                                    Set-ItemProperty -Path $tvKey -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

                                    try {
                                        $colList = (Get-ItemProperty -Path $tvKey -Name "ColumnList" -ErrorAction SilentlyContinue).ColumnList
                                        if ($colList -and ($colList -notmatch "System\.ItemTypeText")) {
                                            $newColList = $colList -replace '^prop:', 'prop:0System.ItemTypeText;'
                                            Set-ItemProperty -Path $tvKey -Name "ColumnList" -Value $newColList -Type String -Force -ErrorAction SilentlyContinue
                                        }
                                    } catch {}
                                }
                            }
                        }
                    }
                } catch {}
            }

            # 4. Configure This PC Root Bags (Slot 1)
            $applyThisPcBags = {
                param($hivePrefix)
                try {
                    $bagMru = "$hivePrefix\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\BagMRU"
                    $bags = "$hivePrefix\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags"

                    if (-not (Test-Path $bagMru)) { New-Item -Path $bagMru -Force -ErrorAction SilentlyContinue | Out-Null }
                    Set-ItemProperty -Path $bagMru -Name "NodeSlots" -Value ([byte[]]@(0x02)) -Type Binary -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $bagMru -Name "MRUListEx" -Value ([byte[]]@(0x00,0x00,0x00,0x00,0xFF,0xFF,0xFF,0xFF)) -Type Binary -Force -ErrorAction SilentlyContinue

                    $thisPcPidl = [byte[]]@(0x14,0x00,0x1F,0x50,0xE0,0x4F,0xD0,0x20,0xEA,0x3A,0x69,0x10,0xA2,0xD8,0x08,0x00,0x2B,0x30,0x30,0x9D,0x00,0x00)
                    Set-ItemProperty -Path $bagMru -Name "0" -Value $thisPcPidl -Type Binary -Force -ErrorAction SilentlyContinue

                    $slot0Path = "$bagMru\0"
                    if (-not (Test-Path $slot0Path)) { New-Item -Path $slot0Path -Force -ErrorAction SilentlyContinue | Out-Null }
                    Set-ItemProperty -Path $slot0Path -Name "NodeSlot" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

                    $thisPcGuid = '{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}'
                    foreach ($sub in @("Shell", "ComDlg")) {
                        $thisPcPath = "$bags\1\$sub\$thisPcGuid"
                        if (-not (Test-Path $thisPcPath)) { New-Item -Path $thisPcPath -Force -ErrorAction SilentlyContinue | Out-Null }
                        Set-ItemProperty -Path $thisPcPath -Name "FFlags" -Value 0x41200001 -Type DWord -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $thisPcPath -Name "LogicalViewMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $thisPcPath -Name "Mode" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $thisPcPath -Name "IconSize" -Value 16 -Type DWord -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $thisPcPath -Name "GroupView" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $thisPcPath -Name "SortByList" -Value "prop:System.ItemTypeText;System.ItemNameDisplay;" -Type String -Force -ErrorAction SilentlyContinue
                    }
                } catch {}
            }

            $configureUserHive = {
                param($hivePrefix)
                & $purgeCache $hivePrefix
                & $applyAllFolders $hivePrefix
                & $applyFolderTypes $hivePrefix
                & $applyThisPcBags $hivePrefix
            }

            # 0. Enforce System-Wide HKLM FolderTypes & TopViews (Windows 10/11 reads FolderTypes ONLY from HKLM!)
            try {
                $hklmFtBase = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes"
                $sortProp = "prop:System.ItemTypeText;System.ItemNameDisplay"
                if (Test-Path $hklmFtBase) {
                    Get-ChildItem -Path $hklmFtBase -ErrorAction SilentlyContinue | ForEach-Object {
                        $ftGuid = $_.PSChildName
                        $relFt = "SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes\$ftGuid"
                        [GinNative.Win32Desktop]::ForceWriteHklmFolderType($relFt, $sortProp, "")
                        $tvBase = Join-Path $_.PSPath "TopViews"
                        if (Test-Path $tvBase) {
                            [GinNative.Win32Desktop]::ForceWriteHklmFolderType("$relFt\TopViews", $sortProp, "")
                            Get-ChildItem -Path $tvBase -ErrorAction SilentlyContinue | ForEach-Object {
                                $tvGuid = $_.PSChildName
                                $newCol = ""
                                try {
                                    $colList = (Get-ItemProperty -Path $_.PSPath -Name "ColumnList" -ErrorAction SilentlyContinue).ColumnList
                                    if ($colList -and ($colList -notmatch "System\.ItemTypeText")) {
                                        $newCol = $colList -replace '^prop:', 'prop:0System.ItemTypeText;'
                                    }
                                } catch {}
                                [GinNative.Win32Desktop]::ForceWriteHklmFolderType("$relFt\TopViews\$tvGuid", $sortProp, $newCol)
                            }
                        }
                    }
                }
            } catch {}

            # A. Current User (HKCU:)
            & $configureUserHive "HKCU:"

            # B. All loaded interactive user profiles in HKEY_USERS (S-1-5-21-*)
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uSid = $_.PSChildName
                & $configureUserHive "Registry::HKEY_USERS\$uSid"
            }

            # C. Default User Profile Hive (C:\Users\Default\NTUSER.DAT)
            try {
                $defHive = "C:\Users\Default\NTUSER.DAT"
                if (Test-Path $defHive) {
                    cmd.exe /c 'reg.exe load HKLM\DefUserHive "C:\Users\Default\NTUSER.DAT"' 2>$null | Out-Null
                    & $configureUserHive "HKLM:\DefUserHive"
                    [GC]::Collect()
                    Start-Sleep -Milliseconds 150
                    cmd.exe /c "reg.exe unload HKLM\DefUserHive" 2>$null | Out-Null
                }
            } catch {}

            # D. Persistent Startup Hook in Run: Keeps Folder View List + Sort by Type guaranteed at every user logon
            $runFolderView = 'powershell.exe -WindowStyle Hidden -NoProfile -Command "Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell'' -Name ''FolderType'' -Value ''Generic'' -Type String -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell'' -Name ''LogicalViewMode'' -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell'' -Name ''Mode'' -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell'' -Name ''SortByList'' -Value ''prop:System.ItemTypeText;System.ItemNameDisplay;'' -Type String -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}'' -Name ''LogicalViewMode'' -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}'' -Name ''Mode'' -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue; Set-ItemProperty -Path ''HKCU:\Software\Classes\Local Settings\Software\Microsoft\Windows\Shell\Bags\AllFolders\Shell\{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}'' -Name ''SortByList'' -Value ''prop:System.ItemTypeText;System.ItemNameDisplay;'' -Type String -Force -ErrorAction SilentlyContinue"'
            # [v077] Disabled duplicate PS Run entry: Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -Name "GIN-FolderViewListSortType" -Value $runFolderView -Force -ErrorAction SilentlyContinue
            # [v077] Disabled duplicate PS Run entry: Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run" -Name "GIN-FolderViewListSortType" -Value $runFolderView -Force -ErrorAction SilentlyContinue
        } catch {}
    }

    Apply-TaskbarPreferences
    Apply-Win7BlueTheme
    Apply-FolderViewListSortType

    foreach ($cmd in $wuCommands) {
        $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
        cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
        if ([Environment]::Is64BitOperatingSystem) {
            cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
        }
    }
} catch {}


# ==============================================================================

#  GIN-WIN-OPTIMIZER PLUS                                          v079

#  Rule: Strict Version Increment Mandate (v032 -> v079)
try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.Encoding]::UTF8
} catch {}

#  Trilingual: [1] English | [2] Čeština | [3] Русский

#  Author: Vladimir Bulantsev (GinCz) & Antigravity

#  Encoding: UTF-8 (No BOM) | Single-Window WPF Polyglot Hybrid CMD/PowerShell

# ==============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

[Console]::InputEncoding  = [System.Text.Encoding]::UTF8

$OutputEncoding           = [System.Text.Encoding]::UTF8

# Hide console window completely to guarantee a single unified modern window

Add-Type -MemberDefinition @"

[DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);
[DllImport("user32.dll", SetLastError = true)] public static extern bool SystemParametersInfo(uint uiAction, uint uiParam, IntPtr pvParam, uint fWinIni);

[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();

[DllImport("kernel32.dll")] public static extern bool Beep(uint dwFreq, uint dwDuration);

"@ -Name "Win32Console" -Namespace "Win32Utils" -ErrorAction SilentlyContinue

$hConsole = [Win32Utils.Win32Console]::GetConsoleWindow()

if ($hConsole -ne [IntPtr]::Zero) {

    [Win32Utils.Win32Console]::ShowWindowAsync($hConsole, 0) | Out-Null

}

Add-Type -AssemblyName PresentationFramework

Add-Type -AssemblyName PresentationCore

Add-Type -AssemblyName WindowsBase

Add-Type -AssemblyName System.Drawing

Add-Type -AssemblyName System.Windows.Forms -ErrorAction SilentlyContinue

# Trilingual Localization Dictionary

$t = @{

    "en" = @{

        "Title" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"

        "HeaderTitle" = "Computer Information"

        "HeaderSub" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"

        "HostFormat" = "Device: {0}{3} | Windows: {1} | IP: {2}"
        "QuickSetupTitle" = "⚡ Quick PC Setup:"
        "LblHostname" = "PC Name (NetBIOS):"
        "LblDescription" = "Description:"
        "LblDns" = "DNS:"
        "LblTimeZone" = "Time Zone:"
        "LblRegion" = "Region:"
        "LblLocale" = "Formats:"
        "LblKeyboards" = "Keyboards:"
        "LblFont" = "Font:"
        "ChkNetPrivate" = "Private Net + SMB"
        "ChkRdp" = "Enable RDP (3389)"
        "ChkNtpSync" = "Sync Time (NTP)"

        "Presets" = "Presets:"

        "BtnPresetFast" = "⚡ Fast Clean (Default)"
        "BtnSelectAll" = "✓ Select All (Max Clean + Heavy)"

        "BtnDeselectAll" = "✗ Deselect All"

        "BtnPresetOffice" = "🏢 Office (Keep OneDrive)"

        "BtnPresetGaming" = "⚡ Gaming (Keep Xbox)"

        "BtnStart" = "🚀 OPTIMIZE"

        "BtnStartBottom" = "🚀 Optimize"

        "BtnExport" = "💾 Export Log"

        "BtnExit" = "Exit"

        "BtnSkip" = "⏭ SKIP STEP"

        "BtnClear" = "🧹 Clear"

        "BtnCopy" = "📋 Copy"

        "StatusReady" = "Ready. Configure checkboxes and click OPTIMIZE."

        "StatusRunning" = "Optimizing... Progress:"

        "StatusDone" = "Optimization Complete! Total tasks executed:"

        "grpPrivacy" = "1. Privacy & Diagnostics Telemetry"

        "grpSecurity" = "2. Security, UAC & SmartScreen"

        "grpCloud" = "3. Cloud & Consumer Features"

        "grpEdge" = "4. Microsoft Edge & Browsers"

        "grpUI" = "5. Explorer, Desktop & Taskbar (Dism++ Tweaks)"

        "grpContextMenu" = "6. Context Menu Cleanup (Right-Click)"

        "grpWinUpdate" = "7. Windows Update, BSOD & System"

        "grpApps" = "8. App Debloater & Provisioned Packages"

        "grpServices" = "9. System Performance & Services"

        "grpClean" = "10. Cache, Temp & Component Cleaning"

        "chk_telem_diagtrack" = "Disable Connected User Experiences & Telemetry (DiagTrack)"

        "chk_telem_dmwappush" = "Disable WAP Push Message Routing Service (dmwappushservice)"

        "chk_telem_wer" = "Disable Windows Error Reporting Service (WerSvc)"

        "chk_telem_allow_telem" = "Disable Diagnostics Data Collection via Policy (AllowTelemetry = 0)"

        "chk_telem_ad_id" = "Disable Advertising ID for all user profiles"

        "chk_telem_inking" = "Disable Inking & Typing Data Personalization"

        "chk_telem_activity" = "Disable Activity History (Timeline) & Cloud Sync"

        "chk_telem_location" = "Disable Geolocation & Location Sensor Service (lfsvc)"

        "chk_telem_feedback" = "Disable Windows Feedback Surveys & Prompts"

        "chk_telem_tasks" = "Disable Scheduled Telemetry & Customer Experience Tasks"

        "chk_telem_cortana" = "Disable and Block Cortana Assistant in Registry"

        "chk_net_wifi_privacy" = "Wi-Fi: Disable Random Hardware Addresses (MAC) & Disable Hotspot 2.0 Online Sign-Up"

        "chk_sec_uac_quiet" = "Total Zero-UAC (Disable UAC completely: EnableLUA=0, Slider to zero, no elevation prompts)"

        "chk_sec_admin_approval" = "Enable Admin Approval Mode for built-in Administrator account"

        "chk_sec_smartscreen" = "Disable SmartScreen filter for apps and File Explorer"

        "chk_sec_open_file_warning" = "Disable ''Open File - Security Warning'' for downloaded files"
        "chk_sec_defender_exclusions" = "Configure Windows Defender performance exclusions (Network shares, D:\UTIL, D:\AI, D:\MEGA, Git/MEGA)"

        "chk_cloud_onedrive" = "Completely remove Microsoft OneDrive (slow - may break OneDrive sync)"

        "chk_cloud_settings_sync" = "Disable Settings Synchronization with Microsoft Account"

        "chk_cloud_bing_search" = "Disable Bing Web Search in Start Menu (keep local search only)"

        "chk_cloud_spotlight" = "Disable Windows Spotlight lock screen ads & suggestions"

        "chk_cloud_consumer_features" = "Block automatic background installation of sponsored apps"

        "chk_edge_background" = "Prevent Edge from running in background after closing window"

        "chk_edge_startup_boost" = "Disable Edge Startup Boost (frees RAM at boot)"

        "chk_edge_telemetry" = "Disable Edge diagnostics and telemetry data reporting"

        "chk_edge_sidebar" = "Disable Edge sidebar, shopping suggestions, and built-in AI"

        "chk_edge_prelaunch" = "Disable Edge prelaunch during Windows startup"

        "chk_edge_first_run" = "Prevent Edge First Run Experience and welcome page"

        "chk_edge_unpin" = "Unpin Edge & Internet Explorer from Taskbar, block auto-reinstall"
        "chk_browser_updaters" = "Disable background updaters (CentBrowser, Brave, Opera, Firefox — reversible)"

        "chk_reloc_documents" = "Relocate Documents folder to D:\DOCS (migrates files & shell paths)"
        "chk_reloc_desktop" = "Relocate Desktop folder to D:\DOCS\desktop (migrates files & shell paths)"
        "BtnReboot" = "⚡ REBOOT"
        "chk_ui_widgets" = "Disable and remove Windows 11 Widgets & News (TaskbarDa & WebExperience)"

        "chk_ui_teams_chat" = "Remove Microsoft Teams Chat icon from Taskbar"

        "chk_ui_copilot" = "Disable Windows Copilot AI (Taskbar button and side panel)"

        "chk_ui_recall" = "Disable Windows Recall AI (background screen snapshot taking)"

        "chk_ui_start_ads" = "Clean Start Menu: Remove Recommended section, suggestions & recent history"

        "chk_ui_explorer_ads" = "Disable OneDrive and Office sync promo ads in File Explorer"

        "chk_ui_welcome_screen" = "Disable 'Let\'s finish setting up your device' welcome screen"
        "chk_ui_lockscreen_clean" = "Lock screen: Disable fun facts/ads, show lock screen background on sign-in"
        "chk_ui_color_accent_theme" = "Color scheme: Classic XP/Win7 Blue theme (Blue Accent, Light Apps, Dark System)"
        "chk_ui_text_scale_110" = "Accessibility text size: 110% (user profile, skipped on Server)"
        "chk_ui_terminal_no_paste_warn" = "Windows Terminal: Disable multi-line paste warning (multiLinePasteWarning = false)"
        "chk_ui_sound_vista" = "Sound scheme: Classic Windows Vista / Aero style (optional)"
        "chk_ui_mouse_inverted_large" = "Mouse pointer: Inverted (large) system scheme with pointer shadow"

        "chk_ui_classic_context" = "Restore Windows 10 Classic Context Menu + add CMD / PowerShell (Admin)"

        "chk_ui_hide_search" = "Hide Search box and icon from Taskbar completely"

        "chk_ui_hide_taskview" = "Hide Task View button from Taskbar (eradicate button across all user profiles)"

        "chk_ui_show_all_tray_icons" = "Always show all icons in system tray (never hide behind chevron)"

        "chk_ui_never_combine_taskbar" = "Never combine taskbar buttons (show window labels separately across full width)"

        "chk_ui_show_this_pc" = "Always display 'This PC' icon on Desktop"

        "chk_ui_clock_24h_seconds" = "System Tray Clock: 24-hour format and display seconds"
        "chk_ui_region_time_czech" = "Set Region to Czech Republic, TimeZone (Prague, UTC+1), Auto-DST & Date/Time Formats"

        "chk_ui_lang_keyboards" = "Preferred Keyboards: English #1 (Default), Czech #2 (if present), Russian #2/#3"

        "chk_ui_regional_date_format" = "Regional Formats: Russian (ru-RU), Date dd.MM.yyyy, 24h Time HH:mm:ss, Monday"

        "chk_tb_small_icons" = "Use small taskbar buttons"

        "chk_tb_lock" = "Lock the Taskbar"

        "chk_tb_hide_action_center" = "Hide Action Center in system tray"

        "chk_tb_hide_people" = "Hide People button on taskbar"

        "chk_exp_open_this_pc" = "Open File Explorer directly to 'This PC' instead of Quick Access"

        "chk_ui_folder_view_list_sort_type" = "Set default folder view to List and sort by Type for all folders"

        "chk_exp_hide_user_folders" = "Hide 6 user folders (Videos, Music, 3D, etc.) from This PC window"

        "chk_exp_no_shortcut_suffix" = "Do not append '- Shortcut' text when creating shortcuts"

        "chk_exp_hide_quick_access_recent" = "Do not show recent files or frequent folders in Quick Access"

        "chk_exp_show_full_path" = "Display full folder path in File Explorer title bar"

        "chk_exp_separate_process" = "Launch folder windows in a separate process (prevents desktop crash)"

        "chk_exp_hide_nav_libraries" = "Hide 'Libraries' from File Explorer navigation pane"

        "chk_desktop_show_user_folder" = "Show User Profile Folder on Desktop"

        "chk_ctx_cleanup_bloat" = "Remove context menu bloat (OpenGit, Troubleshoot compatibility, Paint 3D, etc.)"

        "chk_ctx_winrar_email" = "WinRAR: Hide 'Compress and email...' clutter in context menu"

        "chk_wu_disable_auto_updates" = "Disable automatic Windows Updates & notifications (policy only, manual check preserved)"

        "chk_wu_exclude_drivers" = "Windows Update does not include drivers [ExcludeWUDriversInQualityUpdate]"

        "chk_wu_exclude_msrt" = "Windows Update does not include Malicious Software Removal Tool (MSRT)"

        "chk_wu_license_checks" = "Disable Windows License Validation & SoftwareProtectionPlatform (RISK: may break activation!)"

        "chk_sys_bsod_no_autoreboot" = "Disable automatic reboot on BSOD (allow reading stop code)"

        "chk_sys_small_minidump" = "Configure small kernel memory minidump (saves SSD space)"

        "chk_sys_fast_startup_off" = "Disable Fast Startup (prevents kernel corruption and driver sleep bugs)"

        "chk_sys_disable_remote_assist" = "Disable Remote Assistance (fAllowToGetHelp = 0)"

        "chk_sys_enable_photo_viewer" = "Restore classic Windows Photo Viewer (fast & lightweight)"

        "chk_sys_notepad_tweaks" = "Notepad: Enable Word Wrap and Status Bar by default"

        "chk_app_xbox" = "Remove Xbox packages (Xbox App, GameBar - uncheck if gaming PC)"

        "chk_app_gamebar_disable" = "Disable Xbox Game Bar recording & Controller button shortcut"

        "chk_app_games" = "Remove promo games (Candy Crush, Solitaire Collection, TikTok stubs)"

        "chk_app_news" = "Remove MSN News, Weather, Sports, Money / Finance apps"

        "chk_app_office_stub" = "Remove Microsoft 365 / GetOffice stub"

        "chk_srv_office_tasks" = "Purge Microsoft Office scheduled tasks (ClickToRun updates, monitor & telemetry)"

        "chk_app_clipchamp" = "Remove pre-installed Clipchamp video editor"

        "chk_app_people" = "Remove unused People components and legacy mail stub"

        "chk_app_feedback" = "Remove Feedback Hub app"

        "chk_app_get_help" = "Remove Get Help and Tips apps"

        "chk_app_phone" = "Remove Phone Link (uncheck if using smartphone integration)"

        "chk_srv_sysmain" = "Disable SysMain / Superfetch service (extends SSD lifespan)"

        "chk_srv_indexing" = "Disable Windows Search indexing service (reduces CPU/disk spikes)"

        "chk_srv_remote_reg" = "Disable Remote Registry service (security hardening)"

        "chk_srv_delivery_opt" = "Disable Delivery Optimization P2P bandwidth sharing"

        "chk_srv_reserved_storage" = "Disable Windows Reserved Storage (frees ~7 GB on disk)"

        "chk_srv_hibernation" = "Disable hibernation & delete hiberfil.sys (frees GBs on SSD)"

        "chk_srv_power_plan" = "Activate Ultimate Performance power plan"

        "chk_srv_power_sleep_screen" = "Display & Sleep timeouts: Display Never, Sleep 30m (DC) / Never (AC), Screensaver 10m"

        "chk_srv_ssd_trim" = "Deep SSD & NVMe M.2 Optimization (TRIM, NTFS Cache, ReTrim - slow)"
        "chk_srv_pagefile_auto" = "Smart dynamic pagefile on C: (auto-scaled by RAM & free SSD space)"

        "chk_srv_network_offload" = "Disable network Task Offload & Chimney (prevents latency spikes)"

        "chk_srv_visual_appearance" = "Visual effects: Adjust for best appearance (enable all animations, shadows, font smoothing)"

        "chk_srv_pca" = "Disable Program Compatibility Assistant service (PcaSvc)"

        "chk_srv_trkwks" = "Disable Distributed Link Tracking Client service (TrkWks)"

        "chk_srv_iphlpsvc" = "Disable IP Helper service (iphlpsvc - uncheck if using IPv6 VPNs)"
        "chk_srv_oem_lenovo" = "Purge / Disable Lenovo ImController bloat, services & background tasks"
        "chk_srv_startup_apps_clean" = "Purge third-party autostart programs in Run keys & Startup (manual launch only)"
        "chk_srv_intel_graphics" = "Disable Intel HD Graphics background services, tray & hotkey modules"
        "chk_srv_conexant_audio" = "Disable Conexant / Synaptics Audio background services (CxAudioSvc, CxUIUSvc, CxUtilSvc)"

        "chk_clean_user_temp" = "Clean user temporary files (%TEMP% and LocalAppData\\Temp)"

        "chk_clean_win_temp" = "Clean system temporary directory (C:\\Windows\\Temp)"

        "chk_clean_soft_dist" = "Clean Windows Update download cache (SoftwareDistribution\\Download)"

        "chk_clean_thumb_cache" = "Clean thumbnail cache databases (thumbcache_*.db)"

        "chk_clean_shaders_dns" = "Clean DirectX Shader Cache & Flush DNS"

        "chk_clean_event_logs" = "Clear all Windows Event Logs (slow)"

        "chk_clean_recycle_bin" = "Empty Recycle Bin for all local drives"

        "chk_clean_cleanmgr" = "Run automated system disk cleanup (cleanmgr - slow)"

        "chk_deep_dism_repair" = "Check & repair component store via DISM (slow - медленно)"

        "chk_deep_dism_resetbase" = "Deep clean WinSxS folder: ResetBase (slow - медленно)"

        "chk_deep_sfc_compact" = "Run SFC Scannow file verification & CompactOS (slow - медленно)"

    }

    "cs" = @{

        "Title" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"
        "HeaderTitle" = "Údaje o počítači"
        "HeaderSub" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"

        "HostFormat" = "Zařízení: {0}{3} | Windows: {1} | IP: {2}"
        "QuickSetupTitle" = "⚡ Rychlé nastavení PC:"
        "LblHostname" = "Název PC (v síti):"
        "LblDescription" = "Popis PC:"
        "LblDns" = "DNS:"
        "LblTimeZone" = "Časové pásmo:"
        "LblRegion" = "Region:"
        "LblLocale" = "Formáty:"
        "LblKeyboards" = "Klávesnice:"
        "LblFont" = "Písmo:"
        "ChkNetPrivate" = "Síť Private + SMB"
        "ChkRdp" = "Povolit RDP (3389)"
        "ChkNtpSync" = "Synch. čas (NTP)"

        "Presets" = "Předvolby:"

        "BtnPresetFast" = "⚡ Rychlé čištění (Výchozí)"
        "BtnSelectAll" = "✓ Vybrat vše (Max. čištění + Těžké)"

        "BtnDeselectAll" = "✗ Zrušit výběr"

        "BtnPresetOffice" = "🏢 Kancelář (Ponechat OneDrive)"

        "BtnPresetGaming" = "⚡ Hraní her (Ponechat Xbox)"

        "BtnStart" = "🚀 OPTIMALIZOVAT"

        "BtnStartBottom" = "🚀 Optimalizovat"

        "BtnExport" = "💾 Export protokolu"

        "BtnExit" = "Konec"

        "BtnSkip" = "⏭ PŘESKOČIT KROK"

        "BtnClear" = "🧹 Vyčistit"

        "BtnCopy" = "📋 Kopírovat"

        "StatusReady" = "Připraveno. Nastavte volby a klikněte na OPTIMALIZOVAT."

        "StatusRunning" = "Probíhá optimalizace... Průběh:"

        "StatusDone" = "Optimalizace byla úspěšně dokončena! Celkem úloh:"

        "grpPrivacy" = "1. Soukromí a diagnostická telemetrie"

        "grpSecurity" = "2. Zabezpečení, UAC a SmartScreen"

        "grpCloud" = "3. Cloud a spotřebitelské funkce"

        "grpEdge" = "4. Optimalizace Microsoft Edge a prohlížečů"

        "grpUI" = "5. Průzkumník, Plocha a Hlavní panel (Dism++)"

        "grpContextMenu" = "6. Čištění kontextové nabídky (Pravé tlačítko)"

        "grpWinUpdate" = "7. Windows Update, BSOD a Systém"

        "grpApps" = "8. Odstranění aplikací a zbytečného bloatware"

        "grpServices" = "9. Výkon systému a optimalizace služeb"

        "grpClean" = "10. Čištění mezipaměti a hluboký úklid"

        "chk_telem_diagtrack" = "Zakázat Telemetrii a sledování uživatelských zkušeností (DiagTrack)"

        "chk_telem_dmwappush" = "Zakázat službu směrování zpráv WAP Push (dmwappushservice)"

        "chk_telem_wer" = "Zakázat službu Zasílání zpráv o chybách systému Windows (WerSvc)"

        "chk_telem_allow_telem" = "Zakázat sběr diagnostických dat pomocí zásad (AllowTelemetry = 0)"

        "chk_telem_ad_id" = "Zakázat reklamní identifikátor (Advertising ID) pro všechny účty"

        "chk_telem_inking" = "Zakázat přizpůsobení psaní rukou a zadávání na klávesnici"

        "chk_telem_activity" = "Zakázat historii aktivit (časovou osu) a cloudovou synchronizaci"

        "chk_telem_location" = "Zakázat geolokaci a službu snímače polohy (lfsvc)"

        "chk_telem_feedback" = "Zakázat dotazníky zpětné vazby systému Windows"

        "chk_telem_tasks" = "Zakázat naplánované úlohy zákaznické zkušenosti (CEIP) a telemetrie"

        "chk_telem_cortana" = "Zakázat a zablokovat hlasovou asistentku Cortana v registru"

        "chk_net_wifi_privacy" = "Wi-Fi: Vypnout náhodné hardwarové adresy (MAC) a vypnout Hotspot 2.0 Online Sign-Up"

        "chk_sec_uac_quiet" = "Úplné vypnutí UAC (Řízení uživatelských účtů na nulu: EnableLUA=0, jezdec na nulu, bez výzev)"

        "chk_sec_admin_approval" = "Povolit režim schvalování správcem pro vestavěný účet Administrator"

        "chk_sec_smartscreen" = "Zakázat filtr SmartScreen pro aplikace a Průzkumník souborů"

        "chk_sec_open_file_warning" = "Zakázat varování ''Otevřít soubor - varování zabezpečení'' pro stažené soubory"
        "chk_sec_defender_exclusions" = "Nastavit výjimky Windows Defender pro výkon (Síťové disky, D:\UTIL, D:\AI, D:\MEGA, Git/MEGA)"

        "chk_cloud_onedrive" = "Zcela odinstalovat Microsoft OneDrive (slow - pomalé)"

        "chk_cloud_settings_sync" = "Zakázat synchronizaci nastavení s účtem Microsoft"

        "chk_cloud_bing_search" = "Zakázat vyhledávání Bing v nabídce Start (pouze místní hledání)"

        "chk_cloud_spotlight" = "Zakázat Windows Spotlight (reklamy na zamykací obrazovce)"

        "chk_cloud_consumer_features" = "Blokovat automatickou instalaci sponzorovaných aplikací na pozadí"

        "chk_edge_background" = "Zabránit běhu prohlížeče Edge na pozadí po zavření okna"

        "chk_edge_startup_boost" = "Zakázat funkci Startup Boost u Edge (uvolní RAM při startu)"

        "chk_edge_telemetry" = "Zakázat diagnostická data a telemetrii v Microsoft Edge"

        "chk_edge_sidebar" = "Zakázat postranní panel Edge, nákupní tipy a integrovanou AI"

        "chk_edge_prelaunch" = "Zakázat předběžné spouštění Microsoft Edge při startu Windows"

        "chk_edge_first_run" = "Zabránit zobrazování uvítací stránky prvního spuštění v Edge"

        "chk_edge_unpin" = "Odepnout Edge a Internet Explorer z hlavního panelu, zablokovat reinstalaci"
        "chk_browser_updaters" = "Zakázat aktualizace na pozadí (CentBrowser, Brave, Opera, Firefox — vratné)"

        "chk_reloc_documents" = "Přesunout složku Dokumenty do D:\DOCS (migrace souborů a cest)"
        "chk_reloc_desktop" = "Přesunout složku Plocha do D:\DOCS\desktop (migrace souborů a cest)"
        "BtnReboot" = "⚡ REBOOT"
        "chk_ui_widgets" = "Zakázat a odebrat Widgety a Zprávy Windows 11 (TaskbarDa a WebExperience)"

        "chk_ui_teams_chat" = "Odstranit ikonu Chatu Microsoft Teams z hlavního panelu"

        "chk_ui_copilot" = "Zakázat Windows Copilot AI (tlačítko na liště a boční panel)"

        "chk_ui_recall" = "Zakázat Windows Recall AI (pořizování snímků obrazovky na pozadí)"

        "chk_ui_start_ads" = "Vyčistit nabídku Start: Skrýt sekci Doporučené, tipy a historii"

        "chk_ui_explorer_ads" = "Zakázat reklamní oznámení OneDrive a Office v Průzkumníku"

        "chk_ui_welcome_screen" = "Zakázat obrazovku 'Dokončete nastavení zařízení' po aktualizaci"
        "chk_ui_lockscreen_clean" = "Zamykací obrazovka: zakázat tipy/reklamy, zobrazit pozadí na přihlašovací obrazovce"
        "chk_ui_color_accent_theme" = "Barevné schéma: klasický modrý motiv XP/Win7 (modrý akcent, světlé aplikace)"
        "chk_ui_text_scale_110" = "Velikost textu v systému: 110 % (uživatelský profil, na Serveru přeskočeno)"
        "chk_ui_terminal_no_paste_warn" = "Windows Terminal: Zakázat varování při vkládání více řádků (multiLinePasteWarning = false)"
        "chk_ui_sound_vista" = "Zvukové schéma: Klasický styl Windows Vista (volitelné)"
        "chk_ui_mouse_inverted_large" = "Ukazatel myši: Inverzní (velké) systémové schéma se stínem ukazatele"

        "chk_ui_classic_context" = "Obnovit klasické kontextové menu Windows 10 + přidat CMD / PowerShell (Admin)"

        "chk_ui_hide_search" = "Zcela skrýt vyhledávací pole a ikonu hledání z hlavního panelu"

        "chk_ui_hide_taskview" = "Skrýt tlačítko Zobrazení úloh (Task View) z hlavního panelu pro všechny uživatele"

        "chk_ui_show_all_tray_icons" = "Vždy zobrazovat všechny ikony v oznamovací oblasti (neskrývat za šipku)"

        "chk_ui_never_combine_taskbar" = "Nikdy neseskupovat tlačítka hlavního panelu (otevřít popisky oken na plnou šířku)"

        "chk_ui_show_this_pc" = "Vždy zobrazovat ikonu 'Tento počítač' na ploše"

        "chk_ui_clock_24h_seconds" = "Hodiny v oznamovací oblasti: 24hodinový formát a sekundy"
        "chk_ui_region_time_czech" = "Nastavit region Česko, časové pásmo (Praha, UTC+1), letní čas a formát data a času"

        "chk_ui_lang_keyboards" = "Rozložení klávesnic: Angličtina #1 (Výchozí), Čeština #2 (je-li přítomna), Ruština #2/#3"

        "chk_ui_regional_date_format" = "Formát dat: Ruština (ru-RU), datum dd.MM.yyyy, čas 24h HH:mm:ss, pondělí"

        "chk_tb_small_icons" = "Použít malé ikony na hlavním panelu"

        "chk_tb_lock" = "Uzamknout hlavní panel"

        "chk_tb_hide_action_center" = "Skrýt Centrum akcí v oznamovací oblasti"

        "chk_tb_hide_people" = "Skrýt tlačítko Lidé na hlavním panelu"

        "chk_exp_open_this_pc" = "Otevírat Průzkumník souborů rovnou na 'Tento počítač' místo Rychlého přístupu"

        "chk_ui_folder_view_list_sort_type" = "Nastavit výchozí zobrazení složek na Seznam a řazení podle typu"

        "chk_exp_hide_user_folders" = "Skrýt 6 uživatelských složek (Videa, Hudba, 3D atd.) v okně Tento počítač"

        "chk_exp_no_shortcut_suffix" = "Nepřidávat text '- zástupce' při vytváření nových zástupců"

        "chk_exp_hide_quick_access_recent" = "Nezobrazovat nedávné soubory ani časté složky v Rychlém přístupu"

        "chk_exp_show_full_path" = "Zobrazovat úplnou cestu v záhlaví Průzkumníka souborů"

        "chk_exp_separate_process" = "Spouštět složky v samostatném procesu (ochrana před pádem plochy)"

        "chk_exp_hide_nav_libraries" = "Skrýt položku Knihovny z navigačního panelu Průzkumníka"

        "chk_desktop_show_user_folder" = "Zobrazit uživatelskou složku profilu na ploše"

        "chk_ctx_cleanup_bloat" = "Odstranit zbytečnosti z kontextového menu (OpenGit, Kompatibilita, Malování 3D atd.)"

        "chk_ctx_winrar_email" = "WinRAR: Skrýt položky 'Komprimovat a odeslat emailem...' v kontextovém menu"

        "chk_wu_disable_auto_updates" = "Zakázat automatické aktualizace a oznámení Windows (pouze zásady, ruční kontrola zachována)"

        "chk_wu_exclude_drivers" = "Vyloučit aktualizace ovladačů hardwaru ze služby Windows Update"

        "chk_wu_exclude_msrt" = "Vyloučit stahování nástroje pro odstranění škodlivého softwaru (MSRT)"

        "chk_wu_license_checks" = "Zakázat kontrolu licencí Windows a SoftwareProtectionPlatform (RIZIKO ztráty aktivace!)"

        "chk_sys_bsod_no_autoreboot" = "Zakázat automatický restart při modré smrti BSOD (pro zobrazení chyby)"

        "chk_sys_small_minidump" = "Nastavit malý výpis paměti Minidump při havárii (šetří místo na SSD)"

        "chk_sys_fast_startup_off" = "Zakázat Rychlé spouštění (ochrana před poškozením jádra a chybami spánku)"

        "chk_sys_disable_remote_assist" = "Zakázat Vzdálenou pomoc systému Windows (fAllowToGetHelp = 0)"

        "chk_sys_enable_photo_viewer" = "Obnovit klasický prohlížeč fotografií Windows Photo Viewer"

        "chk_sys_notepad_tweaks" = "Poznámkový blok: Ve výchozím stavu zapnout zalamování řádků a stavový řádek"

        "chk_app_xbox" = "Odstranit balíčky Xbox (Xbox App, GameBar - zrušte, pokud je PC herní)"

        "chk_app_gamebar_disable" = "Zakázat Xbox Game Bar záznam a zkratku tlačítka ovladače"

        "chk_app_games" = "Odstranit předinstalované hry (Candy Crush, Solitaire, TikTok zástupci)"

        "chk_app_news" = "Odstranit aplikace MSN Zprávy, Počasí, Sport a Finance"

        "chk_app_office_stub" = "Odstranit zástupce Microsoft 365 / GetOffice"

        "chk_srv_office_tasks" = "Odstranit naplánované úlohy Microsoft Office (ClickToRun aktualizace, monitor a telemetrie)"

        "chk_app_clipchamp" = "Odstranit předinstalovaný editor videa Clipchamp"

        "chk_app_people" = "Odstranit nepoužívanou aplikaci Lidé a starého poštovního klienta"

        "chk_app_feedback" = "Odstranit aplikaci Centrum zpětné vazby (Feedback Hub)"

        "chk_app_get_help" = "Odstranit aplikace Získat nápovědu a Tipy"

        "chk_app_phone" = "Odstranit Propojení s telefonem (Phone Link - zrušte, pokud propojujete mobil)"

        "chk_srv_sysmain" = "Zakázat službu SysMain / Superfetch (šetří životnost SSD)"

        "chk_srv_indexing" = "Zakázat indexování Windows Search (snižuje zátěž procesoru a disku)"

        "chk_srv_remote_reg" = "Zakázat službu Vzdálený registr (RemoteRegistry - zabezpečení)"

        "chk_srv_delivery_opt" = "Zakázat optimalizaci doručování P2P aktualizací přes síť"

        "chk_srv_reserved_storage" = "Zakázat Vyhrazené úložiště Windows (uvolní ~7 GB místa na disku)"

        "chk_srv_hibernation" = "Zakázat hibernaci a smazat hiberfil.sys (uvolní gigabajty na SSD)"

        "chk_srv_power_plan" = "Aktivovat schéma napájení Maximální výkon (Ultimate Plan)"

        "chk_srv_power_sleep_screen" = "Časové limity obrazovky a spánku: Displej Nikdy, Spánek 30 min (baterie) / Nikdy (síť), Šetřič 10 min"

        "chk_srv_ssd_trim" = "Hloubková optimalizace pro SSD a NVMe M.2 (TRIM, ReTrim - slow / pomalé)"
        "chk_srv_pagefile_auto" = "Chytrý dynamický stránkovací soubor na C: (podle RAM a volného místa na SSD)"

        "chk_srv_network_offload" = "Zakázat síťový Task Offload a Chimney (ochrana před skoky latence)"

        "chk_srv_visual_appearance" = "Vizuální efekty: Nastavit pro nejlepší vzhled (všechny animace, stíny a vyhlazování)"

        "chk_srv_pca" = "Zakázat Pomocníka pro kompatibilitu programů (PcaSvc)"

        "chk_srv_trkwks" = "Zakázat Klienta sledování distribuovaných odkazů (TrkWks)"

        "chk_srv_iphlpsvc" = "Zakázat službu Pomocník protokolu IP (iphlpsvc - IPv6)"
        "chk_srv_oem_lenovo" = "Vyčistit / zakázat bloatware Lenovo ImController, služby a úlohy na pozadí"
        "chk_srv_startup_apps_clean" = "Tvrdé vyčištění po spuštění (klíče Run a Po spuštění: Office, Lenovo, updaty - spouštění pouze ručně)"
        "chk_srv_intel_graphics" = "Zakázat služby Intel HD Graphics na pozadí, ikonu v liště a moduly kláves"
        "chk_srv_conexant_audio" = "Zakázat služby Conexant / Synaptics Audio na pozadí (CxAudioSvc, CxUIUSvc, CxUtilSvc)"

        "chk_clean_user_temp" = "Vyčistit uživatelské dočasné soubory (%TEMP% a LocalAppData\\Temp)"

        "chk_clean_win_temp" = "Vyčistit systémový adresář dočasných souborů (C:\\Windows\\Temp)"

        "chk_clean_soft_dist" = "Vyčistit mezipaměť aktualizací (SoftwareDistribution\\Download)"

        "chk_clean_thumb_cache" = "Vyčistit databáze miniatur souborů (thumbcache_*.db)"

        "chk_clean_shaders_dns" = "Vyčistit mezipaměť DirectX shaderů a vyprázdnit DNS cache"

        "chk_clean_event_logs" = "Vymazat všechny protokoly událostí systému Windows (slow - pomalé)"

        "chk_clean_recycle_bin" = "Vysypat Koš pro všechny místní diskové jednotky"

        "chk_clean_cleanmgr" = "Spustit automatické systémové čištění disku (cleanmgr - slow / pomalé)"

        "chk_deep_dism_repair" = "Zkontrolovat a opravit integritu komponent DISM (slow - медленно)"

        "chk_deep_dism_resetbase" = "Provést hluboké vyčištění složky WinSxS: ResetBase (slow - медленно)"

        "chk_deep_sfc_compact" = "Provést ověření souborů SFC Scannow a CompactOS (slow - медленно)"

    }

    "ru" = @{

        "Title" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"

        "HeaderTitle" = "Данные о компьютере"

        "HeaderSub" = "GIN-Win-Optimizer v079 [VladiMIR + AI]"

        "HostFormat" = "Имя ПК: {0}{3} | Windows: {1} | IP: {2}"
        "QuickSetupTitle" = "⚡ Быстрая настройка ПК:"
        "LblHostname" = "Имя ПК (в сети):"
        "LblDescription" = "Описание ПК:"
        "LblDns" = "DNS:"
        "LblTimeZone" = "Часовой пояс:"
        "LblRegion" = "Регион:"
        "LblLocale" = "Форматы:"
        "LblKeyboards" = "Клавиатуры:"
        "LblFont" = "Шрифт:"
        "ChkNetPrivate" = "Сеть Private + SMB"
        "ChkRdp" = "Вкл. RDP (3389)"
        "ChkNtpSync" = "Синхр. время (NTP)"

        "Presets" = "Пресеты:"

        "BtnPresetFast" = "⚡ Быстрая очистка (По умолчанию)"
        "BtnSelectAll" = "✓ Выбрать все (Макс. очистка + Тяжёлые)"

        "BtnDeselectAll" = "✗ Снять все"

        "BtnPresetOffice" = "🏢 Офис (Оставить OneDrive)"

        "BtnPresetGaming" = "⚡ Игры (Оставить Xbox)"

        "BtnStart" = "🚀 ОПТИМИЗИРОВАТЬ"

        "BtnStartBottom" = "🚀 Оптимизировать"

        "BtnExport" = "💾 Экспорт лога"

        "BtnExit" = "Выход"

        "BtnSkip" = "⏭ Пропустить шаг"

        "BtnClear" = "🧹 Очистить"

        "BtnCopy" = "📋 Копировать"

        "StatusReady" = "Готово к работе. Отметьте нужные пункты и нажмите ОПТИМИЗИРОВАТЬ."

        "StatusRunning" = "Выполняется оптимизация... Прогресс:"

        "StatusDone" = "Оптимизация успешно завершена! Выполнено задач:"

        "grpPrivacy" = "1. Приватность и диагностическая телеметрия"

        "grpSecurity" = "2. Безопасность, твики UAC и SmartScreen"

        "grpCloud" = "3. Облачные и потребительские функции"

        "grpEdge" = "4. Оптимизация Microsoft Edge и браузеров"

        "grpUI" = "5. Проводник, Рабочий стол и Панель задач (Dism++)"

        "grpContextMenu" = "6. Очистка контекстного меню (ПКМ)"

        "grpWinUpdate" = "7. Windows Update, BSOD и Диагностика"

        "grpApps" = "8. Удаление предустановленных приложений и мусора"

        "grpServices" = "9. Производительность и системные службы"

        "grpClean" = "10. Очистка кэша, мусора и компонентов"

        "chk_telem_diagtrack" = "Отключить службу сбора телеметрии и пользовательского опыта (DiagTrack)"

        "chk_telem_dmwappush" = "Отключить службу маршрутизации WAP Push (dmwappushservice)"

        "chk_telem_wer" = "Отключить службу регистрации ошибок Windows (WerSvc)"

        "chk_telem_allow_telem" = "Отключить сбор диагностических данных через политики (AllowTelemetry = 0)"

        "chk_telem_ad_id" = "Отключить рекламный идентификатор (Advertising ID) для всех профилей"

        "chk_telem_inking" = "Отключить сбор данных рукописного ввода и ввода с клавиатуры"

        "chk_telem_activity" = "Отключить журнал действий (Timeline) и синхронизацию с облаком"

        "chk_telem_location" = "Отключить службу геолокации и датчиков местоположения (lfsvc)"

        "chk_telem_feedback" = "Отключить опросы и запросы отзывов Windows Feedback"

        "chk_telem_tasks" = "Отключить запланированные задачи программы улучшения качества (CEIP)"

        "chk_telem_cortana" = "Отключить и заблокировать голосовой ассистент Cortana в реестре"

        "chk_net_wifi_privacy" = "Wi-Fi: отключить случайные аппаратные адреса (MAC) и отключить Hotspot 2.0 Online Sign-Up"

        "chk_sec_uac_quiet" = "Полное отключение UAC (Контроль учетных записей на ноль: EnableLUA=0, ползунок в 0, без запросов)"

        "chk_sec_admin_approval" = "Включить режим одобрения администратором для встроенной учетной записи"

        "chk_sec_smartscreen" = "Отключить фильтр SmartScreen для приложений и Проводника"

        "chk_sec_open_file_warning" = "Отключить предупреждение «Открыть файл - предупреждение системы безопасности»"
        "chk_sec_defender_exclusions" = "Настроить исключения Windows Defender (Сетевые шары, D:\UTIL, D:\AI, D:\MEGA, процессы Git/MEGA)"

        "chk_cloud_onedrive" = "Полностью удалить Microsoft OneDrive (slow - медленно)"

        "chk_cloud_settings_sync" = "Отключить синхронизацию параметров системы с учетной записью Microsoft"

        "chk_cloud_bing_search" = "Отключить поиск в интернете Bing Search в меню Пуск (оставить только локальный)"

        "chk_cloud_spotlight" = "Отключить Windows Spotlight (рекламу и советы на экране блокировки)"

        "chk_cloud_consumer_features" = "Заблокировать автоматическую фоновую загрузку стороннего мусора и игр"

        "chk_edge_background" = "Запретить Edge висеть и работать в фоне после закрытия окна"

        "chk_edge_startup_boost" = "Отключить ускорение запуска Edge (Startup Boost, освобождает память)"

        "chk_edge_telemetry" = "Отключить сбор диагностических данных и телеметрию в Edge"

        "chk_edge_sidebar" = "Отключить боковую панель Edge, рекламу покупок и встроенный ИИ"

        "chk_edge_prelaunch" = "Отключить предварительный запуск Edge при старте Windows"

        "chk_edge_first_run" = "Предотвратить показ страницы первого запуска Microsoft Edge"

        "chk_edge_unpin" = "Открепить значки Internet Explorer и Edge от панели задач и Рабочего стола"
        "chk_browser_updaters" = "Отключить фоновые обновления (CentBrowser, Brave, Opera, Firefox — обратимо)"

        "chk_reloc_documents" = "Переместить папку «Документы» в D:\DOCS (перенос файлов и путей)"
        "chk_reloc_desktop" = "Переместить «Рабочий стол» в D:\DOCS\desktop (перенос файлов и путей)"
        "BtnReboot" = "⚡ ПЕРЕЗАГРУЗКА"
        "chk_ui_widgets" = "Отключить и удалить Виджеты и Новости Windows 11 (TaskbarDa, Feeds, WebExperience)"

        "chk_ui_teams_chat" = "Убрать значок «Чат» Microsoft Teams с панели задач"

        "chk_ui_copilot" = "Отключить Windows Copilot AI (кнопку в панели задач и боковую панель)"

        "chk_ui_recall" = "Отключить Windows Recall AI (фоновый сбор снапшотов экрана)"

        "chk_ui_start_ads" = "Очистить Пуск: скрыть блок «Рекомендуем», недавние файлы, приложения и советы"

        "chk_ui_explorer_ads" = "Отключить рекламные уведомления OneDrive / Office в Проводнике"

        "chk_ui_welcome_screen" = "Отключить экран «Завершить настройку устройства» после обновлений"
        "chk_ui_lockscreen_clean" = "Экран блокировки: отключить факты/подсказки, показывать фон на экране входа"
        "chk_ui_color_accent_theme" = "Цветовая схема: классическая синяя тема XP/Win7 (синий акцент, светлые окна)"
        "chk_ui_text_scale_110" = "Размер текста в системе: 110% (профиль пользователя, на Server пропускается)"
        "chk_ui_terminal_no_paste_warn" = "Windows Terminal: отключить предупреждение при вставке (multiLinePasteWarning = false)"
        "chk_ui_sound_vista" = "Звуковая схема: классический стиль Windows Vista (необязательно)"
        "chk_ui_mouse_inverted_large" = "Курсор мыши: Инверсная (крупная) системная схема с тенью указателя"

        "chk_ui_classic_context" = "Вернуть классическое меню ПКМ Windows 10 + добавить CMD и PowerShell (Admin)"

        "chk_ui_hide_search" = "Полностью убрать строку и значок поиска с панели задач (Searchbox = 0)"

        "chk_ui_hide_taskview" = "Скрыть кнопку «Просмотр задач» (Task View) с панели задач (для всех пользователей)"

        "chk_ui_show_all_tray_icons" = "Всегда показывать все иконки в трее возле часов (не прятать под стрелку)"

        "chk_ui_never_combine_taskbar" = "Никогда не группировать кнопки панели задач (открывать во всю ширину с названиями)"

        "chk_ui_show_this_pc" = "Всегда отображать значок «Этот компьютер» на Рабочем столе"

        "chk_ui_clock_24h_seconds" = "Часы в трее: 24-часовой формат и отображение секунд"
        "chk_ui_region_time_czech" = "Регион Чехия, часовой пояс (Прага), автопереход на летнее время и формат даты/времени"

        "chk_ui_lang_keyboards" = "Порядок клавиатур: Английский #1 (по умолч.), Чешский #2 (если есть), Русский #2/#3"

        "chk_ui_regional_date_format" = "Форматы данных: Регион Русский (ru-RU), дата dd.MM.yyyy, время 24ч HH:mm:ss, понедельник"

        "chk_tb_small_icons" = "Использовать маленькие кнопки на панели задач"

        "chk_tb_lock" = "Закрепить панель задач (защита от случайного сдвига)"

        "chk_tb_hide_action_center" = "Скрыть значок Центра уведомлений в системном трее"

        "chk_tb_hide_people" = "Скрыть кнопку «Люди» (People) на панели задач"

        "chk_exp_open_this_pc" = "Открывать Проводник на «Этот компьютер» вместо «Быстрого доступа»"

        "chk_ui_folder_view_list_sort_type" = "Вид папок по умолчанию — «Список» (лист) и сортировка по типу"

        "chk_exp_hide_user_folders" = "Скрыть 6 пользовательских папок (Видео, Музыка, 3D и т.д.) в «Этот компьютер»"

        "chk_exp_no_shortcut_suffix" = "При создании ярлыков не добавлять приписку «- Ярлык»"

        "chk_exp_hide_quick_access_recent" = "Не сохранять и не показывать недавние файлы и папки в Быстром доступе"

        "chk_exp_show_full_path" = "Отображать полный путь в заголовке окна Проводника"

        "chk_exp_separate_process" = "Открывать папки в отдельном процессе (защита от зависания Рабочего стола)"

        "chk_exp_hide_nav_libraries" = "Скрыть раздел «Библиотеки» из панели навигации Проводника"

        "chk_desktop_show_user_folder" = "Отображать значок профиля пользователя на Рабочем столе"

        "chk_ctx_cleanup_bloat" = "Очистить контекстное меню ПКМ (убрать OpenGit, «Устранение неполадок», 3D Paint и др.)"

        "chk_ctx_winrar_email" = "WinRAR: Скрыть пункты «Сжать и отправить по email...» в контекстном меню"

        "chk_wu_disable_auto_updates" = "Отключить автообновление и уведомления Windows (политика, ручной поиск сохранён)"

        "chk_wu_exclude_drivers" = "Windows Update не включает в себя драйверы"

        "chk_wu_exclude_msrt" = "Обновление Windows не включает в себя средство удаления вредоносных программ"

        "chk_wu_license_checks" = "Отключить проверку лицензии Windows и SoftwareProtectionPlatform (РИСК СБРОСА АКТИВАЦИИ!)"

        "chk_sys_bsod_no_autoreboot" = "Отключить автоматическую перезагрузку при синем экране BSOD"

        "chk_sys_small_minidump" = "Настроить создание малого дампа памяти Minidump при сбоях (экономия SSD)"

        "chk_sys_fast_startup_off" = "Отключить Быстрый запуск (защита от повреждения ядра и багов гибернации)"

        "chk_sys_disable_remote_assist" = "Отключить службу удаленного помощника Windows (Remote Assistance)"

        "chk_sys_enable_photo_viewer" = "Восстановить классический быстрый Windows Photo Viewer"

        "chk_sys_notepad_tweaks" = "Блокнот: включить перенос по словам и строку состояния по умолчанию"

        "chk_app_xbox" = "Удалить пакеты Xbox (Xbox App, GameBar - снимите, если ПК игровой)"

        "chk_app_gamebar_disable" = "Отключить Xbox Game Bar (запись клипов и вызов кнопкой геймпада)"

        "chk_app_games" = "Удалить промо-игры (Candy Crush, Solitaire Collection, TikTok, Disney ярлыки)"

        "chk_app_news" = "Удалить приложения MSN News, Weather, Sports, Money / Finance"

        "chk_app_office_stub" = "Удалить заглушку Microsoft 365 / GetOffice"

        "chk_app_clipchamp" = "Удалить предустановленный видеоредактор Clipchamp"

        "chk_app_people" = "Удалить неиспользуемые компоненты People и старый почтовый клиент"

        "chk_app_feedback" = "Удалить приложение Feedback Hub (Центр отзывов)"

        "chk_app_get_help" = "Удалить приложения Get Help и Советы (Tips)"

        "chk_app_phone" = "Удалить Связь с телефоном (Phone Link - снимите, если используете со смартфоном)"

        "chk_srv_sysmain" = "Отключить службу SysMain / Superfetch (продлевает ресурс SSD)"

        "chk_srv_indexing" = "Отключить службу индексирования Windows Search (снижает нагрузку на CPU и диск)"

        "chk_srv_remote_reg" = "Отключить службу удаленного реестра (RemoteRegistry - безопасность)"

        "chk_srv_delivery_opt" = "Отключить Delivery Optimization P2P (запретить ПК раздавать обновления в сеть)"

        "chk_srv_reserved_storage" = "Отключить Reserved Storage Windows (освобождает ~7 ГБ на диске)"

        "chk_srv_hibernation" = "Отключить гибернацию и удалить hiberfil.sys (освобождает гигабайты на SSD)"

        "chk_srv_power_plan" = "Активировать схему электропитания «Максимальная производительность» (Ultimate Plan)"

        "chk_srv_power_sleep_screen" = "Таймауты дисплея и сна: экран Никогда, сон 30 мин (батарея) / Никогда (сеть), заставка 10 мин"

        "chk_srv_ssd_trim" = "Глубокая оптимизация под SSD и NVMe M.2 (TRIM, ReTrim — slow / медленно)"
        "chk_srv_pagefile_auto" = "Умный динамический файл подкачки на C: (адаптивно по объёму RAM и места на SSD)"

        "chk_srv_network_offload" = "Отключить сетевой Task Offload и Chimney (защита от скачков задержки)"

        "chk_srv_visual_appearance" = "Визуальные эффекты: Обеспечить наилучший вид (все анимации, тени, сглаживание шрифтов)"

        "chk_srv_pca" = "Отключить Помощника по совместимости программ (PcaSvc)"

        "chk_srv_trkwks" = "Отключить службу отслеживания связей NTFS (TrkWks)"

        "chk_srv_iphlpsvc" = "Отключить службу преобразования IPv6 (iphlpsvc - снимите, если нужен IPv6 VPN)"

        "chk_srv_oem_lenovo" = "Очистить / отключить bloatware Lenovo ImController, службы и фоновые задачи"
        "chk_srv_intel_graphics" = "Отключить фоновые службы Intel HD Graphics, трей и модули горячих клавиш"
        "chk_srv_conexant_audio" = "Отключить фоновые службы Conexant / Synaptics Audio (CxAudioSvc, CxUIUSvc, CxUtilSvc)"
        "chk_srv_startup_apps_clean" = "Жесткая зачистка автозагрузки (Run и Автозагрузка: Office, Lenovo, апдейтеры — запуск только вручную)"

        "chk_clean_user_temp" = "Очистить пользовательские временные файлы (%TEMP% и LocalAppData\\Temp)"

        "chk_clean_win_temp" = "Очистить общесистемный каталог временных файлов (C:\\Windows\\Temp)"

        "chk_clean_soft_dist" = "Очистить кэш скачанных обновлений Windows (SoftwareDistribution\\Download)"

        "chk_clean_thumb_cache" = "Очистить базы данных эскизов проводника (thumbcache_*.db)"

        "chk_clean_shaders_dns" = "Очистить кэш шейдеров DirectX и сбросить кэш сопоставителя DNS"

        "chk_clean_event_logs" = "Очистить все журналы событий Windows Event Logs (slow - медленно)"

        "chk_clean_recycle_bin" = "Очистить корзину для всех локальных дисков"

        "chk_clean_cleanmgr" = "Выполнить автоматическую системную очистку дисков (cleanmgr - slow / медленно)"

        "chk_deep_dism_repair" = "Проверка и восстановление хранилища DISM (slow - медленно)"

        "chk_deep_dism_resetbase" = "Глубокая очистка WinSxS: ResetBase (slow - медленно)"

        "chk_deep_sfc_compact" = "Проверка целостности SFC Scannow и CompactOS (slow - медленно)"

    }

}

# Load pure ASCII XAML UI

$xamlBase64 = (@(
        'PFdpbmRvdyB4bWxucz0iaHR0cDovL3NjaGVtYXMubWljcm9zb2Z0LmNvbS93aW5meC8yMDA2L3hhbWwvcHJlc2VudGF0aW9u'
        'IgogICAgICAgIHhtbG5zOng9Imh0dHA6Ly9zY2hlbWFzLm1pY3Jvc29mdC5jb20vd2luZngvMjAwNi94YW1sIgogICAgICAg'
        'IFRpdGxlPSJHSU4tV2luLU9wdGltaXplciB2MDY5IFtWbGFkaU1JUiArIEFJXSIKICAgICAgICBIZWlnaHQ9Ijg5MCIgV2lk'
        'dGg9IjEyODAiCiAgICAgICAgTWluSGVpZ2h0PSI3NTAiIE1pbldpZHRoPSIxMTAwIgogICAgICAgIFdpbmRvd1N0YXJ0dXBM'
        'b2NhdGlvbj0iQ2VudGVyU2NyZWVuIgogICAgICAgIFdpbmRvd1N0YXRlPSJNYXhpbWl6ZWQiCiAgICAgICAgQmFja2dyb3Vu'
        'ZD0iIzEzMTUxOCIgRm9yZWdyb3VuZD0iI2UwZTBlMCIKICAgICAgICBGb250RmFtaWx5PSJTZWdvZSBVSSIgRm9udFNpemU9'
        'IjEyIj4KICAgIDxXaW5kb3cuUmVzb3VyY2VzPgogICAgICAgIDxTdHlsZSBUYXJnZXRUeXBlPSJQYXJhZ3JhcGgiPgogICAg'
        'ICAgICAgICA8U2V0dGVyIFByb3BlcnR5PSJNYXJnaW4iIFZhbHVlPSIwIi8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVy'
        'dHk9IlBhZGRpbmciIFZhbHVlPSIwIi8+CiAgICAgICAgPC9TdHlsZT4KICAgICAgICA8U3R5bGUgVGFyZ2V0VHlwZT0iR3Jv'
        'dXBCb3giPgogICAgICAgICAgICA8U2V0dGVyIFByb3BlcnR5PSJCb3JkZXJCcnVzaCIgVmFsdWU9IiMyNTI4MmUiLz4KICAg'
        'ICAgICAgICAgPFNldHRlciBQcm9wZXJ0eT0iQm9yZGVyVGhpY2tuZXNzIiBWYWx1ZT0iMSIvPgogICAgICAgICAgICA8U2V0'
        'dGVyIFByb3BlcnR5PSJNYXJnaW4iIFZhbHVlPSIwLDAsMCw5Ii8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IlBh'
        'ZGRpbmciIFZhbHVlPSI5LDYsOSw4Ii8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkZvcmVncm91bmQiIFZhbHVl'
        'PSIjMDBiNGQ4Ii8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkZvbnRXZWlnaHQiIFZhbHVlPSJTZW1pQm9sZCIv'
        'PgogICAgICAgIDwvU3R5bGU+CiAgICAgICAgPFN0eWxlIFRhcmdldFR5cGU9IkNoZWNrQm94Ij4KICAgICAgICAgICAgPFNl'
        'dHRlciBQcm9wZXJ0eT0iRm9yZWdyb3VuZCIgVmFsdWU9IiNkNGQ0ZDgiLz4KICAgICAgICAgICAgPFNldHRlciBQcm9wZXJ0'
        'eT0iTWFyZ2luIiBWYWx1ZT0iMiwyLDIsMyIvPgogICAgICAgICAgICA8U2V0dGVyIFByb3BlcnR5PSJGb250V2VpZ2h0IiBW'
        'YWx1ZT0iTm9ybWFsIi8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkZvbnRTaXplIiBWYWx1ZT0iMTEuNSIvPgog'
        'ICAgICAgIDwvU3R5bGU+CiAgICAgICAgPFN0eWxlIFRhcmdldFR5cGU9IkJ1dHRvbiI+CiAgICAgICAgICAgIDxTZXR0ZXIg'
        'UHJvcGVydHk9IkJhY2tncm91bmQiIFZhbHVlPSIjMjUyODJlIi8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkZv'
        'cmVncm91bmQiIFZhbHVlPSIjZmZmZmZmIi8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkJvcmRlckJydXNoIiBW'
        'YWx1ZT0iIzNhM2Q0NSIvPgogICAgICAgICAgICA8U2V0dGVyIFByb3BlcnR5PSJCb3JkZXJUaGlja25lc3MiIFZhbHVlPSIx'
        'Ii8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IlBhZGRpbmciIFZhbHVlPSIxMCw1Ii8+CiAgICAgICAgICAgIDxT'
        'ZXR0ZXIgUHJvcGVydHk9IkZvbnRXZWlnaHQiIFZhbHVlPSJTZW1pQm9sZCIvPgogICAgICAgICAgICA8U2V0dGVyIFByb3Bl'
        'cnR5PSJDdXJzb3IiIFZhbHVlPSJIYW5kIi8+CiAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IlRlbXBsYXRlIj4KICAg'
        'ICAgICAgICAgICAgIDxTZXR0ZXIuVmFsdWU+CiAgICAgICAgICAgICAgICAgICAgPENvbnRyb2xUZW1wbGF0ZSBUYXJnZXRU'
        'eXBlPSJCdXR0b24iPgogICAgICAgICAgICAgICAgICAgICAgICA8Qm9yZGVyIHg6TmFtZT0iYm9yZGVyIiBCYWNrZ3JvdW5k'
        'PSJ7VGVtcGxhdGVCaW5kaW5nIEJhY2tncm91bmR9IiBCb3JkZXJCcnVzaD0ie1RlbXBsYXRlQmluZGluZyBCb3JkZXJCcnVz'
        'aH0iIEJvcmRlclRoaWNrbmVzcz0ie1RlbXBsYXRlQmluZGluZyBCb3JkZXJUaGlja25lc3N9IiBDb3JuZXJSYWRpdXM9IjMi'
        'IFBhZGRpbmc9IntUZW1wbGF0ZUJpbmRpbmcgUGFkZGluZ30iPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENvbnRl'
        'bnRQcmVzZW50ZXIgeDpOYW1lPSJjb250ZW50UHJlc2VudGVyIiBIb3Jpem9udGFsQWxpZ25tZW50PSJDZW50ZXIiIFZlcnRp'
        'Y2FsQWxpZ25tZW50PSJDZW50ZXIiIEZvY3VzYWJsZT0iRmFsc2UiIFJlY29nbml6ZXNBY2Nlc3NLZXk9IlRydWUiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgPC9Cb3JkZXI+CiAgICAgICAgICAgICAgICAgICAgICAgIDxDb250cm9sVGVtcGxhdGUu'
        'VHJpZ2dlcnM+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8VHJpZ2dlciBQcm9wZXJ0eT0iSXNNb3VzZU92ZXIiIFZh'
        'bHVlPSJUcnVlIj4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA8U2V0dGVyIFRhcmdldE5hbWU9ImJvcmRlciIg'
        'UHJvcGVydHk9IkJhY2tncm91bmQiIFZhbHVlPSIjMzUzYjQ4Ii8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'PFNldHRlciBUYXJnZXROYW1lPSJib3JkZXIiIFByb3BlcnR5PSJCb3JkZXJCcnVzaCIgVmFsdWU9IiMwMGI0ZDgiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgIDwvVHJpZ2dlcj4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxUcmlnZ2Vy'
        'IFByb3BlcnR5PSJJc1ByZXNzZWQiIFZhbHVlPSJUcnVlIj4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA8U2V0'
        'dGVyIFRhcmdldE5hbWU9ImJvcmRlciIgUHJvcGVydHk9IkJhY2tncm91bmQiIFZhbHVlPSIjMWExYzIzIi8+CiAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICA8L1RyaWdnZXI+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8VHJpZ2dlciBQcm9w'
        'ZXJ0eT0iSXNFbmFibGVkIiBWYWx1ZT0iRmFsc2UiPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxTZXR0ZXIg'
        'VGFyZ2V0TmFtZT0iYm9yZGVyIiBQcm9wZXJ0eT0iQmFja2dyb3VuZCIgVmFsdWU9IiMxYzFmMjYiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICA8U2V0dGVyIFRhcmdldE5hbWU9ImJvcmRlciIgUHJvcGVydHk9IkJvcmRlckJydXNoIiBW'
        'YWx1ZT0iIzJlMzIzYiIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxTZXR0ZXIgUHJvcGVydHk9IkZvcmVn'
        'cm91bmQiIFZhbHVlPSIjOTRhM2I4Ii8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8L1RyaWdnZXI+CiAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDwvQ29udHJvbFRlbXBsYXRlLlRyaWdnZXJzPgogICAgICAgICAgICAgICAgICAgIDwvQ29udHJv'
        'bFRlbXBsYXRlPgogICAgICAgICAgICAgICAgPC9TZXR0ZXIuVmFsdWU+CiAgICAgICAgICAgIDwvU2V0dGVyPgogICAgICAg'
        'IDwvU3R5bGU+CiAgICA8L1dpbmRvdy5SZXNvdXJjZXM+CgogICAgPEdyaWQgTWFyZ2luPSIxMiI+CiAgICAgICAgPEdyaWQu'
        'Um93RGVmaW5pdGlvbnM+CiAgICAgICAgICAgIDxSb3dEZWZpbml0aW9uIEhlaWdodD0iQXV0byIvPgogICAgICAgICAgICA8'
        'Um93RGVmaW5pdGlvbiBIZWlnaHQ9IkF1dG8iLz4KICAgICAgICAgICAgPFJvd0RlZmluaXRpb24gSGVpZ2h0PSJBdXRvIi8+'
        'CiAgICAgICAgICAgIDxSb3dEZWZpbml0aW9uIEhlaWdodD0iKiIvPgogICAgICAgICAgICA8Um93RGVmaW5pdGlvbiBIZWln'
        'aHQ9IjE3NSIvPgogICAgICAgICAgICA8Um93RGVmaW5pdGlvbiBIZWlnaHQ9IkF1dG8iLz4KICAgICAgICA8L0dyaWQuUm93'
        'RGVmaW5pdGlvbnM+CgogICAgICAgIDwhLS0gVG9wIEhlYWRlciAtLT4KICAgICAgICA8Qm9yZGVyIEdyaWQuUm93PSIwIiBC'
        'YWNrZ3JvdW5kPSIjMWExYzIxIiBDb3JuZXJSYWRpdXM9IjYiIFBhZGRpbmc9IjE0LDEwIiBNYXJnaW49IjAsMCwwLDgiIEJv'
        'cmRlckJydXNoPSIjMjUyODJlIiBCb3JkZXJUaGlja25lc3M9IjEiPgogICAgICAgICAgICA8RG9ja1BhbmVsIExhc3RDaGls'
        'ZEZpbGw9IlRydWUiPgogICAgICAgICAgICAgICAgPCEtLSBSaWdodCBDb250cm9sczogU2tpcCwgU3RhcnQsIEV4aXQgLS0+'
        'CiAgICAgICAgICAgICAgICA8U3RhY2tQYW5lbCBEb2NrUGFuZWwuRG9jaz0iUmlnaHQiIE9yaWVudGF0aW9uPSJIb3Jpem9u'
        'dGFsIiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIj4KICAgICAgICAgICAgICAgICAgICA8QnV0dG9uIE5hbWU9ImJ0blNr'
        'aXBUb3AiIENvbnRlbnQ9IuKPrSBTS0lQIFNURVAiIEJhY2tncm91bmQ9IiNkOTc3MDYiIEJvcmRlckJydXNoPSIjZjU5ZTBi'
        'IiBGb3JlZ3JvdW5kPSIjZmZmZmZmIiBGb250V2VpZ2h0PSJCb2xkIiBQYWRkaW5nPSIxNCw4IiBNYXJnaW49IjAsMCw4LDAi'
        'IEZvbnRTaXplPSIxMyIgSXNFbmFibGVkPSJGYWxzZSIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24gTmFtZT0iYnRu'
        'U3RhcnRUb3AiIENvbnRlbnQ9IvCfmoAg0J7Qn9Ci0JjQnNCY0JfQmNCg0J7QktCQ0KLQrCIgQmFja2dyb3VuZD0iIzAwNzdi'
        'NiIgQm9yZGVyQnJ1c2g9IiMwMDk2YzciIEZvcmVncm91bmQ9IiNmZmZmZmYiIEZvbnRXZWlnaHQ9IkJvbGQiIFBhZGRpbmc9'
        'IjE2LDgiIE1hcmdpbj0iMCwwLDgsMCIgRm9udFNpemU9IjEzIi8+CiAgICAgICAgICAgICAgICAgICAgPEJ1dHRvbiBOYW1l'
        'PSJidG5SZWJvb3RUb3AiIENvbnRlbnQ9IuKaoSBSRUJPT1QiIEJhY2tncm91bmQ9IiNkYzI2MjYiIEJvcmRlckJydXNoPSIj'
        'ZmY0ZDRmIiBGb3JlZ3JvdW5kPSIjZmZmZmZmIiBGb250V2VpZ2h0PSJCb2xkIiBQYWRkaW5nPSIxNiw4IiBNYXJnaW49IjAs'
        'MCw4LDAiIEZvbnRTaXplPSIxMyIgVmlzaWJpbGl0eT0iVmlzaWJsZSIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24g'
        'TmFtZT0iYnRuRXhpdFRvcCIgQ29udGVudD0iRXhpdCIgQmFja2dyb3VuZD0iIzNhMWMxYyIgQm9yZGVyQnJ1c2g9IiM2NjIy'
        'MjIiIEZvcmVncm91bmQ9IiNmZjg4ODgiIFBhZGRpbmc9IjEyLDgiLz4KICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4K'
        'CiAgICAgICAgICAgICAgICA8IS0tIENlbnRlciBDb250cm9sczogTGFuZ3VhZ2UgU3dpdGNoZXIgUGlsbHMgJiBUZWxlZ3Jh'
        'bSAtLT4KICAgICAgICAgICAgICAgIDxTdGFja1BhbmVsIERvY2tQYW5lbC5Eb2NrPSJSaWdodCIgT3JpZW50YXRpb249Ikhv'
        'cml6b250YWwiIFZlcnRpY2FsQWxpZ25tZW50PSJDZW50ZXIiIE1hcmdpbj0iMCwwLDE2LDAiPgogICAgICAgICAgICAgICAg'
        'ICAgIDxCdXR0b24gTmFtZT0iYnRuVGVsZWdyYW0iIENvbnRlbnQ9IuKciO+4jyBUZWxlZ3JhbSAoQEdpbkN6KSIgQmFja2dy'
        'b3VuZD0iIzAwODhjYyIgQm9yZGVyQnJ1c2g9IiMyOWI2ZjYiIEZvcmVncm91bmQ9IiNmZmZmZmYiIEZvbnRXZWlnaHQ9IlNl'
        'bWlCb2xkIiBQYWRkaW5nPSIxMCw1IiBNYXJnaW49IjAsMCwxMiwwIiBGb250U2l6ZT0iMTEiIFRvb2xUaXA9ItCd0LDQv9C4'
        '0YHQsNGC0Ywg0LDQstGC0L7RgNGDINCyIFRlbGVncmFtIChAR2luQ3opOiBodHRwczovL3QubWUvR2luQ3oiLz4KICAgICAg'
        'ICAgICAgICAgICAgICA8QnV0dG9uIE5hbWU9ImJ0bkxhbmdSdSIgQ29udGVudD0iUlUiIEJhY2tncm91bmQ9IiMxZTNhNWYi'
        'IEJvcmRlckJydXNoPSIjMDBiNGQ4IiBGb3JlZ3JvdW5kPSIjZmZmZmZmIiBQYWRkaW5nPSI4LDQiIE1hcmdpbj0iMCwwLDQs'
        'MCIgRm9udFNpemU9IjExIi8+CiAgICAgICAgICAgICAgICAgICAgPEJ1dHRvbiBOYW1lPSJidG5MYW5nRW4iIENvbnRlbnQ9'
        'IkVOIiBCYWNrZ3JvdW5kPSIjMjUyODJlIiBCb3JkZXJCcnVzaD0iIzNhM2Q0NSIgRm9yZWdyb3VuZD0iI2IwYjNiOCIgUGFk'
        'ZGluZz0iOCw0IiBNYXJnaW49IjAsMCw0LDAiIEZvbnRTaXplPSIxMSIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24g'
        'TmFtZT0iYnRuTGFuZ0NzIiBDb250ZW50PSJDWiIgQmFja2dyb3VuZD0iIzI1MjgyZSIgQm9yZGVyQnJ1c2g9IiMzYTNkNDUi'
        'IEZvcmVncm91bmQ9IiNiMGIzYjgiIFBhZGRpbmc9IjgsNCIgRm9udFNpemU9IjExIi8+CiAgICAgICAgICAgICAgICA8L1N0'
        'YWNrUGFuZWw+CgogICAgICAgICAgICAgICAgPCEtLSBMZWZ0IEluZm86IENvbXB1dGVyIEluZm9ybWF0aW9uICYgU3BlY3Mg'
        'LS0+CiAgICAgICAgICAgICAgICA8U3RhY2tQYW5lbCBPcmllbnRhdGlvbj0iVmVydGljYWwiPgogICAgICAgICAgICAgICAg'
        'ICAgIDxTdGFja1BhbmVsIE9yaWVudGF0aW9uPSJIb3Jpem9udGFsIj4KICAgICAgICAgICAgICAgICAgICAgICAgPFRleHRC'
        'bG9jayBOYW1lPSJ0eHRIZWFkZXJUaXRsZSIgVGV4dD0i0JTQsNC90L3Ri9C1INC+INC60L7QvNC/0YzRjtGC0LXRgNC1IiBG'
        'b250U2l6ZT0iMTQiIEZvbnRXZWlnaHQ9IkJvbGQiIEZvcmVncm91bmQ9IiMwMGI0ZDgiLz4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgPEJvcmRlciBCYWNrZ3JvdW5kPSIjMTY2NTM0IiBDb3JuZXJSYWRpdXM9IjMiIFBhZGRpbmc9IjYsMSIgTWFyZ2lu'
        'PSI4LDAsMCwwIiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIj4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxUZXh0'
        'QmxvY2sgVGV4dD0iQURNSU4iIEZvbnRTaXplPSI5IiBGb250V2VpZ2h0PSJCb2xkIiBGb3JlZ3JvdW5kPSIjODZlZmFjIi8+'
        'CiAgICAgICAgICAgICAgICAgICAgICAgIDwvQm9yZGVyPgogICAgICAgICAgICAgICAgICAgICAgICA8Qm9yZGVyIEJhY2tn'
        'cm91bmQ9IiMwZjc2NmUiIENvcm5lclJhZGl1cz0iMyIgUGFkZGluZz0iNiwxIiBNYXJnaW49IjYsMCwwLDAiIFZlcnRpY2Fs'
        'QWxpZ25tZW50PSJDZW50ZXIiIFRvb2xUaXA9ItCR0LXRgdC/0LvQsNGC0L3QsNGPINC/0L7QttC40LfQvdC10L3QvdCw0Y8g'
        '0LvQuNGG0LXQvdC30LjRjyAoUGVyc29uYWwgJmFtcDsgQnVzaW5lc3MgRnJlZXdhcmUpIj4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgIDxUZXh0QmxvY2sgVGV4dD0iRlJFRVdBUkUiIEZvbnRTaXplPSI5IiBGb250V2VpZ2h0PSJCb2xkIiBGb3Jl'
        'Z3JvdW5kPSIjNWVlYWQ0Ii8+CiAgICAgICAgICAgICAgICAgICAgICAgIDwvQm9yZGVyPgogICAgICAgICAgICAgICAgICAg'
        'IDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgICAgICA8VGV4dEJsb2NrIE5hbWU9InR4dEhvc3RJbmZvIiBUZXh0PSJI'
        'b3N0OiBsb2NhbCB8INCj0YHRgtGA0L7QudGB0YLQstC+OiBQQyB8IFdpbmRvd3M6IDEwIFBybyB8IElQOiAxMjcuMC4wLjEi'
        'IEZvbnRTaXplPSIxMSIgRm9yZWdyb3VuZD0iI2NiZDVlMSIgTWFyZ2luPSIwLDMsMCwwIi8+CiAgICAgICAgICAgICAgICAg'
        'ICAgPFRleHRCbG9jayBOYW1lPSJ0eHRIZWFkZXJTdWIiIFRleHQ9IkdJTi1XaW4tT3B0aW1pemVyIHYwNjkgW1ZsYWRpTUlS'
        'ICsgQUldIiBGb250U2l6ZT0iMTAiIEZvcmVncm91bmQ9IiM2NDc0OGIiIE1hcmdpbj0iMCwxLDAsMCIvPgogICAgICAgICAg'
        'ICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICA8L0RvY2tQYW5lbD4KICAgICAgICA8L0JvcmRlcj4KCiAgICAgICAg'
        'PCEtLSBQcmVzZXRzIEJhciAtLT4KICAgICAgICA8Qm9yZGVyIEdyaWQuUm93PSIxIiBCYWNrZ3JvdW5kPSIjMWUyMDI2IiBD'
        'b3JuZXJSYWRpdXM9IjQiIFBhZGRpbmc9IjEwLDYiIE1hcmdpbj0iMCwwLDAsOCIgQm9yZGVyQnJ1c2g9IiMyNTI4MmUiIEJv'
        'cmRlclRoaWNrbmVzcz0iMSI+CiAgICAgICAgICAgIDxEb2NrUGFuZWwgTGFzdENoaWxkRmlsbD0iVHJ1ZSI+CiAgICAgICAg'
        'ICAgICAgICA8VGV4dEJsb2NrIE5hbWU9InR4dFByZXNldHMiIFRleHQ9IlByZXNldHM6IiBWZXJ0aWNhbEFsaWdubWVudD0i'
        'Q2VudGVyIiBGb250V2VpZ2h0PSJCb2xkIiBGb3JlZ3JvdW5kPSIjYjViYWMxIiBNYXJnaW49IjAsMCwxMCwwIi8+CiAgICAg'
        'ICAgICAgICAgICA8U3RhY2tQYW5lbCBPcmllbnRhdGlvbj0iSG9yaXpvbnRhbCI+CiAgICAgICAgICAgICAgICAgICAgPEJ1'
        'dHRvbiBOYW1lPSJidG5QcmVzZXRGYXN0IiBDb250ZW50PSLimqEg0JHRi9GB0YLRgNCw0Y8g0L7Rh9C40YHRgtC60LAgKNCf'
        '0L4g0YPQvNC+0LvRh9Cw0L3QuNGOKSIgTWFyZ2luPSIwLDAsNiwwIiBQYWRkaW5nPSIxMCw0IiBCYWNrZ3JvdW5kPSIjMGM0'
        'YTZlIiBCb3JkZXJCcnVzaD0iIzAwYjRkOCIgRm9yZWdyb3VuZD0iIzdkZDNmYyIgRm9udFdlaWdodD0iQm9sZCIvPgogICAg'
        'ICAgICAgICAgICAgICAgIDxCdXR0b24gTmFtZT0iYnRuU2VsZWN0QWxsIiBDb250ZW50PSLinJMg0JLRi9Cx0YDQsNGC0Ywg'
        '0LLRgdC1ICjQnNCw0LrRgS4g0L7Rh9C40YHRgtC60LApIiBNYXJnaW49IjAsMCw2LDAiIFBhZGRpbmc9IjEwLDQiIEJhY2tn'
        'cm91bmQ9IiMxNDUzMmQiIEJvcmRlckJydXNoPSIjMjJjNTVlIiBGb3JlZ3JvdW5kPSIjODZlZmFjIiBGb250V2VpZ2h0PSJT'
        'ZW1pQm9sZCIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24gTmFtZT0iYnRuRGVzZWxlY3RBbGwiIENvbnRlbnQ9IuKc'
        'lyBEZXNlbGVjdCBBbGwiIE1hcmdpbj0iMCwwLDYsMCIgUGFkZGluZz0iMTAsNCIvPgogICAgICAgICAgICAgICAgICAgIDxC'
        'dXR0b24gTmFtZT0iYnRuUHJlc2V0T2ZmaWNlIiBDb250ZW50PSLwn4+iIE9mZmljZSAoS2VlcCBPbmVEcml2ZSkiIE1hcmdp'
        'bj0iMCwwLDYsMCIgUGFkZGluZz0iMTAsNCIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24gTmFtZT0iYnRuUHJlc2V0'
        'R2FtaW5nIiBDb250ZW50PSLimqEgR2FtaW5nIChLZWVwIFhib3gpIiBNYXJnaW49IjAsMCw2LDAiIFBhZGRpbmc9IjEwLDQi'
        'Lz4KICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgPC9Eb2NrUGFuZWw+CiAgICAgICAgPC9Cb3Jk'
        'ZXI+CgogICAgICAgIDwhLS0gUXVpY2sgU3lzdGVtIFNldHVwIEJhciAoRnJlc2ggV2luZG93cyAvIElkZW50aXR5ICYgUmVn'
        'aW9uKSAtLT4KICAgICAgICA8Qm9yZGVyIEdyaWQuUm93PSIyIiBOYW1lPSJicmRRdWlja1NldHVwIiBCYWNrZ3JvdW5kPSIj'
        'MTcxYTIxIiBDb3JuZXJSYWRpdXM9IjUiIFBhZGRpbmc9IjEwLDciIE1hcmdpbj0iMCwwLDAsOCIgQm9yZGVyQnJ1c2g9IiMw'
        'MDc3YjYiIEJvcmRlclRoaWNrbmVzcz0iMSI+CiAgICAgICAgICAgIDxTdGFja1BhbmVsIE9yaWVudGF0aW9uPSJWZXJ0aWNh'
        'bCI+CiAgICAgICAgICAgICAgICA8V3JhcFBhbmVsIE9yaWVudGF0aW9uPSJIb3Jpem9udGFsIiBNYXJnaW49IjAsMCwwLDUi'
        'PgogICAgICAgICAgICAgICAgICAgIDxUZXh0QmxvY2sgTmFtZT0ibGJsUXVpY2tTZXR1cFRpdGxlIiBUZXh0PSLimqEg0JHR'
        'i9GB0YLRgNCw0Y8g0L3QsNGB0YLRgNC+0LnQutCwINCf0Jo6IiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBGb250V2Vp'
        'Z2h0PSJCb2xkIiBGb3JlZ3JvdW5kPSIjMDBiNGQ4IiBNYXJnaW49IjAsMCwxMCwwIi8+CiAgICAgICAgICAgICAgICAgICAg'
        'PFRleHRCbG9jayBOYW1lPSJsYmxIb3N0bmFtZSIgVGV4dD0i0JjQvNGPINCf0JogKNCyINGB0LXRgtC4KToiIFZlcnRpY2Fs'
        'QWxpZ25tZW50PSJDZW50ZXIiIEZvcmVncm91bmQ9IiNjYmQ1ZTEiIE1hcmdpbj0iMCwwLDUsMCIgRm9udFNpemU9IjExLjUi'
        'Lz4KICAgICAgICAgICAgICAgICAgICA8VGV4dEJveCBOYW1lPSJ0eHRTZXR1cEhvc3RuYW1lIiBXaWR0aD0iMTM1IiBNYXhM'
        'ZW5ndGg9IjE1IiBCYWNrZ3JvdW5kPSIjMTMxNTE4IiBGb3JlZ3JvdW5kPSIjZjhmYWZjIiBDYXJldEJydXNoPSIjMDBiNGQ4'
        'IiBCb3JkZXJCcnVzaD0iIzNhM2Q0NSIgQm9yZGVyVGhpY2tuZXNzPSIxIiBQYWRkaW5nPSI2LDMiIE1hcmdpbj0iMCwwLDEw'
        'LDAiIEZvbnRTaXplPSIxMS41IiBUb29sVGlwPSJOZXRCSU9TLdC40LzRjyDQutC+0LzQv9GM0Y7RgtC10YDQsCDQsiDRgdC1'
        '0YLQuCAo0LTQviAxNSDRgdC40LzQstC+0LvQvtCyLCDQu9Cw0YLQuNC90LjRhtCwL9GG0LjRhNGA0Ysv0LTQtdGE0LjRgSku'
        'INCf0L4g0YPQvNC+0LvRh9Cw0L3QuNGOIOKAlCDRgtC10LrRg9GJ0LXQtSDQuNC80Y8uIi8+CiAgICAgICAgICAgICAgICAg'
        'ICAgPFRleHRCbG9jayBOYW1lPSJsYmxEZXNjcmlwdGlvbiIgVGV4dD0i0J7Qv9C40YHQsNC90LjQtSDQn9CaOiIgVmVydGlj'
        'YWxBbGlnbm1lbnQ9IkNlbnRlciIgRm9yZWdyb3VuZD0iI2NiZDVlMSIgTWFyZ2luPSIwLDAsNSwwIiBGb250U2l6ZT0iMTEu'
        'NSIvPgogICAgICAgICAgICAgICAgICAgIDxUZXh0Qm94IE5hbWU9InR4dFNldHVwRGVzY3JpcHRpb24iIFdpZHRoPSIxOTAi'
        'IEJhY2tncm91bmQ9IiMxMzE1MTgiIEZvcmVncm91bmQ9IiNmOGZhZmMiIENhcmV0QnJ1c2g9IiMwMGI0ZDgiIEJvcmRlckJy'
        'dXNoPSIjM2EzZDQ1IiBCb3JkZXJUaGlja25lc3M9IjEiIFBhZGRpbmc9IjYsMyIgTWFyZ2luPSIwLDAsMTIsMCIgRm9udFNp'
        'emU9IjExLjUiIFRvb2xUaXA9ItCe0L/QuNGB0LDQvdC40LUg0LrQvtC80L/RjNGO0YLQtdGA0LAg0LIg0YHQtdGC0LggKHNy'
        'dmNvbW1lbnQpLiDQn9C+INGD0LzQvtC70YfQsNC90LjRjiDigJQg0YLQtdC60YPRidC10LUg0L7Qv9C40YHQsNC90LjQtS4i'
        'Lz4KICAgICAgICAgICAgICAgICAgICA8VGV4dEJsb2NrIE5hbWU9ImxibERucyIgVGV4dD0iRE5TOiIgVmVydGljYWxBbGln'
        'bm1lbnQ9IkNlbnRlciIgRm9yZWdyb3VuZD0iI2NiZDVlMSIgTWFyZ2luPSIwLDAsNSwwIiBGb250U2l6ZT0iMTEuNSIvPgog'
        'ICAgICAgICAgICAgICAgICAgIDxDb21ib0JveCBOYW1lPSJjbWJTZXR1cERucyIgV2lkdGg9IjIxMCIgQmFja2dyb3VuZD0i'
        'IzI1MjgyZSIgRm9yZWdyb3VuZD0iIzExMTgyNyIgQm9yZGVyQnJ1c2g9IiMzYTNkNDUiIFBhZGRpbmc9IjUsMyIgTWFyZ2lu'
        'PSIwLDAsNiwwIiBGb250U2l6ZT0iMTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxUZXh0Qm94IE5hbWU9InR4dFNldHVw'
        'Q3VzdG9tRG5zIiBXaWR0aD0iMTIwIiBWaXNpYmlsaXR5PSJDb2xsYXBzZWQiIEJhY2tncm91bmQ9IiMxMzE1MTgiIEZvcmVn'
        'cm91bmQ9IiNmOGZhZmMiIENhcmV0QnJ1c2g9IiMwMGI0ZDgiIEJvcmRlckJydXNoPSIjM2EzZDQ1IiBCb3JkZXJUaGlja25l'
        'c3M9IjEiIFBhZGRpbmc9IjYsMyIgTWFyZ2luPSIwLDAsMTIsMCIgRm9udFNpemU9IjExLjUiIFRvb2xUaXA9ItCS0LLQtdC0'
        '0LjRgtC1IEROUyDRh9C10YDQtdC3INC30LDQv9GP0YLRg9GOLCDQvdCw0L/RgNC40LzQtdGAOiAxLjEuMS4xLCA4LjguOC44'
        'Ii8+CiAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa1NldHVwTmV0UHJpdmF0ZSIgQ29udGVudD0i0KHQ'
        'tdGC0YwgUHJpdmF0ZSArIFNNQiIgSXNDaGVja2VkPSJUcnVlIiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBNYXJnaW49'
        'IjAsMCwxMiwwIiBGb3JlZ3JvdW5kPSIjZTJlOGYwIiBGb250U2l6ZT0iMTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxD'
        'aGVja0JveCBOYW1lPSJjaGtTZXR1cFJkcCIgQ29udGVudD0i0JLQutC7LiBSRFAgKDMzODkpIiBJc0NoZWNrZWQ9IkZhbHNl'
        'IiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBNYXJnaW49IjAsMCwwLDAiIEZvcmVncm91bmQ9IiNlMmU4ZjAiIEZvbnRT'
        'aXplPSIxMS41Ii8+CiAgICAgICAgICAgICAgICA8L1dyYXBQYW5lbD4KICAgICAgICAgICAgICAgIDxXcmFwUGFuZWwgT3Jp'
        'ZW50YXRpb249Ikhvcml6b250YWwiPgogICAgICAgICAgICAgICAgICAgIDxUZXh0QmxvY2sgTmFtZT0ibGJsVGltZVpvbmUi'
        'IFRleHQ9ItCn0LDRgdC+0LLQvtC5INC/0L7Rj9GBOiIgVmVydGljYWxBbGlnbm1lbnQ9IkNlbnRlciIgRm9yZWdyb3VuZD0i'
        'I2NiZDVlMSIgTWFyZ2luPSIwLDAsNSwwIiBGb250U2l6ZT0iMTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxDb21ib0Jv'
        'eCBOYW1lPSJjbWJTZXR1cFRpbWVab25lIiBXaWR0aD0iMTk1IiBCYWNrZ3JvdW5kPSIjMjUyODJlIiBGb3JlZ3JvdW5kPSIj'
        'MTExODI3IiBCb3JkZXJCcnVzaD0iIzNhM2Q0NSIgUGFkZGluZz0iNSwzIiBNYXJnaW49IjAsMCwxMCwwIiBGb250U2l6ZT0i'
        'MTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxUZXh0QmxvY2sgTmFtZT0ibGJsUmVnaW9uIiBUZXh0PSLQoNC10LPQuNC+'
        '0L06IiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBGb3JlZ3JvdW5kPSIjY2JkNWUxIiBNYXJnaW49IjAsMCw1LDAiIEZv'
        'bnRTaXplPSIxMS41Ii8+CiAgICAgICAgICAgICAgICAgICAgPENvbWJvQm94IE5hbWU9ImNtYlNldHVwUmVnaW9uIiBXaWR0'
        'aD0iMTIwIiBCYWNrZ3JvdW5kPSIjMjUyODJlIiBGb3JlZ3JvdW5kPSIjMTExODI3IiBCb3JkZXJCcnVzaD0iIzNhM2Q0NSIg'
        'UGFkZGluZz0iNSwzIiBNYXJnaW49IjAsMCwxMCwwIiBGb250U2l6ZT0iMTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxU'
        'ZXh0QmxvY2sgTmFtZT0ibGJsTG9jYWxlIiBUZXh0PSLQpNC+0YDQvNCw0YLRizoiIFZlcnRpY2FsQWxpZ25tZW50PSJDZW50'
        'ZXIiIEZvcmVncm91bmQ9IiNjYmQ1ZTEiIE1hcmdpbj0iMCwwLDUsMCIgRm9udFNpemU9IjExLjUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICA8Q29tYm9Cb3ggTmFtZT0iY21iU2V0dXBMb2NhbGUiIFdpZHRoPSIxNDAiIEJhY2tncm91bmQ9IiMyNTI4MmUi'
        'IEZvcmVncm91bmQ9IiMxMTE4MjciIEJvcmRlckJydXNoPSIjM2EzZDQ1IiBQYWRkaW5nPSI1LDMiIE1hcmdpbj0iMCwwLDEw'
        'LDAiIEZvbnRTaXplPSIxMS41Ii8+CiAgICAgICAgICAgICAgICAgICAgPFRleHRCbG9jayBOYW1lPSJsYmxLZXlib2FyZHMi'
        'IFRleHQ9ItCa0LvQsNCy0LjQsNGC0YPRgNGLOiIgVmVydGljYWxBbGlnbm1lbnQ9IkNlbnRlciIgRm9yZWdyb3VuZD0iI2Ni'
        'ZDVlMSIgTWFyZ2luPSIwLDAsNSwwIiBGb250U2l6ZT0iMTEuNSIvPgogICAgICAgICAgICAgICAgICAgIDxDb21ib0JveCBO'
        'YW1lPSJjbWJTZXR1cEtleWJvYXJkcyIgV2lkdGg9IjE1NSIgQmFja2dyb3VuZD0iIzI1MjgyZSIgRm9yZWdyb3VuZD0iIzEx'
        'MTgyNyIgQm9yZGVyQnJ1c2g9IiMzYTNkNDUiIFBhZGRpbmc9IjUsMyIgTWFyZ2luPSIwLDAsMTAsMCIgRm9udFNpemU9IjEx'
        'LjUiLz4KICAgICAgICAgICAgICAgICAgICA8VGV4dEJsb2NrIE5hbWU9ImxibEZvbnQiIFRleHQ9ItCo0YDQuNGE0YI6IiBW'
        'ZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBGb3JlZ3JvdW5kPSIjY2JkNWUxIiBNYXJnaW49IjAsMCw1LDAiIEZvbnRTaXpl'
        'PSIxMS41Ii8+CiAgICAgICAgICAgICAgICAgICAgPENvbWJvQm94IE5hbWU9ImNtYlNldHVwRm9udCIgV2lkdGg9IjE1NSIg'
        'QmFja2dyb3VuZD0iIzI1MjgyZSIgRm9yZWdyb3VuZD0iIzExMTgyNyIgQm9yZGVyQnJ1c2g9IiMzYTNkNDUiIFBhZGRpbmc9'
        'IjUsMyIgTWFyZ2luPSIwLDAsNiwwIiBGb250U2l6ZT0iMTEuNSIgVG9vbFRpcD0i0KHRgtC40LvRjCDRgdC40YHRgtC10LzQ'
        'vdC+0LPQviDRiNGA0LjRhNGC0LAiLz4NCiAgICAgICAgICAgICAgICAgICAgPENvbWJvQm94IE5hbWU9ImNtYlNldHVwRm9u'
        'dFNpemUiIFdpZHRoPSI4MCIgQmFja2dyb3VuZD0iIzI1MjgyZSIgRm9yZWdyb3VuZD0iIzExMTgyNyIgQm9yZGVyQnJ1c2g9'
        'IiMzYTNkNDUiIFBhZGRpbmc9IjUsMyIgTWFyZ2luPSIwLDAsMTAsMCIgRm9udFNpemU9IjExLjUiIFRvb2xUaXA9ItCg0LDQ'
        't9C80LXRgCDRiNGA0LjRhNGC0LAgKDEw4oCTMTUgcHQpIi8+CiAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9'
        'ImNoa1NldHVwTnRwU3luYyIgQ29udGVudD0i0KHQuNC90YXRgC4g0LLRgNC10LzRjyAoTlRQKSIgSXNDaGVja2VkPSJUcnVl'
        'IiBWZXJ0aWNhbEFsaWdubWVudD0iQ2VudGVyIiBGb3JlZ3JvdW5kPSIjZTJlOGYwIiBGb250U2l6ZT0iMTEuNSIvPgogICAg'
        'ICAgICAgICAgICAgPC9XcmFwUGFuZWw+CiAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICA8L0JvcmRlcj4KCiAg'
        'ICAgICAgPCEtLSBNYWluIFNjcm9sbGFibGUgT3B0aW9ucyBHcmlkIC0tPgogICAgICAgIDxTY3JvbGxWaWV3ZXIgR3JpZC5S'
        'b3c9IjMiIFZlcnRpY2FsU2Nyb2xsQmFyVmlzaWJpbGl0eT0iQXV0byIgSG9yaXpvbnRhbFNjcm9sbEJhclZpc2liaWxpdHk9'
        'IkRpc2FibGVkIiBNYXJnaW49IjAsMCwwLDgiPgogICAgICAgICAgICA8R3JpZD4KICAgICAgICAgICAgICAgIDxHcmlkLkNv'
        'bHVtbkRlZmluaXRpb25zPgogICAgICAgICAgICAgICAgICAgIDxDb2x1bW5EZWZpbml0aW9uIFdpZHRoPSIqIi8+CiAgICAg'
        'ICAgICAgICAgICAgICAgPENvbHVtbkRlZmluaXRpb24gV2lkdGg9IioiLz4KICAgICAgICAgICAgICAgICAgICA8Q29sdW1u'
        'RGVmaW5pdGlvbiBXaWR0aD0iKiIvPgogICAgICAgICAgICAgICAgPC9HcmlkLkNvbHVtbkRlZmluaXRpb25zPgoKICAgICAg'
        'ICAgICAgICAgIDwhLS0gQ09MVU1OIDEgLS0+CiAgICAgICAgICAgICAgICA8U3RhY2tQYW5lbCBHcmlkLkNvbHVtbj0iMCIg'
        'TWFyZ2luPSIwLDAsNiwwIj4KICAgICAgICAgICAgICAgICAgICA8IS0tIEdyb3VwOiBQcml2YWN5ICYgVGVsZW1ldHJ5IC0t'
        'PgogICAgICAgICAgICAgICAgICAgIDxHcm91cEJveCBOYW1lPSJncnBQcml2YWN5IiBIZWFkZXI9IlByaXZhY3kgJmFtcDsg'
        'VGVsZW1ldHJ5Ij4KICAgICAgICAgICAgICAgICAgICAgICAgPFN0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX2RpYWd0cmFjayIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX2Rtd2FwcHVzaCIgSXNDaGVja2VkPSJUcnVlIi8+'
        'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX3dlciIgSXNDaGVja2VkPSJU'
        'cnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX2FsbG93X3RlbGVt'
        'IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdGVs'
        'ZW1fYWRfaWQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9'
        'ImNoa190ZWxlbV9pbmtpbmciIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNr'
        'Qm94IE5hbWU9ImNoa190ZWxlbV9hY3Rpdml0eSIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX2xvY2F0aW9uIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdGVsZW1fZmVlZGJhY2siIElzQ2hlY2tlZD0iVHJ1ZSIvPgog'
        'ICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa190ZWxlbV90YXNrcyIgSXNDaGVja2VkPSJU'
        'cnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3RlbGVtX2NvcnRhbmEiIElz'
        'Q2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19uZXRfd2lm'
        'aV9wcml2YWN5IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAg'
        'ICAgICAgICAgICAgICAgIDwvR3JvdXBCb3g+CgogICAgICAgICAgICAgICAgICAgIDwhLS0gR3JvdXA6IFNlY3VyaXR5ICYg'
        'VUFDIC0tPgogICAgICAgICAgICAgICAgICAgIDxHcm91cEJveCBOYW1lPSJncnBTZWN1cml0eSIgSGVhZGVyPSJTZWN1cml0'
        'eSAmYW1wOyBVQUMgVHdlYWtzIj4KICAgICAgICAgICAgICAgICAgICAgICAgPFN0YWNrUGFuZWw+CiAgICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3NlY191YWNfcXVpZXQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19zZWNfYWRtaW5fYXBwcm92YWwiIElzQ2hlY2tl'
        'ZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19zZWNfc21hcnRzY3Jl'
        'ZW4iIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19z'
        'ZWNfb3Blbl9maWxlX3dhcm5pbmciIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENo'
        'ZWNrQm94IE5hbWU9ImNoa19zZWNfZGVmZW5kZXJfZXhjbHVzaW9ucyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAg'
        'ICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgICAgICA8L0dyb3VwQm94PgoKICAgICAgICAgICAg'
        'ICAgICAgICA8IS0tIEdyb3VwOiBDbG91ZCAmIENvbnN1bWVyIC0tPgogICAgICAgICAgICAgICAgICAgIDxHcm91cEJveCBO'
        'YW1lPSJncnBDbG91ZCIgSGVhZGVyPSJDbG91ZCAmYW1wOyBDb25zdW1lciBGZWF0dXJlcyI+CiAgICAgICAgICAgICAgICAg'
        'ICAgICAgIDxTdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19jbG91'
        'ZF9vbmVkcml2ZSIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFt'
        'ZT0iY2hrX2Nsb3VkX3NldHRpbmdzX3N5bmMiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgPENoZWNrQm94IE5hbWU9ImNoa19jbG91ZF9iaW5nX3NlYXJjaCIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2Nsb3VkX3Nwb3RsaWdodCIgSXNDaGVja2VkPSJUcnVlIi8+'
        'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2Nsb3VkX2NvbnN1bWVyX2ZlYXR1cmVz'
        'IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICAg'
        'ICAgICAgIDwvR3JvdXBCb3g+CgogICAgICAgICAgICAgICAgICAgIDwhLS0gR3JvdXA6IE1pY3Jvc29mdCBFZGdlIC0tPgog'
        'ICAgICAgICAgICAgICAgICAgIDxHcm91cEJveCBOYW1lPSJncnBFZGdlIiBIZWFkZXI9Ik1pY3Jvc29mdCBFZGdlIE9wdGlt'
        'aXphdGlvbiI+CiAgICAgICAgICAgICAgICAgICAgICAgIDxTdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgPENoZWNrQm94IE5hbWU9ImNoa19lZGdlX2JhY2tncm91bmQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19lZGdlX3N0YXJ0dXBfYm9vc3QiIElzQ2hlY2tlZD0iVHJ1ZSIv'
        'PgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19lZGdlX3RlbGVtZXRyeSIgSXNDaGVj'
        'a2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2VkZ2Vfc2lkZWJh'
        'ciIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2Vk'
        'Z2VfcHJlbGF1bmNoIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBO'
        'YW1lPSJjaGtfZWRnZV9maXJzdF9ydW4iIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'PENoZWNrQm94IE5hbWU9ImNoa19lZGdlX3VucGluIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfYnJvd3Nlcl91cGRhdGVycyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgICAgICA8L0dyb3VwQm94PgogICAgICAgICAg'
        'ICAgICAgPC9TdGFja1BhbmVsPgoKICAgICAgICAgICAgICAgIDwhLS0gQ09MVU1OIDIgLS0+CiAgICAgICAgICAgICAgICA8'
        'U3RhY2tQYW5lbCBHcmlkLkNvbHVtbj0iMSIgTWFyZ2luPSIzLDAsMywwIj4KICAgICAgICAgICAgICAgICAgICA8IS0tIEdy'
        'b3VwOiBFeHBsb3JlciwgRGVza3RvcCAmIFRhc2tiYXIgLS0+CiAgICAgICAgICAgICAgICAgICAgPEdyb3VwQm94IE5hbWU9'
        'ImdycFVJIiBIZWFkZXI9IkV4cGxvcmVyLCBEZXNrdG9wICZhbXA7IFRhc2tiYXIiPgogICAgICAgICAgICAgICAgICAgICAg'
        'ICA8U3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDwhLS0gSGlnaGxpZ2h0ZWQgaW4gWWVsbG93OiBT'
        'aGVsbCBGb2xkZXJzIFJlbG9jYXRpb24gdG8gRDpcIChPRkYgYnkgZGVmYXVsdCkgLS0+CiAgICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICA8Qm9yZGVyIEJhY2tncm91bmQ9IiMyMzFmMDgiIEJvcmRlckJydXNoPSIjZWFiMzA4IiBCb3JkZXJUaGlja25l'
        'c3M9IjEiIENvcm5lclJhZGl1cz0iNCIgUGFkZGluZz0iNiw0IiBNYXJnaW49IjAsMCwwLDYiPgogICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDxTdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tC'
        'b3ggTmFtZT0iY2hrX3JlbG9jX2RvY3VtZW50cyIgSXNDaGVja2VkPSJGYWxzZSIgRm9yZWdyb3VuZD0iI2ZhY2MxNSIgRm9u'
        'dFdlaWdodD0iQm9sZCIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hr'
        'X3JlbG9jX2Rlc2t0b3AiIElzQ2hlY2tlZD0iRmFsc2UiIEZvcmVncm91bmQ9IiNmYWNjMTUiIEZvbnRXZWlnaHQ9IkJvbGQi'
        'Lz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICA8L1N0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICA8L0JvcmRlcj4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfd2lkZ2V0'
        'cyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3Vp'
        'X3RlYW1zX2NoYXQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5h'
        'bWU9ImNoa191aV9jb3BpbG90IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVj'
        'a0JveCBOYW1lPSJjaGtfdWlfcmVjYWxsIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'IDxDaGVja0JveCBOYW1lPSJjaGtfdWlfc3RhcnRfYWRzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfZXhwbG9yZXJfYWRzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfd2VsY29tZV9zY3JlZW4iIElzQ2hlY2tlZD0i'
        'VHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa191aV9sb2Nrc2NyZWVuX2Ns'
        'ZWFuIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtf'
        'dWlfY29sb3JfYWNjZW50X3RoZW1lIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxD'
        'aGVja0JveCBOYW1lPSJjaGtfdWlfdGV4dF9zY2FsZV8xMTAiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa191aV90ZXJtaW5hbF9ub19wYXN0ZV93YXJuIiBJc0NoZWNrZWQ9IlRy'
        'dWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfc291bmRfdmlzdGEiIElz'
        'Q2hlY2tlZD0iRmFsc2UiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfbW91'
        'c2VfaW52ZXJ0ZWRfbGFyZ2UiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNr'
        'Qm94IE5hbWU9ImNoa191aV9jbGFzc2ljX2NvbnRleHQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa191aV9oaWRlX3NlYXJjaCIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3VpX2hpZGVfdGFza3ZpZXciIElzQ2hlY2tlZD0iVHJ1'
        'ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa191aV9zaG93X2FsbF90cmF5X2lj'
        'b25zIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtf'
        'dWlfbmV2ZXJfY29tYmluZV90YXNrYmFyIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'IDxDaGVja0JveCBOYW1lPSJjaGtfdWlfc2hvd190aGlzX3BjIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdWlfY2xvY2tfMjRoX3NlY29uZHMiIElzQ2hlY2tlZD0iVHJ1ZSIv'
        'PgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa191aV9yZWdpb25fdGltZV9jemVjaCIg'
        'SXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3VpX2xh'
        'bmdfa2V5Ym9hcmRzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBO'
        'YW1lPSJjaGtfdWlfcmVnaW9uYWxfZGF0ZV9mb3JtYXQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa190Yl9zbWFsbF9pY29ucyIgSXNDaGVja2VkPSJGYWxzZSIvPgogICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa190Yl9sb2NrIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdGJfaGlkZV9hY3Rpb25fY2VudGVyIiBJc0No'
        'ZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfdGJfaGlkZV9w'
        'ZW9wbGUiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNo'
        'a19leHBfb3Blbl90aGlzX3BjIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVj'
        'a0JveCBOYW1lPSJjaGtfdWlfZm9sZGVyX3ZpZXdfbGlzdF9zb3J0X3R5cGUiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19leHBfaGlkZV91c2VyX2ZvbGRlcnMiIElzQ2hlY2tl'
        'ZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19leHBfbm9fc2hvcnRj'
        'dXRfc3VmZml4IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1l'
        'PSJjaGtfZXhwX2hpZGVfcXVpY2tfYWNjZXNzX3JlY2VudCIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2V4cF9zaG93X2Z1bGxfcGF0aCIgSXNDaGVja2VkPSJUcnVlIi8+CiAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2V4cF9zZXBhcmF0ZV9wcm9jZXNzIiBJc0No'
        'ZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfZXhwX2hpZGVf'
        'bmF2X2xpYnJhcmllcyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3gg'
        'TmFtZT0iY2hrX2Rlc2t0b3Bfc2hvd191c2VyX2ZvbGRlciIgSXNDaGVja2VkPSJGYWxzZSIvPgogICAgICAgICAgICAgICAg'
        'ICAgICAgICA8L1N0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgPC9Hcm91cEJveD4KCiAgICAgICAgICAgICAgICAg'
        'ICAgPCEtLSBHcm91cDogQ29udGV4dCBNZW51IENsZWFudXAgLS0+CiAgICAgICAgICAgICAgICAgICAgPEdyb3VwQm94IE5h'
        'bWU9ImdycENvbnRleHRNZW51IiBIZWFkZXI9IkNvbnRleHQgTWVudSBDbGVhbnVwIChSaWdodC1DbGljaykiPgogICAgICAg'
        'ICAgICAgICAgICAgICAgICA8U3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1l'
        'PSJjaGtfY3R4X2NsZWFudXBfYmxvYXQiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'PENoZWNrQm94IE5hbWU9ImNoa19jdHhfaW50ZWxfZ3JhcGhpY3MiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19jdHhfd2lucmFyX2VtYWlsIiBJc0NoZWNrZWQ9IlRydWUiLz4K'
        'ICAgICAgICAgICAgICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgIDwvR3JvdXBCb3g+CiAg'
        'ICAgICAgICAgICAgICA8L1N0YWNrUGFuZWw+CgogICAgICAgICAgICAgICAgPCEtLSBDT0xVTU4gMyAtLT4KICAgICAgICAg'
        'ICAgICAgIDxTdGFja1BhbmVsIEdyaWQuQ29sdW1uPSIyIiBNYXJnaW49IjYsMCwwLDAiPgogICAgICAgICAgICAgICAgICAg'
        'IDwhLS0gR3JvdXA6IFdpbmRvd3MgVXBkYXRlICYgU3lzdGVtIERpYWdub3N0aWNzIC0tPgogICAgICAgICAgICAgICAgICAg'
        'IDxHcm91cEJveCBOYW1lPSJncnBXaW5VcGRhdGUiIEhlYWRlcj0iV2luZG93cyBVcGRhdGUsIEJTT0QgJmFtcDsgU3lzdGVt'
        'Ij4KICAgICAgICAgICAgICAgICAgICAgICAgPFN0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hl'
        'Y2tCb3ggTmFtZT0iY2hrX3d1X2Rpc2FibGVfYXV0b191cGRhdGVzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfd3VfZXhjbHVkZV9kcml2ZXJzIiBJc0NoZWNrZWQ9IlRydWUi'
        'Lz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfd3VfZXhjbHVkZV9tc3J0IiBJc0No'
        'ZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfd3VfbGljZW5z'
        'ZV9jaGVja3MiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9'
        'ImNoa19zeXNfYnNvZF9ub19hdXRvcmVib290IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3lzX3NtYWxsX21pbmlkdW1wIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3lzX2Zhc3Rfc3RhcnR1cF9vZmYiIElzQ2hlY2tlZD0i'
        'VHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19zeXNfZGlzYWJsZV9yZW1v'
        'dGVfYXNzaXN0IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1l'
        'PSJjaGtfc3lzX2VuYWJsZV9waG90b192aWV3ZXIiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19zeXNfbm90ZXBhZF90d2Vha3MiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAg'
        'ICAgICAgICAgICAgICAgICA8L1N0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgPC9Hcm91cEJveD4KCiAgICAgICAg'
        'ICAgICAgICAgICAgPCEtLSBHcm91cDogQXBwcyAmIEJsb2F0d2FyZSAtLT4KICAgICAgICAgICAgICAgICAgICA8R3JvdXBC'
        'b3ggTmFtZT0iZ3JwQXBwcyIgSGVhZGVyPSJBcHAgRGVibG9hdGVyICZhbXA7IFByb3Zpc2lvbmVkIFBhY2thZ2VzIj4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgPFN0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3gg'
        'TmFtZT0iY2hrX2FwcF94Ym94IiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVj'
        'a0JveCBOYW1lPSJjaGtfYXBwX2dhbWViYXJfZGlzYWJsZSIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2FwcF9nYW1lcyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2FwcF9uZXdzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAg'
        'ICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfYXBwX29mZmljZV9zdHViIiBJc0NoZWNrZWQ9IlRy'
        'dWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X29mZmljZV90YXNrcyIg'
        'SXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2FwcF9j'
        'bGlwY2hhbXAiIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9'
        'ImNoa19hcHBfcGVvcGxlIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0Jv'
        'eCBOYW1lPSJjaGtfYXBwX2ZlZWRiYWNrIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'IDxDaGVja0JveCBOYW1lPSJjaGtfYXBwX2dldF9oZWxwIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfYXBwX3Bob25lIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgIDwvR3JvdXBCb3g+CgogICAgICAgICAgICAg'
        'ICAgICAgIDwhLS0gR3JvdXA6IFNlcnZpY2VzICYgUGVyZm9ybWFuY2UgLS0+CiAgICAgICAgICAgICAgICAgICAgPEdyb3Vw'
        'Qm94IE5hbWU9ImdycFNlcnZpY2VzIiBIZWFkZXI9IlN5c3RlbSBQZXJmb3JtYW5jZSAmYW1wOyBTZXJ2aWNlcyI+CiAgICAg'
        'ICAgICAgICAgICAgICAgICAgIDxTdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5h'
        'bWU9ImNoa19zcnZfc3lzbWFpbiIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hl'
        'Y2tCb3ggTmFtZT0iY2hrX3Nydl9pbmRleGluZyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3Nydl9yZW1vdGVfcmVnIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X2RlbGl2ZXJ5X29wdCIgSXNDaGVja2VkPSJUcnVlIi8+'
        'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3Nydl9yZXNlcnZlZF9zdG9yYWdlIiBJ'
        'c0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X2hp'
        'YmVybmF0aW9uIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1l'
        'PSJjaGtfc3J2X3Bvd2VyX3BsYW4iIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENo'
        'ZWNrQm94IE5hbWU9ImNoa19zcnZfcG93ZXJfc2xlZXBfc2NyZWVuIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAg'
        'ICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X3NzZF90cmltIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X3BhZ2VmaWxlX2F1dG8iIElzQ2hlY2tl'
        'ZD0iVHJ1ZSIvPgo8Q2hlY2tCb3ggTmFtZT0iY2hrX3Nydl92aXN1YWxfYXBwZWFyYW5jZSIgSXNDaGVja2VkPSJUcnVlIi8+'
        'CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX3Nydl9wY2EiIElzQ2hlY2tlZD0iRmFs'
        'c2UiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X3Rya3drcyIgSXNDaGVj'
        'a2VkPSJGYWxzZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19zcnZfaXBobHBz'
        'dmMiIElzQ2hlY2tlZD0iRmFsc2UiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtf'
        'c3J2X29lbV9sZW5vdm8iIElzQ2hlY2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94'
        'IE5hbWU9ImNoa19zcnZfc3RhcnR1cF9hcHBzX2NsZWFuIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X2ludGVsX2dyYXBoaWNzIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfc3J2X2NvbmV4YW50X2F1ZGlvIiBJc0NoZWNr'
        'ZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgIDwv'
        'R3JvdXBCb3g+CgogICAgICAgICAgICAgICAgICAgIDwhLS0gR3JvdXA6IENhY2hlICYgQ2xlYW5pbmcgLS0+CiAgICAgICAg'
        'ICAgICAgICAgICAgPEdyb3VwQm94IE5hbWU9ImdycENsZWFuIiBIZWFkZXI9IkNhY2hlICZhbXA7IENvbXBvbmVudCBDbGVh'
        'bmluZyI+CiAgICAgICAgICAgICAgICAgICAgICAgIDxTdGFja1BhbmVsPgogICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'PCEtLSBUaGUgMyBsb25nZXN0L3Nsb3dlc3QgbWFpbnRlbmFuY2Ugb3BlcmF0aW9ucyAoaGlnaGxpZ2h0ZWQgaW4gYnJpZ2h0'
        'IHJlZCwgT0ZGIGJ5IGRlZmF1bHQpIC0tPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNo'
        'a19kZWVwX2Rpc21fcmVwYWlyIiBJc0NoZWNrZWQ9IkZhbHNlIiBGb3JlZ3JvdW5kPSIjZmY0ZDRmIiBGb250V2VpZ2h0PSJC'
        'b2xkIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2RlZXBfZGlzbV9yZXNldGJh'
        'c2UiIElzQ2hlY2tlZD0iRmFsc2UiIEZvcmVncm91bmQ9IiNmZjRkNGYiIEZvbnRXZWlnaHQ9IkJvbGQiLz4KICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfZGVlcF9zZmNfY29tcGFjdCIgSXNDaGVja2VkPSJGYWxz'
        'ZSIgRm9yZWdyb3VuZD0iI2ZmNGQ0ZiIgRm9udFdlaWdodD0iQm9sZCIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAg'
        'PFNlcGFyYXRvciBCYWNrZ3JvdW5kPSIjMmUzMjNiIiBNYXJnaW49IjAsMywwLDQiLz4KICAgICAgICAgICAgICAgICAgICAg'
        'ICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfY2xlYW5fdXNlcl90ZW1wIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAg'
        'ICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfY2xlYW5fd2luX3RlbXAiIElzQ2hlY2tlZD0iVHJ1ZSIv'
        'PgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19jbGVhbl9zb2Z0X2Rpc3QiIElzQ2hl'
        'Y2tlZD0iVHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPENoZWNrQm94IE5hbWU9ImNoa19jbGVhbl90aHVt'
        'Yl9jYWNoZSIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAgICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0i'
        'Y2hrX2NsZWFuX3NoYWRlcnNfZG5zIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAgICAgICAgICAgICAgICAgICAgICAgICAgIDxD'
        'aGVja0JveCBOYW1lPSJjaGtfY2xlYW5fZXZlbnRfbG9ncyIgSXNDaGVja2VkPSJUcnVlIi8+CiAgICAgICAgICAgICAgICAg'
        'ICAgICAgICAgICA8Q2hlY2tCb3ggTmFtZT0iY2hrX2NsZWFuX3JlY3ljbGVfYmluIiBJc0NoZWNrZWQ9IlRydWUiLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgICAgIDxDaGVja0JveCBOYW1lPSJjaGtfY2xlYW5fY2xlYW5tZ3IiIElzQ2hlY2tlZD0i'
        'VHJ1ZSIvPgogICAgICAgICAgICAgICAgICAgICAgICA8L1N0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgPC9Hcm91'
        'cEJveD4KICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgPC9HcmlkPgogICAgICAgIDwvU2Nyb2xs'
        'Vmlld2VyPgoKICAgICAgICA8IS0tIExpdmUgRXhlY3V0aW9uIENvbnNvbGUgLyBMb2cgQm94IChIZWlnaHQgMTg1KSAtLT4K'
        'ICAgICAgICA8Qm9yZGVyIEdyaWQuUm93PSI0IiBCYWNrZ3JvdW5kPSIjMGIwYzBlIiBDb3JuZXJSYWRpdXM9IjQiIFBhZGRp'
        'bmc9IjgsNiIgQm9yZGVyQnJ1c2g9IiMyNTI4MmUiIEJvcmRlclRoaWNrbmVzcz0iMSI+CiAgICAgICAgICAgIDxHcmlkPgog'
        'ICAgICAgICAgICAgICAgPEdyaWQuUm93RGVmaW5pdGlvbnM+CiAgICAgICAgICAgICAgICAgICAgPFJvd0RlZmluaXRpb24g'
        'SGVpZ2h0PSJBdXRvIi8+CiAgICAgICAgICAgICAgICAgICAgPFJvd0RlZmluaXRpb24gSGVpZ2h0PSJBdXRvIi8+CiAgICAg'
        'ICAgICAgICAgICAgICAgPFJvd0RlZmluaXRpb24gSGVpZ2h0PSIqIi8+CiAgICAgICAgICAgICAgICA8L0dyaWQuUm93RGVm'
        'aW5pdGlvbnM+CgogICAgICAgICAgICAgICAgPCEtLSBDb25zb2xlIEhlYWRlciBUb29sYmFyIC0tPgogICAgICAgICAgICAg'
        'ICAgPERvY2tQYW5lbCBHcmlkLlJvdz0iMCIgTWFyZ2luPSIwLDAsMCw0Ij4KICAgICAgICAgICAgICAgICAgICA8U3RhY2tQ'
        'YW5lbCBEb2NrUGFuZWwuRG9jaz0iUmlnaHQiIE9yaWVudGF0aW9uPSJIb3Jpem9udGFsIj4KICAgICAgICAgICAgICAgICAg'
        'ICAgICAgPEJ1dHRvbiBOYW1lPSJidG5DbGVhckxvZyIgQ29udGVudD0i8J+nuSBDbGVhciIgTWFyZ2luPSIwLDAsNCwwIiBQ'
        'YWRkaW5nPSI2LDIiIEZvbnRTaXplPSIxMCIvPgogICAgICAgICAgICAgICAgICAgICAgICA8QnV0dG9uIE5hbWU9ImJ0bkNv'
        'cHlMb2ciIENvbnRlbnQ9IvCfk4sgQ29weSIgUGFkZGluZz0iNiwyIiBGb250U2l6ZT0iMTAiLz4KICAgICAgICAgICAgICAg'
        'ICAgICA8L1N0YWNrUGFuZWw+CiAgICAgICAgICAgICAgICAgICAgPFN0YWNrUGFuZWwgT3JpZW50YXRpb249Ikhvcml6b250'
        'YWwiIFZlcnRpY2FsQWxpZ25tZW50PSJDZW50ZXIiPgogICAgICAgICAgICAgICAgICAgICAgICA8VGV4dEJsb2NrIFRleHQ9'
        'IlRFUk1JTkFMIExPRyIgRm9udFdlaWdodD0iQm9sZCIgRm9udFNpemU9IjExIiBGb3JlZ3JvdW5kPSIjMDBiNGQ4IiBNYXJn'
        'aW49IjAsMCwxMCwwIi8+CiAgICAgICAgICAgICAgICAgICAgICAgIDxUZXh0QmxvY2sgTmFtZT0idHh0U3ViU3RhdHVzIiBU'
        'ZXh0PSJSZWFkeS4iIEZvbnRTaXplPSIxMC41IiBGb3JlZ3JvdW5kPSIjOTRhM2I4IiBWZXJ0aWNhbEFsaWdubWVudD0iQ2Vu'
        'dGVyIi8+CiAgICAgICAgICAgICAgICAgICAgPC9TdGFja1BhbmVsPgogICAgICAgICAgICAgICAgPC9Eb2NrUGFuZWw+Cgog'
        'ICAgICAgICAgICAgICAgPCEtLSBTdWItVGFzayBQcm9ncmVzcyBCYXIgKGUuZy4gRElTTS9TRkMgJSkgLS0+CiAgICAgICAg'
        'ICAgICAgICA8UHJvZ3Jlc3NCYXIgR3JpZC5Sb3c9IjEiIE5hbWU9InBiU3ViVGFzayIgSGVpZ2h0PSIzIiBNaW5pbXVtPSIw'
        'IiBNYXhpbXVtPSIxMDAiIFZhbHVlPSIwIiBGb3JlZ3JvdW5kPSIjMTBiOTgxIiBCYWNrZ3JvdW5kPSIjMWUyMDI2IiBCb3Jk'
        'ZXJUaGlja25lc3M9IjAiIE1hcmdpbj0iMCwwLDAsNCIvPgoKICAgICAgICAgICAgICAgIDwhLS0gTG9nIFRleHQgQXJlYSAt'
        'LT4KICAgICAgICAgICAgICAgIDxSaWNoVGV4dEJveCBHcmlkLlJvdz0iMiIgTmFtZT0idHh0Q29uc29sZUxvZyIgQmFja2dy'
        'b3VuZD0iVHJhbnNwYXJlbnQiIEZvcmVncm91bmQ9IiM2ZWU3YjciIEZvbnRGYW1pbHk9IkNvbnNvbGFzIiBGb250U2l6ZT0i'
        'MTEiCiAgICAgICAgICAgICAgICAgICAgICAgICAgICAgQm9yZGVyVGhpY2tuZXNzPSIwIiBJc1JlYWRPbmx5PSJUcnVlIiBW'
        'ZXJ0aWNhbFNjcm9sbEJhclZpc2liaWxpdHk9IkF1dG8iIEhvcml6b250YWxTY3JvbGxCYXJWaXNpYmlsaXR5PSJBdXRvIj4K'
        'ICAgICAgICAgICAgICAgICAgICA8Rmxvd0RvY3VtZW50IFBhZ2VQYWRkaW5nPSIwIj4KICAgICAgICAgICAgICAgICAgICAg'
        'ICAgPFBhcmFncmFwaCBNYXJnaW49IjAiPgogICAgICAgICAgICAgICAgICAgICAgICAgICAgPFJ1biBUZXh0PSJSZWFkeS4g'
        'U2VsZWN0IGRlc2lyZWQgb3B0aW1pemF0aW9uIG9wdGlvbnMgYW5kIGNsaWNrIFNUQVJUIE9QVElNSVpBVElPTi4iLz4KICAg'
        'ICAgICAgICAgICAgICAgICAgICAgPC9QYXJhZ3JhcGg+CiAgICAgICAgICAgICAgICAgICAgPC9GbG93RG9jdW1lbnQ+CiAg'
        'ICAgICAgICAgICAgICA8L1JpY2hUZXh0Qm94PgogICAgICAgICAgICA8L0dyaWQ+CiAgICAgICAgPC9Cb3JkZXI+CgogICAg'
        'ICAgIDwhLS0gQm90dG9tIEFjdGlvbiBCYXIgLS0+CiAgICAgICAgPEJvcmRlciBHcmlkLlJvdz0iNSIgTWFyZ2luPSIwLDgs'
        'MCwwIj4KICAgICAgICAgICAgPERvY2tQYW5lbCBMYXN0Q2hpbGRGaWxsPSJUcnVlIj4KICAgICAgICAgICAgICAgIDxTdGFj'
        'a1BhbmVsIERvY2tQYW5lbC5Eb2NrPSJSaWdodCIgT3JpZW50YXRpb249Ikhvcml6b250YWwiIFZlcnRpY2FsQWxpZ25tZW50'
        'PSJDZW50ZXIiPgogICAgICAgICAgICAgICAgICAgIDxCdXR0b24gTmFtZT0iYnRuRXhwb3J0TG9nIiBDb250ZW50PSLwn5K+'
        'IEV4cG9ydCBMb2ciIE1hcmdpbj0iMCwwLDYsMCIgUGFkZGluZz0iMTIsNiIvPgogICAgICAgICAgICAgICAgICAgIDxCdXR0'
        'b24gTmFtZT0iYnRuU2tpcEJvdHRvbSIgQ29udGVudD0i4o+tIFNLSVAgU1RFUCIgQmFja2dyb3VuZD0iI2Q5NzcwNiIgQm9y'
        'ZGVyQnJ1c2g9IiNmNTllMGIiIEZvcmVncm91bmQ9IiNmZmZmZmYiIEZvbnRXZWlnaHQ9IkJvbGQiIFBhZGRpbmc9IjE0LDYi'
        'IE1hcmdpbj0iMCwwLDYsMCIgRm9udFNpemU9IjEyIiBJc0VuYWJsZWQ9IkZhbHNlIi8+CiAgICAgICAgICAgICAgICAgICAg'
        'PEJ1dHRvbiBOYW1lPSJidG5TdGFydEJvdHRvbSIgQ29udGVudD0i8J+agCDQntCf0KLQmNCc0JjQl9CY0KDQntCS0JDQotCs'
        'IiBCYWNrZ3JvdW5kPSIjMDA3N2I2IiBCb3JkZXJCcnVzaD0iIzAwOTZjNyIgRm9yZWdyb3VuZD0iI2ZmZmZmZiIgRm9udFdl'
        'aWdodD0iQm9sZCIgUGFkZGluZz0iMTYsNiIgTWFyZ2luPSIwLDAsNiwwIiBGb250U2l6ZT0iMTIiLz4KICAgICAgICAgICAg'
        'ICAgICAgICA8QnV0dG9uIE5hbWU9ImJ0blJlYm9vdEJvdHRvbSIgQ29udGVudD0i4pqhIFJFQk9PVCIgQmFja2dyb3VuZD0i'
        'I2RjMjYyNiIgQm9yZGVyQnJ1c2g9IiNmZjRkNGYiIEZvcmVncm91bmQ9IiNmZmZmZmYiIEZvbnRXZWlnaHQ9IkJvbGQiIFBh'
        'ZGRpbmc9IjE2LDYiIE1hcmdpbj0iMCwwLDYsMCIgRm9udFNpemU9IjEyIiBWaXNpYmlsaXR5PSJWaXNpYmxlIi8+CiAgICAg'
        'ICAgICAgICAgICAgICAgPEJ1dHRvbiBOYW1lPSJidG5FeGl0Qm90dG9tIiBDb250ZW50PSJFeGl0IiBNYXJnaW49IjAsMCww'
        'LDAiIFBhZGRpbmc9IjEyLDYiLz4KICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgICAgIDxTdGFj'
        'a1BhbmVsIE9yaWVudGF0aW9uPSJWZXJ0aWNhbCIgVmVydGljYWxBbGlnbm1lbnQ9IkNlbnRlciIgTWFyZ2luPSIwLDAsMTIs'
        'MCI+CiAgICAgICAgICAgICAgICAgICAgPFByb2dyZXNzQmFyIE5hbWU9InBiUHJvZ3Jlc3MiIEhlaWdodD0iOCIgTWluaW11'
        'bT0iMCIgTWF4aW11bT0iMTAwIiBWYWx1ZT0iMCIgRm9yZWdyb3VuZD0iIzAwYjRkOCIgQmFja2dyb3VuZD0iIzI1MjgyZSIg'
        'Qm9yZGVyVGhpY2tuZXNzPSIwIiBNYXJnaW49IjAsMCwwLDQiLz4KICAgICAgICAgICAgICAgICAgICA8VGV4dEJsb2NrIE5h'
        'bWU9InR4dFN0YXR1cyIgVGV4dD0iUmVhZHkuIDExOSBPcHRpbWl6YXRpb24gTW9kdWxlcyBBY3RpdmUuIiBGb3JlZ3JvdW5k'
        'PSIjOTQ5YmE0IiBGb250U2l6ZT0iMTEiLz4KICAgICAgICAgICAgICAgIDwvU3RhY2tQYW5lbD4KICAgICAgICAgICAgPC9E'
        'b2NrUGFuZWw+CiAgICAgICAgPC9Cb3JkZXI+CiAgICA8L0dyaWQ+CjwvV2luZG93Pg=='
) -join '')
$xamlBytes = [System.Convert]::FromBase64String($xamlBase64)

$xamlString = [System.Text.Encoding]::UTF8.GetString($xamlBytes)

$reader = New-Object System.Xml.XmlTextReader (New-Object System.IO.StringReader $xamlString)

$window = [System.Windows.Markup.XamlReader]::Load($reader)

# Ensure window opens maximized across entire screen
$window.WindowState = [System.Windows.WindowState]::Maximized

# Set Application Icon safely
try {
    $icoCandidates = @("app.ico")
    if ($env:LOCALAPPDATA) { $icoCandidates += "$env:LOCALAPPDATA\GIN-Win-Optimizer\app.ico" }
    if ($env:TEMP) { $icoCandidates += "$env:TEMP\GIN-Win-Optimizer\app.ico" }
    foreach ($ic in $icoCandidates) {
        if (Test-Path $ic) {
            $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create([System.Uri]::new((Resolve-Path $ic).Path))
            break
        }
    }
} catch {}

# Map UI Controls

$chkNames = @(

    "chk_telem_diagtrack", "chk_telem_dmwappush", "chk_telem_wer", "chk_telem_allow_telem",

    "chk_telem_ad_id", "chk_telem_inking", "chk_telem_activity", "chk_telem_location",

    "chk_telem_feedback", "chk_telem_tasks", "chk_telem_cortana", "chk_net_wifi_privacy",

    "chk_sec_uac_quiet", "chk_sec_admin_approval", "chk_sec_smartscreen", "chk_sec_open_file_warning", "chk_sec_defender_exclusions",

    "chk_cloud_onedrive", "chk_cloud_settings_sync", "chk_cloud_bing_search", "chk_cloud_spotlight",

    "chk_cloud_consumer_features",

    "chk_edge_background", "chk_edge_startup_boost", "chk_edge_telemetry", "chk_edge_sidebar",

    "chk_edge_prelaunch", "chk_edge_first_run", "chk_edge_unpin", "chk_browser_updaters",

    "chk_reloc_documents", "chk_reloc_desktop", "chk_ui_widgets", "chk_ui_teams_chat", "chk_ui_copilot", "chk_ui_recall",

    "chk_ui_start_ads", "chk_ui_explorer_ads", "chk_ui_welcome_screen", "chk_ui_lockscreen_clean", "chk_ui_color_accent_theme", "chk_ui_text_scale_110", "chk_ui_terminal_no_paste_warn", "chk_ui_sound_vista", "chk_ui_mouse_inverted_large", "chk_ui_classic_context",

    "chk_ui_hide_search", "chk_ui_hide_taskview", "chk_ui_show_all_tray_icons",

    "chk_ui_never_combine_taskbar", "chk_ui_show_this_pc", "chk_ui_clock_24h_seconds", "chk_ui_region_time_czech", "chk_ui_lang_keyboards", "chk_ui_regional_date_format",

    "chk_tb_small_icons", "chk_tb_lock", "chk_tb_hide_action_center", "chk_tb_hide_people",

    "chk_exp_open_this_pc", "chk_ui_folder_view_list_sort_type", "chk_exp_hide_user_folders", "chk_exp_no_shortcut_suffix",

    "chk_exp_hide_quick_access_recent", "chk_exp_show_full_path", "chk_exp_separate_process",

    "chk_exp_hide_nav_libraries", "chk_desktop_show_user_folder",

    "chk_ctx_cleanup_bloat", "chk_ctx_intel_graphics", "chk_ctx_winrar_email",

    "chk_wu_disable_auto_updates", "chk_wu_exclude_drivers", "chk_wu_exclude_msrt", "chk_wu_license_checks",

    "chk_sys_bsod_no_autoreboot", "chk_sys_small_minidump",

    "chk_sys_fast_startup_off", "chk_sys_disable_remote_assist",

    "chk_sys_enable_photo_viewer", "chk_sys_notepad_tweaks",

    "chk_app_xbox", "chk_app_gamebar_disable", "chk_app_games", "chk_app_news", "chk_app_office_stub", "chk_srv_office_tasks",

    "chk_app_clipchamp", "chk_app_people", "chk_app_feedback", "chk_app_get_help", "chk_app_phone",

    "chk_srv_sysmain", "chk_srv_indexing", "chk_srv_remote_reg", "chk_srv_delivery_opt",

    "chk_srv_reserved_storage", "chk_srv_hibernation", "chk_srv_power_plan", "chk_srv_power_sleep_screen", "chk_srv_ssd_trim",
    "chk_srv_pagefile_auto",

    "chk_srv_visual_appearance", "chk_srv_pca", "chk_srv_trkwks", "chk_srv_iphlpsvc",
    "chk_srv_oem_lenovo", "chk_srv_startup_apps_clean", "chk_srv_intel_graphics", "chk_srv_conexant_audio",

    "chk_clean_user_temp", "chk_clean_win_temp", "chk_clean_soft_dist", "chk_clean_thumb_cache",

    "chk_clean_shaders_dns", "chk_clean_event_logs", "chk_clean_recycle_bin", "chk_clean_cleanmgr",

    "chk_deep_dism_repair", "chk_deep_dism_resetbase", "chk_deep_sfc_compact"

)

$controls = @{}

foreach ($name in $chkNames) {

    $ctrl = $window.FindName($name)

    if ($ctrl) { $controls[$name] = $ctrl }

}

# Hardened initial state: Defaults configured per Vladimir requirements
if ($controls["chk_sec_admin_approval"]) { $controls["chk_sec_admin_approval"].IsChecked = $false }
if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
if ($controls["chk_ui_sound_vista"]) { $controls["chk_ui_sound_vista"].IsChecked = $false }
    if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
    if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
    if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
if ($controls["chk_browser_updaters"]) { $controls["chk_browser_updaters"].IsChecked = $true }
if ($controls["chk_srv_pca"]) { $controls["chk_srv_pca"].IsChecked = $true }
if ($controls["chk_srv_trkwks"]) { $controls["chk_srv_trkwks"].IsChecked = $true }
if ($controls["chk_srv_iphlpsvc"]) { $controls["chk_srv_iphlpsvc"].IsChecked = $true }
if ($controls["chk_app_office_stub"]) { $controls["chk_app_office_stub"].IsChecked = $true }
if ($controls["chk_wu_license_checks"]) { $controls["chk_wu_license_checks"].IsChecked = $false }
if ($controls["chk_cloud_onedrive"]) { $controls["chk_cloud_onedrive"].IsChecked = $false }
if ($controls["chk_srv_ssd_trim"]) { $controls["chk_srv_ssd_trim"].IsChecked = $false }
if ($controls["chk_clean_event_logs"]) { $controls["chk_clean_event_logs"].IsChecked = $false }
if ($controls["chk_clean_cleanmgr"]) { $controls["chk_clean_cleanmgr"].IsChecked = $false }
if ($controls["chk_srv_office_tasks"]) { $controls["chk_srv_office_tasks"].IsChecked = $true }
if ($controls["chk_srv_startup_apps_clean"]) { $controls["chk_srv_startup_apps_clean"].IsChecked = $true }
if ($controls["chk_deep_dism_repair"]) { $controls["chk_deep_dism_repair"].IsChecked = $false }
if ($controls["chk_deep_dism_resetbase"]) { $controls["chk_deep_dism_resetbase"].IsChecked = $false }
if ($controls["chk_deep_sfc_compact"]) { $controls["chk_deep_sfc_compact"].IsChecked = $false }
if ($controls["chk_tb_small_icons"]) { $controls["chk_tb_small_icons"].IsChecked = $false }
if ($controls["chk_desktop_show_user_folder"]) { $controls["chk_desktop_show_user_folder"].IsChecked = $false }
if ($controls["chk_reloc_documents"]) { $controls["chk_reloc_documents"].IsChecked = $false }
if ($controls["chk_reloc_desktop"]) { $controls["chk_reloc_desktop"].IsChecked = $false }

# Find Buttons & Bars

$btnStartTop      = $window.FindName("btnStartTop")

$btnStartBottom   = $window.FindName("btnStartBottom")

$btnSkipTop       = $window.FindName("btnSkipTop")

$btnSkipBottom    = $window.FindName("btnSkipBottom")

$btnExitTop       = $window.FindName("btnExitTop")
$btnRebootTop     = $window.FindName("btnRebootTop")
$btnRebootBottom  = $window.FindName("btnRebootBottom")

$btnExitBottom    = $window.FindName("btnExitBottom")

$btnPresetFast    = $window.FindName("btnPresetFast")
$btnSelectAll     = $window.FindName("btnSelectAll")

$btnDeselectAll   = $window.FindName("btnDeselectAll")

$btnPresetOffice  = $window.FindName("btnPresetOffice")

$btnPresetGaming  = $window.FindName("btnPresetGaming")

$btnExportLog     = $window.FindName("btnExportLog")

$btnClearLog      = $window.FindName("btnClearLog")

$btnCopyLog       = $window.FindName("btnCopyLog")

$btnTelegram      = $window.FindName("btnTelegram")
$btnLangRu        = $window.FindName("btnLangRu")

$btnLangEn        = $window.FindName("btnLangEn")

$btnLangCs        = $window.FindName("btnLangCs")

$txtConsoleLog    = $window.FindName("txtConsoleLog")
if ($txtConsoleLog -is [System.Windows.Controls.RichTextBox]) {
    $txtConsoleLog | Add-Member -MemberType ScriptProperty -Name "Text" -Value {
        (New-Object System.Windows.Documents.TextRange($this.Document.ContentStart, $this.Document.ContentEnd)).Text
    } -SecondValue {
        param($val)
        $this.Document.Blocks.Clear()
        if ($val) {
            $p = New-Object System.Windows.Documents.Paragraph
            $p.Margin = [System.Windows.Thickness]::new(0)
            $p.Inlines.Add((New-Object System.Windows.Documents.Run($val)))
            $this.Document.Blocks.Add($p)
        }
    } -Force
}

$pbProgress       = $window.FindName("pbProgress")

$pbSubTask        = $window.FindName("pbSubTask")

$txtStatus        = $window.FindName("txtStatus")

$txtSubStatus     = $window.FindName("txtSubStatus")

$txtHeaderTitle   = $window.FindName("txtHeaderTitle")

$txtHeaderSub     = $window.FindName("txtHeaderSub")

$txtHostInfo      = $window.FindName("txtHostInfo")

$txtPresets       = $window.FindName("txtPresets")

# Quick Setup Controls
$lblQuickSetupTitle  = $window.FindName("lblQuickSetupTitle")
$lblHostname         = $window.FindName("lblHostname")
$lblDescription      = $window.FindName("lblDescription")
$lblDns              = $window.FindName("lblDns")
$lblTimeZone         = $window.FindName("lblTimeZone")
$lblRegion           = $window.FindName("lblRegion")
$lblLocale           = $window.FindName("lblLocale")
$lblKeyboards        = $window.FindName("lblKeyboards")
$txtSetupHostname    = $window.FindName("txtSetupHostname")
$txtSetupDescription = $window.FindName("txtSetupDescription")
$cmbSetupDns         = $window.FindName("cmbSetupDns")
$txtSetupCustomDns   = $window.FindName("txtSetupCustomDns")
$cmbSetupFont        = $window.FindName("cmbSetupFont")
$cmbSetupFontSize    = $window.FindName("cmbSetupFontSize")
$lblFont             = $window.FindName("lblFont")
$cmbSetupTimeZone    = $window.FindName("cmbSetupTimeZone")
$cmbSetupRegion      = $window.FindName("cmbSetupRegion")
$cmbSetupLocale      = $window.FindName("cmbSetupLocale")
$cmbSetupKeyboards   = $window.FindName("cmbSetupKeyboards")
$chkSetupNetPrivate  = $window.FindName("chkSetupNetPrivate")
$chkSetupRdp         = $window.FindName("chkSetupRdp")
$chkSetupNtpSync     = $window.FindName("chkSetupNtpSync")

# GroupBoxes

$groupNames = @("grpPrivacy", "grpSecurity", "grpCloud", "grpEdge", "grpUI", "grpContextMenu", "grpWinUpdate", "grpApps", "grpServices", "grpClean")

$groups = @{}

foreach ($g in $groupNames) {

    $ctrl = $window.FindName($g)

    if ($ctrl) { $groups[$g] = $ctrl }

}

# Host & Computer Specs Detection (Host, Local, Device Name, Windows Version, IP Address)

$compName = $env:COMPUTERNAME
$userName = [Security.Principal.WindowsIdentity]::GetCurrent().Name
$ntCur = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue
$osCaption = if ($ntCur.ProductName) { $ntCur.ProductName } else { [System.Environment]::OSVersion.VersionString }
$osDisplayVer = if ($ntCur.DisplayVersion) { $ntCur.DisplayVersion } elseif ($ntCur.ReleaseId) { $ntCur.ReleaseId } else { "" }
if ($osDisplayVer -and ($osCaption -notmatch [regex]::Escape($osDisplayVer))) { $osCaption = "$osCaption $osDisplayVer" }

# IP Address Detection (Fast, clean IPv4, filtering virtual/VPN adapters)
$ipAddress = try {
    (Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue | Where-Object { 
        $_.InterfaceAlias -notmatch 'vEthernet|Virtual|Loopback|Pseudo|Tailscale|ZeroTier|TAP' -and 
        $_.IPAddress -notlike '169.254*' -and 
        $_.IPAddress -ne '127.0.0.1' 
    } | Select-Object -ExpandProperty IPAddress -First 1)
} catch { $null }

if (-not $ipAddress) {
    try {
        $ipAddress = ([System.Net.Dns]::GetHostAddresses($compName) | Where-Object { 
            $_.AddressFamily -eq 'InterNetwork' -and 
            $_.IPAddressToString -notlike '127.*' -and 
            $_.IPAddressToString -notlike '169.254*' 
        } | Select-Object -ExpandProperty IPAddressToString -First 1)
    } catch { $null }
}
if (-not $ipAddress) { $ipAddress = "127.0.0.1" }

# Detect Current Computer Description, TimeZone, Region & Locale for Quick Setup Defaults
$origHostname = $compName
$origDesc = ""
try {
    $srvP = Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" -Name "srvcomment" -ErrorAction SilentlyContinue
    if ($srvP -and $srvP.srvcomment) { $origDesc = [string]$srvP.srvcomment }
} catch {}
if (-not $origDesc) {
    try {
        $osWmi = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        if ($osWmi -and $osWmi.Description) { $origDesc = [string]$osWmi.Description }
    } catch {}
}
$origTzId = try { [System.TimeZoneInfo]::Local.Id } catch { (tzutil.exe /g 2>$null | Select-Object -First 1) }
if (-not $origTzId) { $origTzId = "Unknown" }
$origGeoName = try { (Get-ItemProperty "HKCU:\Control Panel\International\Geo" -Name "Name" -ErrorAction SilentlyContinue).Name } catch { "" }
if (-not $origGeoName) { $origGeoName = "Default" }
$origLocale = try { (Get-ItemProperty "HKCU:\Control Panel\International" -Name "LocaleName" -ErrorAction SilentlyContinue).LocaleName } catch { "" }
if (-not $origLocale) { $origLocale = [System.Globalization.CultureInfo]::CurrentCulture.Name }

function Add-SetupComboItem ($cmb, [string]$label, [string]$tag) {
    if (-not $cmb) { return }
    $item = New-Object System.Windows.Controls.ComboBoxItem
    $item.Content = $label
    $item.Tag = $tag
    $cmb.Items.Add($item) | Out-Null
}

if ($txtSetupHostname) { $txtSetupHostname.Text = $origHostname }
if ($txtSetupDescription) { $txtSetupDescription.Text = if ($origDesc) { $origDesc } else { $origHostname } }
if ($txtSetupHostname -and $txtSetupDescription) {
    $txtSetupHostname.Add_TextChanged({
        if ($txtSetupDescription) { $txtSetupDescription.Text = $txtSetupHostname.Text }
    })
}

if ($cmbSetupTimeZone) {
    Add-SetupComboItem $cmbSetupTimeZone "(Current: $origTzId)" "KEEP"
    Add-SetupComboItem $cmbSetupTimeZone "Prague / Berlin (UTC+1, W. Europe)" "W. Europe Standard Time"
    Add-SetupComboItem $cmbSetupTimeZone "Moscow (UTC+3, Russian)" "Russian Standard Time"
    Add-SetupComboItem $cmbSetupTimeZone "Kyiv / Riga (UTC+2, FLE)" "FLE Standard Time"
    Add-SetupComboItem $cmbSetupTimeZone "London (UTC+0, GMT)" "GMT Standard Time"
    Add-SetupComboItem $cmbSetupTimeZone "Dubai (UTC+4, Arabian)" "Arabian Standard Time"
    Add-SetupComboItem $cmbSetupTimeZone "New York (UTC-5, Eastern)" "Eastern Standard Time"
    $cmbSetupTimeZone.SelectedIndex = 0
}
if ($cmbSetupRegion) {
    Add-SetupComboItem $cmbSetupRegion "(Current: $origGeoName)" "KEEP"
    Add-SetupComboItem $cmbSetupRegion "Czechia (CZ)" "CZ|75"
    Add-SetupComboItem $cmbSetupRegion "Russia (RU)" "RU|203"
    Add-SetupComboItem $cmbSetupRegion "Germany (DE)" "DE|94"
    Add-SetupComboItem $cmbSetupRegion "USA (US)" "US|244"
    Add-SetupComboItem $cmbSetupRegion "UK (GB)" "GB|242"
    $cmbSetupRegion.SelectedIndex = 0
}
if ($cmbSetupLocale) {
    Add-SetupComboItem $cmbSetupLocale "(Current: $origLocale)" "KEEP"
    Add-SetupComboItem $cmbSetupLocale "RU (dd.MM.yyyy, 24h)" "ru-RU"
    Add-SetupComboItem $cmbSetupLocale "CZ (dd.MM.yyyy, 24h)" "cs-CZ"
    Add-SetupComboItem $cmbSetupLocale "EN-GB (dd/MM/yyyy, 24h)" "en-GB"
    Add-SetupComboItem $cmbSetupLocale "EN-US (M/d/yyyy, 12h)" "en-US"
    $cmbSetupLocale.SelectedIndex = 0
}
if ($cmbSetupKeyboards) {
    Add-SetupComboItem $cmbSetupKeyboards "(Current)" "KEEP"
    Add-SetupComboItem $cmbSetupKeyboards "EN #1 + CZ #2 + RU #3" "EN_CZ_RU"
    Add-SetupComboItem $cmbSetupKeyboards "EN #1 + RU #2" "EN_RU"
    Add-SetupComboItem $cmbSetupKeyboards "CZ #1 + EN #2 + RU #3" "CZ_EN_RU"
    $cmbSetupKeyboards.SelectedIndex = 0
}
if ($cmbSetupDns) {
    Add-SetupComboItem $cmbSetupDns "(Current / ISP DHCP)" "KEEP"
    Add-SetupComboItem $cmbSetupDns "Google + Cloudflare (8.8.8.8 / 1.1.1.1)" "8.8.8.8,1.1.1.1"
    Add-SetupComboItem $cmbSetupDns "Cloudflare (1.1.1.1 / 1.0.0.1)" "1.1.1.1,1.0.0.1"
    Add-SetupComboItem $cmbSetupDns "Google (8.8.8.8 / 8.8.4.4)" "8.8.8.8,8.8.4.4"
    Add-SetupComboItem $cmbSetupDns "AdGuard DNS (94.140.14.14)" "94.140.14.14,94.140.15.14"
    Add-SetupComboItem $cmbSetupDns "AdGuard Family (94.140.14.15)" "94.140.14.15,94.140.15.16"
    Add-SetupComboItem $cmbSetupDns "Custom DNS (Manual)..." "CUSTOM"
    $cmbSetupDns.SelectedIndex = 0
    $cmbSetupDns.Add_SelectionChanged({
        if ($txtSetupCustomDns -and $cmbSetupDns.SelectedItem) {
            if ([string]$cmbSetupDns.SelectedItem.Tag -eq "CUSTOM") {
                $txtSetupCustomDns.Visibility = [System.Windows.Visibility]::Visible
            } else {
                $txtSetupCustomDns.Visibility = [System.Windows.Visibility]::Collapsed
            }
        }
    })
}
if ($cmbSetupFont) {
    Add-SetupComboItem $cmbSetupFont "(Current System Font)" "KEEP"
    Add-SetupComboItem $cmbSetupFont "Segoe UI" "Segoe UI"
    Add-SetupComboItem $cmbSetupFont "Trebuchet MS (Elegant)" "Trebuchet MS"
    Add-SetupComboItem $cmbSetupFont "Calibri (Soft Modern)" "Calibri"
    Add-SetupComboItem $cmbSetupFont "Verdana (Wide Clear)" "Verdana"
    Add-SetupComboItem $cmbSetupFont "Candara (Clean Modern)" "Candara"
    Add-SetupComboItem $cmbSetupFont "Tahoma (Classic Crisp)" "Tahoma"
    $cmbSetupFont.SelectedIndex = 0
}
if ($cmbSetupFontSize) {
    Add-SetupComboItem $cmbSetupFontSize "(Auto)" "KEEP"
    Add-SetupComboItem $cmbSetupFontSize "10 pt" "10"
    Add-SetupComboItem $cmbSetupFontSize "11 pt" "11"
    Add-SetupComboItem $cmbSetupFontSize "12 pt" "12"
    Add-SetupComboItem $cmbSetupFontSize "13 pt" "13"
    Add-SetupComboItem $cmbSetupFontSize "14 pt" "14"
    Add-SetupComboItem $cmbSetupFontSize "15 pt" "15"
    Add-SetupComboItem $cmbSetupFontSize "16 pt" "16"
    Add-SetupComboItem $cmbSetupFontSize "18 pt" "18"
    $cmbSetupFontSize.SelectedIndex = 0
}

# Function to switch language instantly in GUI

$global:currentLang = "ru"

$culture = [System.Globalization.CultureInfo]::CurrentUICulture.Name.ToLower()

if ($culture -like "cs*") { $global:currentLang = "cs" }

elseif ($culture -like "en*") { $global:currentLang = "en" }

else { $global:currentLang = "ru" }

function Set-InterfaceLanguage ([string]$targetLang) {

    $global:currentLang = $targetLang

    $loc = $t[$targetLang]

    $window.Title = $loc["Title"]

    if ($txtHeaderTitle) { $txtHeaderTitle.Text = $loc["HeaderTitle"] }

    if ($txtHeaderSub)   { $txtHeaderSub.Text = $loc["HeaderSub"] }

    $descSuffix = if ($origDesc) { " ($origDesc)" } else { "" }
    if ($txtHostInfo)    { $txtHostInfo.Text = [string]::Format($loc["HostFormat"], $compName, $osCaption, $ipAddress, $descSuffix) }
    if ($lblQuickSetupTitle) { $lblQuickSetupTitle.Text = $loc["QuickSetupTitle"] }
    if ($lblHostname)        { $lblHostname.Text = $loc["LblHostname"] }
    if ($lblDescription)     { $lblDescription.Text = $loc["LblDescription"] }
    if ($lblDns)             { $lblDns.Text = $loc["LblDns"] }
    if ($lblTimeZone)        { $lblTimeZone.Text = $loc["LblTimeZone"] }
    if ($lblRegion)          { $lblRegion.Text = $loc["LblRegion"] }
    if ($lblLocale)          { $lblLocale.Text = $loc["LblLocale"] }
    if ($lblKeyboards)       { $lblKeyboards.Text = $loc["LblKeyboards"] }
    if ($lblFont)            { $lblFont.Text = $loc["LblFont"] }
    if ($chkSetupNetPrivate) { $chkSetupNetPrivate.Content = $loc["ChkNetPrivate"] }
    if ($chkSetupRdp)        { $chkSetupRdp.Content = $loc["ChkRdp"] }
    if ($chkSetupNtpSync)    { $chkSetupNtpSync.Content = $loc["ChkNtpSync"] }

    if ($txtPresets)     { $txtPresets.Text = $loc["Presets"] }

    if ($btnPresetFast)   { $btnPresetFast.Content = $loc["BtnPresetFast"] }
    if ($btnSelectAll)    { $btnSelectAll.Content = $loc["BtnSelectAll"] }

    if ($btnDeselectAll)  { $btnDeselectAll.Content = $loc["BtnDeselectAll"] }

    if ($btnPresetOffice) { $btnPresetOffice.Content = $loc["BtnPresetOffice"] }

    if ($btnPresetGaming) { $btnPresetGaming.Content = $loc["BtnPresetGaming"] }

    if ($btnStartTop)    { $btnStartTop.Content = $loc["BtnStart"] }

    if ($btnStartBottom) { $btnStartBottom.Content = $loc["BtnStartBottom"] }

    if ($btnSkipTop)     { $btnSkipTop.Content = $loc["BtnSkip"] }

    if ($btnSkipBottom)  { $btnSkipBottom.Content = $loc["BtnSkip"] }

    if ($btnExitTop)     { $btnExitTop.Content = $loc["BtnExit"] }
    if ($btnRebootTop)     { $btnRebootTop.Content = $loc["BtnReboot"] }
    if ($btnRebootBottom)  { $btnRebootBottom.Content = $loc["BtnReboot"] }

    if ($btnExitBottom)  { $btnExitBottom.Content = $loc["BtnExit"] }

    if ($btnExportLog)   { $btnExportLog.Content = $loc["BtnExport"] }

    if ($btnClearLog)    { $btnClearLog.Content = $loc["BtnClear"] }

    if ($btnCopyLog)     { $btnCopyLog.Content = $loc["BtnCopy"] }

    # Update GroupBox Headers

    foreach ($gKey in $groups.Keys) {

        if ($loc.ContainsKey($gKey)) {

            $groups[$gKey].Header = $loc[$gKey]

        }

    }

    # Update Checkbox Texts

    foreach ($k in $controls.Keys) {

        if ($loc.ContainsKey($k)) {

            $controls[$k].Content = $loc[$k]

        }

    }

    # Update active language button styles (clean RU, EN, CZ text)

    $brushConv = New-Object System.Windows.Media.BrushConverter

    if ($btnLangRu) { $btnLangRu.Content = "RU" }

    if ($btnLangEn) { $btnLangEn.Content = "EN" }

    if ($btnLangCs) { $btnLangCs.Content = "CZ" }

    if ($targetLang -eq "ru") {

        $btnLangRu.Background  = $brushConv.ConvertFromString("#1e3a5f")

        $btnLangRu.BorderBrush = $brushConv.ConvertFromString("#00b4d8")

        $btnLangRu.Foreground  = $brushConv.ConvertFromString("#ffffff")

    } else {

        $btnLangRu.Background  = $brushConv.ConvertFromString("#25282e")

        $btnLangRu.BorderBrush = $brushConv.ConvertFromString("#3a3d45")

        $btnLangRu.Foreground  = $brushConv.ConvertFromString("#b0b3b8")

    }

    if ($targetLang -eq "en") {

        $btnLangEn.Background  = $brushConv.ConvertFromString("#1e3a5f")

        $btnLangEn.BorderBrush = $brushConv.ConvertFromString("#00b4d8")

        $btnLangEn.Foreground  = $brushConv.ConvertFromString("#ffffff")

    } else {

        $btnLangEn.Background  = $brushConv.ConvertFromString("#25282e")

        $btnLangEn.BorderBrush = $brushConv.ConvertFromString("#3a3d45")

        $btnLangEn.Foreground  = $brushConv.ConvertFromString("#b0b3b8")

    }

    if ($targetLang -eq "cs") {

        $btnLangCs.Background  = $brushConv.ConvertFromString("#1e3a5f")

        $btnLangCs.BorderBrush = $brushConv.ConvertFromString("#00b4d8")

        $btnLangCs.Foreground  = $brushConv.ConvertFromString("#ffffff")

    } else {

        $btnLangCs.Background  = $brushConv.ConvertFromString("#25282e")

        $btnLangCs.BorderBrush = $brushConv.ConvertFromString("#3a3d45")

        $btnLangCs.Foreground  = $brushConv.ConvertFromString("#b0b3b8")

    }

        # Highlight yellow shell relocation checkboxes
    if ($controls["chk_reloc_documents"]) {
        $controls["chk_reloc_documents"].Foreground = $brushConv.ConvertFromString("#facc15")
        $controls["chk_reloc_documents"].FontWeight = [System.Windows.FontWeights]::Bold
    }
    if ($controls["chk_reloc_desktop"]) {
        $controls["chk_reloc_desktop"].Foreground = $brushConv.ConvertFromString("#facc15")
        $controls["chk_reloc_desktop"].FontWeight = [System.Windows.FontWeights]::Bold
    }
    # Keep slow and high-risk settings bright red and bold
    $redBoldKeys = @(
        "chk_wu_license_checks",
        "chk_cloud_onedrive",
        "chk_srv_ssd_trim",
        "chk_clean_event_logs",
        "chk_clean_cleanmgr",
        "chk_deep_dism_repair",
        "chk_deep_dism_resetbase",
        "chk_deep_sfc_compact"
    )
    foreach ($rk in $redBoldKeys) {
        if ($controls[$rk]) {
            $controls[$rk].Foreground = $brushConv.ConvertFromString("#ff4d4f")
            $controls[$rk].FontWeight = [System.Windows.FontWeights]::Bold
        }
    }

    if ($txtStatus.Text -match 'Ready|Připraveno|Готово') {

        $txtStatus.Text = $loc["StatusReady"]

    }

}

# Attach Language Button Handlers

if ($btnTelegram) {
    $btnTelegram.Add_Click({
        try { Start-Process "https://t.me/GinCz" } catch {}
    })
}
$btnLangRu.Add_Click({ Set-InterfaceLanguage "ru" })

$btnLangEn.Add_Click({ Set-InterfaceLanguage "en" })

$btnLangCs.Add_Click({ Set-InterfaceLanguage "cs" })

# Initial language application

Set-InterfaceLanguage $global:currentLang

# Enhanced Logging Function

function Log-Message {

    param([string]$Message, [string]$Type = "INFO")

    $stamp = (Get-Date).ToString("HH:mm:ss")

    $prefix = switch ($Type) {

        "SUCCESS" { "[SUCCESS]" }

        "WARN"    { "[WARN]   " }

        "ERROR"   { "[ERROR]  " }

        "APPX"    { "[APPX]   " }

        "SUB"     { "[OUTPUT] " }

        default   { "[INFO]   " }

    }

    $logLine = "[$stamp] $prefix $Message"

    $txtConsoleLog.AppendText("$logLine`r`n")

    $txtConsoleLog.ScrollToEnd()

    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

}

# Preset Handlers
function Apply-FastCleanPreset {
    foreach ($k in $controls.Keys) { $controls[$k].IsChecked = $true }
    $controls["chk_tb_small_icons"].IsChecked = $false
    $controls["chk_desktop_show_user_folder"].IsChecked = $false
    if ($controls["chk_reloc_documents"]) { $controls["chk_reloc_documents"].IsChecked = $false }
    if ($controls["chk_reloc_desktop"]) { $controls["chk_reloc_desktop"].IsChecked = $false }
    if ($controls["chk_sec_admin_approval"]) { $controls["chk_sec_admin_approval"].IsChecked = $false }
    if ($controls["chk_wu_license_checks"]) { $controls["chk_wu_license_checks"].IsChecked = $false }
    if ($controls["chk_cloud_onedrive"]) { $controls["chk_cloud_onedrive"].IsChecked = $false }
    if ($controls["chk_srv_ssd_trim"]) { $controls["chk_srv_ssd_trim"].IsChecked = $false }
    if ($controls["chk_clean_event_logs"]) { $controls["chk_clean_event_logs"].IsChecked = $false }
    if ($controls["chk_clean_cleanmgr"]) { $controls["chk_clean_cleanmgr"].IsChecked = $false }
    if ($controls["chk_deep_dism_repair"]) { $controls["chk_deep_dism_repair"].IsChecked = $false }
    if ($controls["chk_deep_dism_resetbase"]) { $controls["chk_deep_dism_resetbase"].IsChecked = $false }
    if ($controls["chk_deep_sfc_compact"]) { $controls["chk_deep_sfc_compact"].IsChecked = $false }
    if ($controls["chk_ui_sound_vista"]) { $controls["chk_ui_sound_vista"].IsChecked = $false }
    if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
    if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
    if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
}

function Apply-MaxCleanPreset {
    foreach ($k in $controls.Keys) { $controls[$k].IsChecked = $true }
    $controls["chk_tb_small_icons"].IsChecked = $false
    $controls["chk_desktop_show_user_folder"].IsChecked = $false
    if ($controls["chk_reloc_documents"]) { $controls["chk_reloc_documents"].IsChecked = $false }
    if ($controls["chk_reloc_desktop"]) { $controls["chk_reloc_desktop"].IsChecked = $false }
    if ($controls["chk_sec_admin_approval"]) { $controls["chk_sec_admin_approval"].IsChecked = $false }
    # Never touch Windows Activation even in Max Clean
    if ($controls["chk_wu_license_checks"]) { $controls["chk_wu_license_checks"].IsChecked = $false }
    if ($controls["chk_ui_sound_vista"]) { $controls["chk_ui_sound_vista"].IsChecked = $false }
    if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
    if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
    if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
}

if ($btnPresetFast) {
    $btnPresetFast.Add_Click({
        Apply-FastCleanPreset
        Log-Message "Preset applied: Fast Clean (Default - Heavy/Slow tasks excluded, Activation protected)" "INFO"
    })
}

$btnSelectAll.Add_Click({
    Apply-MaxCleanPreset
    Log-Message "Preset applied: Select All (Max Clean + Heavy tasks enabled, Activation protected)" "INFO"
})

# Auto-select startup preset: Fast Clean on repeat runs, Max Clean on first run
$hasPrevBackup = (Test-Path "C:\GIN-Win-Optimizer-Backup") -and ((Get-ChildItem "C:\GIN-Win-Optimizer-Backup" -Directory -ErrorAction SilentlyContinue).Count -gt 0)
$hasRegMarker  = Test-Path "HKLM:\SOFTWARE\GIN-Win-Optimizer"
if ($hasPrevBackup -or $hasRegMarker) {
    Apply-FastCleanPreset
    Log-Message "Previous optimization detected — 'Fast Clean (Default)' preset selected automatically." "INFO"
} else {
    Apply-MaxCleanPreset
    Log-Message "First run detected — 'Max Clean (Select All)' preset selected automatically (heavy tasks included, Activation protected)." "INFO"
}

$btnDeselectAll.Add_Click({

    foreach ($k in $controls.Keys) { $controls[$k].IsChecked = $false }

    Log-Message "Preset applied: Deselect All" "INFO"

})

$btnPresetOffice.Add_Click({

    foreach ($k in $controls.Keys) { $controls[$k].IsChecked = $true }

    $controls["chk_tb_small_icons"].IsChecked = $false

    $controls["chk_cloud_onedrive"].IsChecked = $false

    $controls["chk_app_office_stub"].IsChecked = $true

    $controls["chk_app_phone"].IsChecked = $false

    $controls["chk_desktop_show_user_folder"].IsChecked = $false

    if ($controls["chk_reloc_documents"]) { $controls["chk_reloc_documents"].IsChecked = $false }
    if ($controls["chk_reloc_desktop"]) { $controls["chk_reloc_desktop"].IsChecked = $false }
        if ($controls["chk_browser_updaters"]) { $controls["chk_browser_updaters"].IsChecked = $true }
if ($controls["chk_srv_pca"]) { $controls["chk_srv_pca"].IsChecked = $true }
    if ($controls["chk_srv_trkwks"]) { $controls["chk_srv_trkwks"].IsChecked = $true }
    if ($controls["chk_srv_iphlpsvc"]) { $controls["chk_srv_iphlpsvc"].IsChecked = $true }
    if ($controls["chk_srv_indexing"]) { $controls["chk_srv_indexing"].IsChecked = $false }
    if ($controls["chk_wu_license_checks"]) { $controls["chk_wu_license_checks"].IsChecked = $false }
    if ($controls["chk_srv_ssd_trim"]) { $controls["chk_srv_ssd_trim"].IsChecked = $false }
    if ($controls["chk_clean_event_logs"]) { $controls["chk_clean_event_logs"].IsChecked = $false }
    if ($controls["chk_clean_cleanmgr"]) { $controls["chk_clean_cleanmgr"].IsChecked = $false }
    $controls["chk_deep_dism_repair"].IsChecked = $false

    $controls["chk_deep_dism_resetbase"].IsChecked = $false

    $controls["chk_deep_sfc_compact"].IsChecked = $false

    if ($controls["chk_ui_sound_vista"]) { $controls["chk_ui_sound_vista"].IsChecked = $false }
    if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
    if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
    if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
    Log-Message "Preset applied: Office (OneDrive, Search Indexing, LAN & Accounting Compatibility preserved)" "INFO"

})

$btnPresetGaming.Add_Click({

    foreach ($k in $controls.Keys) { $controls[$k].IsChecked = $true }

    $controls["chk_tb_small_icons"].IsChecked = $false

    $controls["chk_app_xbox"].IsChecked = $false
    if ($controls["chk_app_gamebar_disable"]) { $controls["chk_app_gamebar_disable"].IsChecked = $false }

    $controls["chk_desktop_show_user_folder"].IsChecked = $false

    if ($controls["chk_reloc_documents"]) { $controls["chk_reloc_documents"].IsChecked = $false }
    if ($controls["chk_reloc_desktop"]) { $controls["chk_reloc_desktop"].IsChecked = $false }
        if ($controls["chk_browser_updaters"]) { $controls["chk_browser_updaters"].IsChecked = $true }
if ($controls["chk_srv_pca"]) { $controls["chk_srv_pca"].IsChecked = $true }
    if ($controls["chk_srv_trkwks"]) { $controls["chk_srv_trkwks"].IsChecked = $true }
    if ($controls["chk_srv_iphlpsvc"]) { $controls["chk_srv_iphlpsvc"].IsChecked = $true }
    if ($controls["chk_sec_admin_approval"]) { $controls["chk_sec_admin_approval"].IsChecked = $false }
    if ($controls["chk_wu_license_checks"]) { $controls["chk_wu_license_checks"].IsChecked = $false }
    if ($controls["chk_cloud_onedrive"]) { $controls["chk_cloud_onedrive"].IsChecked = $false }
    if ($controls["chk_srv_ssd_trim"]) { $controls["chk_srv_ssd_trim"].IsChecked = $false }
    if ($controls["chk_clean_event_logs"]) { $controls["chk_clean_event_logs"].IsChecked = $false }
    if ($controls["chk_clean_cleanmgr"]) { $controls["chk_clean_cleanmgr"].IsChecked = $false }
    $controls["chk_deep_dism_repair"].IsChecked = $false

    $controls["chk_deep_dism_resetbase"].IsChecked = $false

    $controls["chk_deep_sfc_compact"].IsChecked = $false

    if ($controls["chk_ui_sound_vista"]) { $controls["chk_ui_sound_vista"].IsChecked = $false }
    if ($controls["chk_ui_region_time_czech"]) { $controls["chk_ui_region_time_czech"].IsChecked = $false }
    if ($controls["chk_ui_lang_keyboards"]) { $controls["chk_ui_lang_keyboards"].IsChecked = $false }
    if ($controls["chk_ui_regional_date_format"]) { $controls["chk_ui_regional_date_format"].IsChecked = $false }
    Log-Message "Preset applied: Gaming (Xbox app, GameBar & LAN Compatibility preserved)" "INFO"

})

# Skip Step Handler

$global:skipStepRequested = $false

$global:activeProcess = $null

$onSkipClick = {

    $global:skipStepRequested = $true

    if ($global:activeProcess -and -not $global:activeProcess.HasExited) {

        try { $global:activeProcess.Kill() } catch {}

    }

    Get-Process cleanmgr, TiWorker, dism, sfc -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

    Log-Message "Skip requested by user. Aborting active operation..." "WARN"

}

if ($btnSkipTop) { $btnSkipTop.Add_Click($onSkipClick) }

if ($btnSkipBottom) { $btnSkipBottom.Add_Click($onSkipClick) }

# Non-Blocking Live Output Process Runner (Single-Threaded Dispatcher Safe)

function Invoke-ProcessWithLiveOutput {

    param (

        [string]$FilePath,

        [string]$Arguments,

        [string]$TaskName,

        [int]$TimeoutSeconds = 300

    )

    $sw = [System.Diagnostics.Stopwatch]::StartNew()

    $psi = New-Object System.Diagnostics.ProcessStartInfo

    $psi.FileName = $FilePath

    $psi.Arguments = $Arguments

    $psi.RedirectStandardOutput = $true

    $psi.RedirectStandardError = $true

    $psi.UseShellExecute = $false

    $psi.CreateNoWindow = $true

    try {
        if ($FilePath -match '(?i)sfc(\.exe)?$') {
            $psi.StandardOutputEncoding = [System.Text.Encoding]::Unicode
            $psi.StandardErrorEncoding  = [System.Text.Encoding]::Unicode
        } else {
            $oemCp = [System.Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage
            $oemEnc = [System.Text.Encoding]::GetEncoding($oemCp)
            $psi.StandardOutputEncoding = $oemEnc
            $psi.StandardErrorEncoding  = $oemEnc
        }
    } catch {}

    $proc = New-Object System.Diagnostics.Process

    $proc.StartInfo = $psi

    $global:activeProcess = $proc

    $global:skipStepRequested = $false

    if ($pbSubTask) { $pbSubTask.Value = 0 }

    if ($txtSubStatus) { $txtSubStatus.Text = "$($TaskName): Running..." }

    $null = $proc.Start()

    while (-not $proc.WaitForExit(100)) {

        if ($global:skipStepRequested) {

            try { $proc.Kill() } catch {}

            if ($TaskName -like "*Cleanmgr*") {

                Get-Process cleanmgr, TiWorker -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

            }

            Log-Message "[$current/$total] [SKIPPED] Skipped: $($TaskName)" "WARN"

            break

        }

        if ($sw.Elapsed.TotalSeconds -gt $TimeoutSeconds) {

            try { $proc.Kill() } catch {}

            if ($TaskName -like "*Cleanmgr*") {

                Get-Process cleanmgr, TiWorker -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

            }

            Log-Message "[$current/$total] [TIMEOUT] Timed out after ${TimeoutSeconds}s: $($TaskName)" "WARN"

            break

        }

        # Drain output synchronously in Dispatcher loop without cross-thread delegate crashes

        while (-not $proc.StandardOutput.EndOfStream -and ($proc.StandardOutput.Peek() -ne -1)) {

            $line = $proc.StandardOutput.ReadLine()

            if ($line) {

                $raw = ($line -replace "`0", "").Trim()

                if ($raw) {

                    if ($raw -match '(\d{1,3}(?:\.\d+)?)\s*%') {

                        $pctVal = [double]$matches[1]

                        if ($pbSubTask) { $pbSubTask.Value = $pctVal }

                        if ($txtSubStatus) { $txtSubStatus.Text = "$($TaskName): $pctVal%" }

                    }

                    if ($raw -notmatch '^\[=+\]$') {

                        Log-Message "[$($TaskName)] $raw" "SUB"

                    }

                }

            }

        }

        $elapsed = $sw.Elapsed.ToString('mm\:ss')

        $loc = $t[$global:currentLang]

        $txtStatus.Text = "$($loc['StatusRunning']) $pct% ($current/$total) | $($TaskName) [$elapsed]"

        [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

    }

    # Drain any remaining lines

    try {

        while (-not $proc.StandardOutput.EndOfStream -and ($proc.StandardOutput.Peek() -ne -1)) {

            $finLine = $proc.StandardOutput.ReadLine()

            if ($finLine) {

                $raw = ($finLine -replace "`0", "").Trim()

                if ($raw -and ($raw -notmatch '^\[=+\]$')) {

                    Log-Message "[$($TaskName)] $raw" "SUB"

                }

            }

        }

    } catch {}

    $sw.Stop()

    if ($pbSubTask) { $pbSubTask.Value = 100 }

    if ($txtSubStatus) { $txtSubStatus.Text = "$($TaskName): Done ($($sw.Elapsed.ToString('mm\:ss')))" }

    $global:activeProcess = $null

}

$btnExitTop.Add_Click({ $window.Close() })

$btnExitBottom.Add_Click({ $window.Close() })

$rebootAction = {
    $confirmMsg = switch ($global:currentLang) {
        "en" { "Are you sure you want to restart your computer now?" }
        "cs" { "Opravdu chcete nyní restartovat počítač?" }
        "ru" { "Вы действительно хотите перезагрузить компьютер прямо сейчас?" }
    }
    $res = [System.Windows.MessageBox]::Show($confirmMsg, "GIN-Win-Optimizer v079 [VladiMIR + AI]", [System.Windows.MessageBoxButton]::YesNo, [System.Windows.MessageBoxImage]::Question)
    if ($res -eq [System.Windows.MessageBoxResult]::Yes) {
        Log-Message "System restart initiated by user. Restarting in 2 seconds..." "WARN"
        Start-Process shutdown.exe -ArgumentList "/r /t 2 /c `"GIN-Win-Optimizer: Reboot requested by user`""
    }
}
if ($btnRebootTop)    { $btnRebootTop.Add_Click($rebootAction) }
if ($btnRebootBottom) { $btnRebootBottom.Add_Click($rebootAction) }

$btnClearLog.Add_Click({

    if ($txtConsoleLog -is [System.Windows.Controls.RichTextBox]) {
        $txtConsoleLog.Document.Blocks.Clear()
    } else {
        $txtConsoleLog.Text = ""
    }

    Log-Message "Terminal log cleared." "INFO"

})

$btnCopyLog.Add_Click({

    $logContent = if ($txtConsoleLog -is [System.Windows.Controls.RichTextBox]) {
        (New-Object System.Windows.Documents.TextRange($txtConsoleLog.Document.ContentStart, $txtConsoleLog.Document.ContentEnd)).Text
    } else {
        $txtConsoleLog.Text
    }

    [System.Windows.Clipboard]::SetText($logContent)

    Log-Message "Log copied to clipboard." "SUCCESS"

})

$btnExportLog.Add_Click({

    $desktopPath = [Environment]::GetFolderPath("Desktop")

    if (Test-Path "D:\MEGA\DOCS\desktop") { $desktopPath = "D:\MEGA\DOCS\desktop" }

    $logFile = Join-Path $desktopPath ("Optimizer_Log_" + (Get-Date -Format "yyyyMMdd_HHmmss") + ".txt")

    $logContent = if ($txtConsoleLog -is [System.Windows.Controls.RichTextBox]) {
        (New-Object System.Windows.Documents.TextRange($txtConsoleLog.Document.ContentStart, $txtConsoleLog.Document.ContentEnd)).Text
    } else {
        $txtConsoleLog.Text
    }

    $logContent | Out-File -FilePath $logFile -Encoding UTF8

    [System.Windows.MessageBox]::Show("Log exported successfully to:`n$logFile", "Export Log", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Information)

})

function Purge-StartMenuLegacyJunk {
    param([string]$Context = "General")
    try {
        $startRoots = @(
            "C:\ProgramData\Microsoft\Windows\Start Menu\Programs",
            "$env:APPDATA\Microsoft\Windows\Start Menu\Programs",
            "C:\Users\Default\AppData\Roaming\Microsoft\Windows\Start Menu\Programs"
        )
        $junkShortcuts = @(
            "Speech Recognition.lnk",
            "Math Input Panel.lnk",
            "Steps Recorder.lnk",
            "Windows Fax and Scan.lnk",
            "Character Map.lnk"
        )
        $purgedCount = 0
        foreach ($root in $startRoots) {
            if (-not (Test-Path $root)) { continue }
            foreach ($fn in @("Accessibility", "Accessories")) {
                $dirPath = Join-Path $root $fn
                if (Test-Path $dirPath) {
                    foreach ($junk in $junkShortcuts) {
                        $found = Get-ChildItem -Path $dirPath -Filter $junk -Recurse -Force -ErrorAction SilentlyContinue
                        if ($found) {
                            $found | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                            $purgedCount++
                        }
                    }
                    $sysTools = Join-Path $dirPath "System Tools"
                    if ((Test-Path $sysTools) -and (Get-ChildItem $sysTools -Force -ErrorAction SilentlyContinue).Count -eq 0) {
                        Remove-Item -Path $sysTools -Force -Recurse -ErrorAction SilentlyContinue
                    }
                    if ($fn -eq "Accessibility") {
                        Remove-Item -Path $dirPath -Force -Recurse -ErrorAction SilentlyContinue
                    }
                    if ($fn -eq "Accessories") {
                        $rem = Get-ChildItem -Path $dirPath -Recurse -File -Force -ErrorAction SilentlyContinue
                        if ($rem.Count -eq 0 -or ($rem | Where-Object { $_.Name -notmatch "(?i)Notepad|Paint|Wordpad|Remote Desktop|Snipping" }).Count -eq 0) {
                            Remove-Item -Path $dirPath -Force -Recurse -ErrorAction SilentlyContinue
                        }
                    }
                }
            }
        }
        if ($purgedCount -gt 0) {
            Log-Message "Purged $purgedCount legacy Start Menu applet shortcut(s) and folders ($Context)." "SUCCESS"
        }
    } catch {}
}

# Execution Engine Action Definition

$executeOptimization = {

    if ($txtStatus) {
        $txtStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#949ba4")
        $txtStatus.FontWeight = [System.Windows.FontWeights]::Normal
    }

    $btnStartTop.IsEnabled = $false

    $btnStartBottom.IsEnabled = $false

    if ($btnSkipTop) { $btnSkipTop.IsEnabled = $true }

    if ($btnSkipBottom) { $btnSkipBottom.IsEnabled = $true }

    if ($btnPresetFast) { $btnPresetFast.IsEnabled = $false }
    $btnSelectAll.IsEnabled = $false

    $btnDeselectAll.IsEnabled = $false

    $btnPresetOffice.IsEnabled = $false

    $btnPresetGaming.IsEnabled = $false

    $actions = [System.Collections.Generic.List[object]]::new()

    $getFixedDriveFreeBytes = {
        $map = @{}
        $total = [int64]0
        try {
            foreach ($drv in [System.IO.DriveInfo]::GetDrives()) {
                if ($drv.DriveType -eq [System.IO.DriveType]::Fixed -and $drv.IsReady) {
                    $free = [int64]$drv.TotalFreeSpace
                    $map[$drv.Name.TrimEnd('\')] = $free
                    $total += $free
                }
            }
        } catch {}
        return @{ Total = $total; Drives = $map }
    }
    $diskSnapshotBefore = & $getFixedDriveFreeBytes

    # 0. Quick System Setup (Computer Name, Description, TimeZone, Region, Locale, Keyboards, DNS, Network, RDP)
    $qsHostname = if ($txtSetupHostname) { $txtSetupHostname.Text.Trim() } else { $origHostname }
    $unifiedName = if ($qsHostname) { $qsHostname } else { $origHostname }
    if ($qsHostname -and ($qsHostname -ne $origHostname)) {
        if ($qsHostname -match '^[a-zA-Z0-9]([a-zA-Z0-9-]{0,13}[a-zA-Z0-9])?$') {
            $actions += @{ Name = "Rename Computer ($origHostname -> $qsHostname)"; Script = {
                Log-Message "Renaming computer from $origHostname to $qsHostname..." "INFO"
                try {
                    Rename-Computer -NewName $qsHostname -Force -ErrorAction Stop
                } catch {
                    try { cmd /c "wmic computersystem where name=`"%COMPUTERNAME%`" call rename name=`"$qsHostname`"" 2>$null | Out-Null } catch {}
                }
                Log-Message "Computer renamed to $qsHostname (reboot required to take full effect)." "SUCCESS"
            }.GetNewClosure() }
        } else {
            Log-Message "Invalid NetBIOS computer name '$qsHostname' (allowed: 1-15 Latin letters, digits, hyphens). Keeping '$origHostname'." "WARN"
            $unifiedName = $origHostname
        }
    }

    $qsDesc = if ($txtSetupDescription -and $txtSetupDescription.Text.Trim()) { $txtSetupDescription.Text.Trim() } else { $unifiedName }
    if ($qsHostname -and ($qsHostname -ne $origHostname) -and ($qsDesc -eq $origDesc)) {
        $qsDesc = $unifiedName
    }
    if ($qsDesc -ne $origDesc) {
        $actions += @{ Name = "Set Computer Description ('$qsDesc')"; Script = {
            Log-Message "Updating computer network description (srvcomment) to '$qsDesc'..." "INFO"
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" -Name "srvcomment" -Value $qsDesc -Type String -Force -ErrorAction SilentlyContinue
            try { cmd /c "net config server /srvcomment:`"$qsDesc`"" 2>$null | Out-Null } catch {}
            $script:origDesc = $qsDesc
            Log-Message "Computer description updated." "SUCCESS"
        }.GetNewClosure() }
    }

    $script:targetThisPcName = $null
    if ($unifiedName) {
        $thisPcClsid = "{20D04FE0-3AEA-1069-A2D8-08002B30309D}"
        $thisPcRegPath = "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\$thisPcClsid"
        $curThisPcName = try { [Microsoft.Win32.Registry]::GetValue($thisPcRegPath, "", $null) } catch { $null }
        $genericPcPattern = '^(?i)(Мой компьютер|Этот компьютер|Компьютер|This PC|My Computer|Computer|Tento počítač|Počítač|@.*)$'
        if ($qsHostname -and ($qsHostname -ne $origHostname)) {
            $script:targetThisPcName = $unifiedName
        } elseif (-not [string]::IsNullOrWhiteSpace($curThisPcName) -and ($curThisPcName.Trim() -notmatch $genericPcPattern)) {
            $script:targetThisPcName = $curThisPcName.Trim()
        } else {
            $script:targetThisPcName = $unifiedName
        }
        $desiredPcName = $script:targetThisPcName
        $actions += @{ Name = "Set 'This PC' Desktop Icon Name to '$desiredPcName'"; Script = {
            Log-Message "Enforcing Desktop 'This PC' icon name to '$desiredPcName' across Explorer & Classes CLSID..." "INFO"
            Set-GinThisPcIconName $desiredPcName
            Log-Message "Desktop 'This PC' icon locked to '$desiredPcName'." "SUCCESS"
        }.GetNewClosure() }
    }

    $qsTz = if ($cmbSetupTimeZone -and $cmbSetupTimeZone.SelectedItem) { [string]$cmbSetupTimeZone.SelectedItem.Tag } else { "KEEP" }
    if ($qsTz -and $qsTz -ne "KEEP") {
        $actions += @{ Name = "Set TimeZone ($qsTz)"; Script = {
            Log-Message "Setting TimeZone to $qsTz..." "INFO"
            try { tzutil.exe /s "$qsTz" 2>$null | Out-Null } catch {}
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" -Name "DynamicDaylightTimeDisabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Log-Message "TimeZone set to $qsTz with Auto-DST." "SUCCESS"
        }.GetNewClosure() }
    }

    if ($chkSetupNtpSync -and $chkSetupNtpSync.IsChecked) {
        $actions += @{ Name = "Sync System Time (NTP)"; Script = {
            Log-Message "Enabling W32Time service & synchronizing system clock..." "INFO"
            try { Set-Service -Name "W32Time" -StartupType Automatic -ErrorAction SilentlyContinue } catch {}
            try { Start-Service -Name "W32Time" -ErrorAction SilentlyContinue } catch {}
            try { w32tm.exe /resync /force 2>$null | Out-Null } catch {}
            Log-Message "System time synchronized." "SUCCESS"
        }}
    }

    $qsReg = if ($cmbSetupRegion -and $cmbSetupRegion.SelectedItem) { [string]$cmbSetupRegion.SelectedItem.Tag } else { "KEEP" }
    if ($qsReg -and $qsReg -ne "KEEP" -and $qsReg.Contains("|")) {
        $regParts = $qsReg.Split("|")
        $rCode = $regParts[0]; $rNation = $regParts[1]
        $actions += @{ Name = "Set System Region ($rCode)"; Script = {
            Log-Message "Setting system Geo/Region to $rCode (Nation=$rNation)..." "INFO"
            New-Item -Path "HKCU:\Control Panel\International\Geo" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Control Panel\International\Geo" -Name "Nation" -Value $rNation -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\International\Geo" -Name "Name" -Value $rCode -Type String -Force -ErrorAction SilentlyContinue
            Log-Message "System Region set to $rCode." "SUCCESS"
        }.GetNewClosure() }
    }

    $qsLoc = if ($cmbSetupLocale -and $cmbSetupLocale.SelectedItem) { [string]$cmbSetupLocale.SelectedItem.Tag } else { "KEEP" }
    if ($qsLoc -and $qsLoc -ne "KEEP") {
        $actions += @{ Name = "Set Regional Date/Time Formats ($qsLoc)"; Script = {
            Log-Message "Applying regional format '$qsLoc'..." "INFO"
            try { Set-Culture $qsLoc -ErrorAction SilentlyContinue } catch {}
            $intl = "HKCU:\Control Panel\International"
            New-Item -Path $intl -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $intl -Name "LocaleName" -Value $qsLoc -Type String -Force -ErrorAction SilentlyContinue
            if ($qsLoc -eq "ru-RU" -or $qsLoc -eq "cs-CZ") {
                Set-ItemProperty -Path $intl -Name "sShortDate" -Value "dd.MM.yyyy" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "sShortTime" -Value "HH:mm" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "sTimeFormat" -Value "HH:mm:ss" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "iFirstDayOfWeek" -Value "0" -Type String -Force -ErrorAction SilentlyContinue
            } elseif ($qsLoc -eq "en-GB") {
                Set-ItemProperty -Path $intl -Name "sShortDate" -Value "dd/MM/yyyy" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "sShortTime" -Value "HH:mm" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "sTimeFormat" -Value "HH:mm:ss" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $intl -Name "iFirstDayOfWeek" -Value "0" -Type String -Force -ErrorAction SilentlyContinue
            }
            Log-Message "Regional format '$qsLoc' applied." "SUCCESS"
        }.GetNewClosure() }
    }

    $qsKb = if ($cmbSetupKeyboards -and $cmbSetupKeyboards.SelectedItem) { [string]$cmbSetupKeyboards.SelectedItem.Tag } else { "KEEP" }
    if ($qsKb -and $qsKb -ne "KEEP") {
        $actions += @{ Name = "Configure Keyboard Layouts ($qsKb)"; Script = {
            Log-Message "Configuring keyboard layouts ($qsKb)..." "INFO"
            try {
                $newList = New-Object System.Collections.Generic.List[Microsoft.InternationalSettings.Commands.WinUserLanguage]
                if ($qsKb -eq "EN_CZ_RU") {
                    $newList.Add((New-WinUserLanguage "en-US"))
                    $newList.Add((New-WinUserLanguage "cs-CZ"))
                    $newList.Add((New-WinUserLanguage "ru-RU"))
                    $defTip = "0409:00000409"
                } elseif ($qsKb -eq "CZ_EN_RU") {
                    $newList.Add((New-WinUserLanguage "cs-CZ"))
                    $newList.Add((New-WinUserLanguage "en-US"))
                    $newList.Add((New-WinUserLanguage "ru-RU"))
                    $defTip = "0405:00000405"
                } else {
                    $newList.Add((New-WinUserLanguage "en-US"))
                    $newList.Add((New-WinUserLanguage "ru-RU"))
                    $defTip = "0409:00000409"
                }
                Set-WinUserLanguageList -LanguageList $newList -Force -ErrorAction SilentlyContinue
                Set-WinDefaultInputMethodOverride -InputTip $defTip -ErrorAction SilentlyContinue
            } catch {}
            Log-Message "Keyboard layouts ($qsKb) applied." "SUCCESS"
        }.GetNewClosure() }
    }

    $qsDns = if ($cmbSetupDns -and $cmbSetupDns.SelectedItem) { [string]$cmbSetupDns.SelectedItem.Tag } else { "KEEP" }
    if ($qsDns -eq "CUSTOM" -and $txtSetupCustomDns) {
        $qsDns = $txtSetupCustomDns.Text.Trim()
    }
    if ($qsDns -and $qsDns -ne "KEEP" -and $qsDns -ne "CUSTOM") {
        $dnsArr = @($qsDns.Split(",") | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^\d{1,3}(\.\d{1,3}){3}$' })
        if ($dnsArr.Count -gt 0) {
            $dnsDisplay = $dnsArr -join ", "
            $actions += @{ Name = "Set DNS Servers ($dnsDisplay)"; Script = {
                Log-Message "Applying DNS ($dnsDisplay) on active physical adapters..." "INFO"
                try {
                    $adapters = Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' -and $_.InterfaceDescription -notmatch 'Virtual|VPN|Loopback|TAP|Tailscale|ZeroTier' }
                    foreach ($ad in $adapters) {
                        Set-DnsClientServerAddress -InterfaceIndex $ad.ifIndex -ServerAddresses $dnsArr -ErrorAction SilentlyContinue
                    }
                } catch {}
                Log-Message "DNS ($dnsDisplay) applied." "SUCCESS"
            }.GetNewClosure() }
        }
    }

    $qsFont = if ($cmbSetupFont -and $cmbSetupFont.SelectedItem) { [string]$cmbSetupFont.SelectedItem.Tag } else { "KEEP" }
    $qsFontSize = if ($cmbSetupFontSize -and $cmbSetupFontSize.SelectedItem) { [string]$cmbSetupFontSize.SelectedItem.Tag } else { "KEEP" }
    $script:customTextScaleFactor = $null
    if ($qsFontSize -and $qsFontSize -ne "KEEP") {
        $script:customTextScaleFactor = [Math]::Max(100, [Math]::Min(225, [int][Math]::Round([double]$qsFontSize * 100.0 / 9.5)))
    }
    if (($qsFont -and $qsFont -ne "KEEP") -or ($qsFontSize -and $qsFontSize -ne "KEEP")) {
        $fIconPt = if ($qsFontSize -and $qsFontSize -ne "KEEP") { [double]$qsFontSize } else { 10.0 }
        $fCapPt  = $fIconPt + 1.0
        $fScale  = if ($script:customTextScaleFactor) { $script:customTextScaleFactor } else { 110 }
        $fLabel  = if ($qsFont -and $qsFont -ne "KEEP") { $qsFont } else { "Current Font" }
        $actions += @{ Name = "Set System UI & Explorer Font ($fLabel, ${fIconPt}pt / ${fScale}%)"; Script = {
            $wmPath = "HKCU:\Control Panel\Desktop\WindowMetrics"
            if (-not (Test-Path $wmPath)) { New-Item -Path $wmPath -Force -ErrorAction SilentlyContinue | Out-Null }
            $targetFont = $qsFont
            if (-not $targetFont -or $targetFont -eq "KEEP") {
                $targetFont = "Segoe UI"
                try {
                    $curIconBytes = (Get-ItemProperty -Path $wmPath -Name "IconFont" -ErrorAction SilentlyContinue).IconFont
                    if ($curIconBytes -and $curIconBytes.Length -ge 32) {
                        $rawFace = [System.Text.Encoding]::Unicode.GetString($curIconBytes, 28, [Math]::Min(64, $curIconBytes.Length - 28))
                        $nullIdx = $rawFace.IndexOf([char]0)
                        if ($nullIdx -gt 0) { $rawFace = $rawFace.Substring(0, $nullIdx) }
                        if ($rawFace.Trim()) { $targetFont = $rawFace.Trim() }
                    }
                } catch {}
            }
            $regDpi = 96
            try {
                $adpi = (Get-ItemProperty -Path $wmPath -Name "AppliedDPI" -ErrorAction SilentlyContinue).AppliedDPI
                if ($adpi -and [int]$adpi -ge 96) { $regDpi = [int]$adpi }
            } catch {}
            $effDpi = try { [GinNative.Win32Desktop]::GetSystemDpi($regDpi) } catch { $regDpi }
            Log-Message "Applying live DPI-aware system & Explorer font: $targetFont (${fIconPt}pt @ ${effDpi} DPI, TextScale ${fScale}%, Titles ${fCapPt}pt)..." "INFO"
            try {
                [GinNative.Win32Desktop]::ApplyLiveFonts($targetFont, $fIconPt, $fCapPt, $effDpi)
            } catch {}
            $iconBytes = [GinNative.Win32Desktop]::BuildLogFont($targetFont, $fIconPt, $effDpi, 400)
            $capBytes  = [GinNative.Win32Desktop]::BuildLogFont($targetFont, $fCapPt, $effDpi, 400)
            Set-ItemProperty -Path $wmPath -Name "IconFont"      -Value $iconBytes -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wmPath -Name "CaptionFont"   -Value $capBytes  -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wmPath -Name "SmCaptionFont" -Value $iconBytes -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wmPath -Name "MenuFont"      -Value $iconBytes -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wmPath -Name "StatusFont"    -Value $iconBytes -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $wmPath -Name "MessageFont"   -Value $iconBytes -Type Binary -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothing" -Value "2" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue
            if ($qsFontSize -and $qsFontSize -ne "KEEP") {
                New-Item -Path "HKCU:\Software\Microsoft\Accessibility" -Force -ErrorAction SilentlyContinue | Out-Null
                Set-ItemProperty -Path "HKCU:\Software\Microsoft\Accessibility" -Name "TextScaleFactor" -Value $fScale -Type DWord -Force -ErrorAction SilentlyContinue
                Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                    $uAcc = "Registry::HKEY_USERS\$($_.PSChildName)\Software\Microsoft\Accessibility"
                    if (-not (Test-Path $uAcc)) { New-Item -Path $uAcc -Force -ErrorAction SilentlyContinue | Out-Null }
                    Set-ItemProperty -Path $uAcc -Name "TextScaleFactor" -Value $fScale -Type DWord -Force -ErrorAction SilentlyContinue
                }
            }
            Log-Message "Font '$targetFont' (${fIconPt}pt / ${fScale}%) applied live to Win32 & File Explorer." "SUCCESS"
        }.GetNewClosure() }
    }

    if ($chkSetupNetPrivate -and $chkSetupNetPrivate.IsChecked) {
        $actions += @{ Name = "Set Network Private + SMB Discovery"; Script = {
            Log-Message "Setting active network profiles to Private & enabling LAN/SMB discovery..." "INFO"
            try { Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { $_.NetworkCategory -ne 'Private' } | Set-NetConnectionProfile -NetworkCategory Private -ErrorAction SilentlyContinue } catch {}
            try { netsh advfirewall firewall set rule group="Network Discovery" new enable=Yes 2>$null | Out-Null } catch {}
            try { netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes 2>$null | Out-Null } catch {}
            New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "AllowInsecureGuestAuth" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "RequireSecuritySignature" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Private network & SMB discovery enabled." "SUCCESS"
        }}
    }

    if ($chkSetupRdp -and $chkSetupRdp.IsChecked) {
        $actions += @{ Name = "Enable Remote Desktop (RDP 3389)"; Script = {
            Log-Message "Enabling Remote Desktop (RDP) & Windows Firewall rule..." "INFO"
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            try { Enable-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue } catch {}
            try { netsh advfirewall firewall set rule group="remote desktop" new enable=Yes 2>$null | Out-Null } catch {}
            Log-Message "Remote Desktop (RDP) enabled on port 3389." "SUCCESS"
        }}
    }

    # 1. Privacy & Telemetry

    if ($controls["chk_telem_diagtrack"].IsChecked) {

        $actions += @{ Name = "Disable DiagTrack Service"; Script = {

            Stop-Service -Name "DiagTrack" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "DiagTrack" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\DiagTrack" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_dmwappush"].IsChecked) {

        $actions += @{ Name = "Disable dmwappushservice"; Script = {

            Stop-Service -Name "dmwappushservice" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "dmwappushservice" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\dmwappushservice" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_wer"].IsChecked) {

        $actions += @{ Name = "Disable Windows Error Reporting (WerSvc)"; Script = {

            Stop-Service -Name "WerSvc" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "WerSvc" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\WerSvc" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_allow_telem"].IsChecked) {

        $actions += @{ Name = "Disable Telemetry via Policies"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "AllowTelemetry" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "MaxTelemetryAllowed" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_ad_id"].IsChecked) {

        $actions += @{ Name = "Disable Advertising ID"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -Name "DisabledByGroupPolicy" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_inking"].IsChecked) {

        $actions += @{ Name = "Disable Inking & Typing Personalization"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\InputPersonalization" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\InputPersonalization" -Name "RestrictImplicitInkCollection" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\InputPersonalization\TrainedDataStore" -Name "HarvestContacts" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_activity"].IsChecked) {

        $actions += @{ Name = "Disable Activity History & Timeline"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "UploadUserActivities" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_location"].IsChecked) {

        $actions += @{ Name = "Disable Geolocation & Sensor Service"; Script = {

            Stop-Service -Name "lfsvc" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "lfsvc" -StartupType Disabled -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Name "DisableLocation" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Name "DisableWindowsLocationProvider" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" -Name "DisableLocationScripting" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" -Name "LetAppsAccessLocation" -Value 2 -Type DWord -ErrorAction SilentlyContinue

            $locConsentPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location",
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"
            )
            Get-ChildItem "Registry::HKEY_USERS" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match "^S-1-5-21-.*(?<!_Classes)$" } | ForEach-Object {
                $locConsentPaths += "Registry::HKEY_USERS\$($_.PSChildName)\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location"
            }
            foreach ($lp in ($locConsentPaths | Select-Object -Unique)) {
                New-Item -Path $lp -Force -ErrorAction SilentlyContinue | Out-Null
                Set-ItemProperty -Path $lp -Name "Value" -Value "Deny" -Type String -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $lp -Name "ShowGlobalPrompts" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            }

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Location" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.Location" -Name "Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_feedback"].IsChecked) {

        $actions += @{ Name = "Disable Feedback Surveys"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Siuf\Rules" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Siuf\Rules" -Name "NumberOfSIUFInPeriod" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -Name "DoNotShowFeedbackNotifications" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_telem_tasks"].IsChecked) {

        $actions += @{ Name = "Disable CEIP & Telemetry Scheduled Tasks"; Script = {

            $tasks = @(

                "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",

                "\Microsoft\Windows\Application Experience\ProgramDataUpdater",

                "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",

                "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",

                "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"

            )

            foreach ($t in $tasks) {

                schtasks.exe /change /tn "$t" /disable 2>$null | Out-Null

            }

        }}

    }

    if ($controls["chk_telem_cortana"].IsChecked) {

        $actions += @{ Name = "Completely Uninstall & Purge Cortana Assistant"; Script = {

            Log-Message "Completely removing Cortana package and disabling assistant..." "INFO"
            Stop-Process -Name "Cortana" -Force -ErrorAction SilentlyContinue
            Get-AppxPackage -AllUsers -Name "*Microsoft.549981C3F5F10*" -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
            Get-AppxPackage -AllUsers -Name "*Cortana*" -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.PackageName -like "*Cortana*" -or $_.PackageName -like "*549981C3F5F10*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortana" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCortanaAboveLock" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "CortanaConsent" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "CanCortanaBeOrganized" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_net_wifi_privacy"].IsChecked) {
        $actions += @{ Name = "Disable Wi-Fi Random MAC & Hotspot 2.0 Online Sign-Up"; Script = {
            Log-Message "Disabling Wi-Fi MAC Randomization and Hotspot 2.0 Online Sign-Up..." "INFO"
            New-Item -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\Anonymization" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\Anonymization" -Name "EnableRandomization" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\Anonymization" -Name "EnableAnonymization" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            $wlanInterfaces = Get-ChildItem -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\Interfaces" -ErrorAction SilentlyContinue
            if ($wlanInterfaces) {
                foreach ($iface in $wlanInterfaces) {
                    Set-ItemProperty -Path $iface.PSPath -Name "RandomMacState" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                }
            }

            New-Item -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\AnqpCache" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\WlanSvc\AnqpCache" -Name "OsuRegistrationStatus" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            try {
                $profiles = netsh.exe wlan show profiles 2>$null | Select-String "All User Profile\s*:\s*(.*)$" | ForEach-Object { $_.Matches[0].Groups[1].Value.Trim() }
                foreach ($p in $profiles) {
                    if ($p) { netsh.exe wlan set profileparameter name="$p" randomization=disabled 2>$null | Out-Null }
                }
            } catch {}
            Log-Message "Wi-Fi Random Hardware Addresses & Hotspot 2.0 Online Sign-Up disabled." "SUCCESS"
        }}
    }

    # 2. Security & UAC

        if ($controls["chk_sec_uac_quiet"].IsChecked) {
        $actions += @{ Name = "Total Zero-UAC: Disable UAC Completely (EnableLUA=0, Slider to Zero, Never Notify)"; Script = {
            $sysPol = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
            if (-not (Test-Path $sysPol)) { New-Item -Path $sysPol -Force -ErrorAction SilentlyContinue | Out-Null }
            Set-ItemProperty -Path $sysPol -Name "EnableLUA" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorAdmin" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorUser" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "PromptOnSecureDesktop" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "FilterAdministratorToken" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "EnableInstallerDetection" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "ValidateAdminCodeSignatures" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $sysPol -Name "EnableLinkedConnections" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Total Zero-UAC applied: EnableLUA=0, ConsentPromptBehaviorAdmin=0, ConsentPromptBehaviorUser=0, PromptOnSecureDesktop=0, FilterAdministratorToken=0 (Slider at absolute zero)." "SUCCESS"
        }}
    }

    if ($controls["chk_sec_admin_approval"].IsChecked) {

        $actions += @{ Name = "Enable Admin Approval Mode"; Script = {

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "FilterAdministratorToken" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sec_smartscreen"].IsChecked) {

        $actions += @{ Name = "Disable SmartScreen Filter"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableSmartScreen" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AppHost" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\AppHost" -Name "EnableWebContentEvaluation" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sec_open_file_warning"].IsChecked) {

        $actions += @{ Name = "Disable Open File Security Warning"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Associations" -Name "LowRiskFileTypes" -Value ".exe;.bat;.cmd;.ps1;.vbs;.msi;.reg;.zip;.rar;.7z;" -Type String -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sec_defender_exclusions"].IsChecked) {
        $actions += @{ Name = "Configure Windows Defender High-Performance Exclusions"; Script = {
            Log-Message "Configuring Windows Defender performance path and process exclusions..." "INFO"
            $defPaths = @(
                "\\s.gincz.com\soft",
                "\\s.gincz.com\user",
                "\\s.gincz.com\Storage",
                "\\p.gincz.com\soft",
                "\\152.53.182.222\soft",
                "\\152.53.182.222\storage",
                "D:\UTIL",
                "C:\UTIL",
                "D:\AI",
                "D:\MEGA",
                "C:\GIN-Agent",
                "C:\GIN-Agent-PC",
                "C:\Program Files\GIN-Agent",
                "C:\Program Files\GIN-Desktop",
                "C:\ProgramData\GIN-Agent",
                "C:\ProgramData\GIN-Desktop",
                "C:\GIN-Desktop",
                "C:\Program Files\RustDesk",
                "C:\ProgramData\RustDesk"
            )
            $cadPaths = @(
                "C:\Program Files\Autodesk",
                "C:\Program Files (x86)\Autodesk",
                "C:\Program Files\Common Files\Autodesk Shared",
                "C:\Program Files (x86)\Common Files\Autodesk Shared",
                "C:\Program Files (x86)\Common Files\Macrovision Shared",
                "C:\ProgramData\Autodesk",
                "C:\ProgramData\FLEXlm",
                "C:\Autodesk",
                "C:\Program Files\Graphisoft",
                "C:\Program Files\CodeMeter",
                "C:\Program Files\WIBU-SYSTEMS"
            )
            foreach ($cp in $cadPaths) {
                if (Test-Path -LiteralPath $cp) { $defPaths += $cp }
            }
            foreach ($dp in $defPaths) {
                try {
                    Add-MpPreference -ExclusionPath $dp -ErrorAction SilentlyContinue
                } catch {}
            }

            $defProcs = @("git.exe", "MEGAsync.exe", "Telegram.exe", "brave.exe", "RustDesk.exe", "teraboxunite.exe", "GIN-Agent.exe", "GIN-Desktop.exe", "xray.exe", "sing-box.exe", "tun2socks.exe")
            if ((Test-Path "C:\Program Files\Autodesk") -or (Test-Path "C:\Autodesk") -or (Test-Path "C:\Program Files\Graphisoft")) {
                $defProcs += @("acad.exe", "3dsmax.exe", "Revit.exe", "Archicad.exe", "AdskLicensingService.exe", "FNPLicensingService.exe", "lmgrd.exe", "adskflex.exe", "CodeMeter.exe", "CmWebAdmin.exe")
            }
            foreach ($dproc in $defProcs) {
                try {
                    Add-MpPreference -ExclusionProcess $dproc -ErrorAction SilentlyContinue
                } catch {}
            }
            Log-Message "Windows Defender high-performance exclusions configured successfully." "SUCCESS"
        }}
    }

    # 3. Cloud & Consumer

    if ($controls["chk_cloud_onedrive"].IsChecked) {

        $actions += @{ Name = "Uninstall Microsoft OneDrive"; Script = {

            Stop-Process -Name "OneDrive" -Force -ErrorAction SilentlyContinue

            $oneDriveSetup = "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"

            if (-not (Test-Path $oneDriveSetup)) { $oneDriveSetup = "$env:SystemRoot\System32\OneDriveSetup.exe" }

            if (Test-Path $oneDriveSetup) {

                Start-Process $oneDriveSetup -ArgumentList "/uninstall" -Wait -WindowStyle Hidden -ErrorAction SilentlyContinue

            }

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive" -Name "DisableFileSyncNGSC" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_cloud_settings_sync"].IsChecked) {

        $actions += @{ Name = "Disable Settings Cloud Sync"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync" -Name "DisableSettingSync" -Value 2 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\SettingSync" -Name "DisableSettingSyncUserOverride" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_cloud_bing_search"].IsChecked) {

        $actions += @{ Name = "Disable Bing Search in Start Menu"; Script = {

            New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "CortanaConsent" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_cloud_spotlight"].IsChecked) {

        $actions += @{ Name = "Disable Windows Spotlight"; Script = {

            New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\CloudContent" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsSpotlightFeatures" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\CloudContent" -Name "DisableSpotlightCollectionOnDesktop" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_cloud_consumer_features"].IsChecked) {

        $actions += @{ Name = "Block Auto-Install of Sponsored Apps"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" -Name "DisableWindowsConsumerFeatures" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    # 4. Microsoft Edge

    if ($controls["chk_edge_background"].IsChecked) {

        $actions += @{ Name = "Prevent Edge Background Processes"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "BackgroundModeEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_startup_boost"].IsChecked) {

        $actions += @{ Name = "Disable Edge Startup Boost"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "StartupBoostEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_telemetry"].IsChecked) {

        $actions += @{ Name = "Disable Edge Telemetry & Shopping"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "MetricsReportingEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "EdgeShoppingAssistantEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "UserFeedbackAllowed" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_sidebar"].IsChecked) {

        $actions += @{ Name = "Disable Edge Sidebar & Hubs"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "HubsSidebarEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_prelaunch"].IsChecked) {

        $actions += @{ Name = "Disable Edge Prelaunch at Boot"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\MicrosoftEdge\Main" -Name "AllowPrelaunch" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_first_run"].IsChecked) {

        $actions += @{ Name = "Prevent Edge First Run Experience"; Script = {

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Edge" -Name "HideFirstRunExperience" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_edge_unpin"].IsChecked) {
        $actions += @{ Name = "Unpin Edge & Internet Explorer from Taskbar"; Script = {
            # 0. Deploy empty PinList LayoutModification to permanently prevent Windows from auto-pinning Edge
            try {
                $layoutXml = "<?xml version=`"1.0`" encoding=`"utf-8`"?>`r`n<LayoutModificationTemplate xmlns=`"http://schemas.microsoft.com/Start/2014/LayoutModification`" xmlns:defaultlayout=`"http://schemas.microsoft.com/Start/2014/FullDefaultLayout`" xmlns:start=`"http://schemas.microsoft.com/Start/2014/StartLayout`" xmlns:taskbar=`"http://schemas.microsoft.com/Start/2014/TaskbarLayout`" Version=`"1`">`r`n  <CustomTaskbarLayoutCollection PinListPlacement=`"Replace`">`r`n    <defaultlayout:TaskbarLayout>`r`n      <taskbar:TaskbarPinList />`r`n    </defaultlayout:TaskbarLayout>`r`n  </CustomTaskbarLayoutCollection>`r`n</LayoutModificationTemplate>"
                $layoutPaths = @(
                    "$env:LOCALAPPDATA\Microsoft\Windows\Shell\LayoutModification.xml",
                    "C:\Users\Default\AppData\Local\Microsoft\Windows\Shell\LayoutModification.xml"
                )
                foreach ($lp in $layoutPaths) {
                    $ldir = [System.IO.Path]::GetDirectoryName($lp)
                    if (-not (Test-Path $ldir)) { New-Item -Path $ldir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
                    [System.IO.File]::WriteAllText($lp, $layoutXml, [System.Text.Encoding]::UTF8)
                }
            } catch {}

            # 1. AppsFolder COM unpin for modern Edge, Edge Spartan & UWP apps
            try {
                $ruUnpin = [char]0x043E + [char]0x0442 + [char]0x043A + [char]0x0440 + [char]0x0435 + [char]0x043F + [char]0x0438 + [char]0x0442 + [char]0x044C
                $ruPanel = [char]0x043F + [char]0x0430 + [char]0x043D + [char]0x0435 + [char]0x043B
                $appsFolder = (New-Object -ComObject Shell.Application).NameSpace("shell:::{4234d49b-0245-4df3-b780-3893943456e1}")
                if ($appsFolder) {
                    foreach ($item in $appsFolder.Items()) {
                        if ($item.Name -like "*Edge*" -or $item.Path -like "*Edge*" -or $item.Path -like "*iexplore*" -or $item.Name -like "*Internet Explorer*") {
                            foreach ($verb in $item.Verbs()) {
                                $cleanVerb = ($verb.Name -replace "&", "").Trim()
                                if (($cleanVerb -match "(?i)unpin.*taskbar") -or ($cleanVerb -match "(?i)odepnout.*panel") -or ($cleanVerb -match "$ruUnpin.*$ruPanel")) {
                                    $verb.DoIt()
                                }
                            }
                        }
                    }
                }
            } catch {}

            # 2. Remove any pinned .lnk shortcuts from TaskBar and StartMenu
            $tbPaths = @(
                "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar",
                "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch\User Pinned\StartMenu",
                "$env:APPDATA\Microsoft\Internet Explorer\Quick Launch",
                "C:\Users\Default\AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar"
            )
            foreach ($p in $tbPaths) {
                if (Test-Path $p) {
                    Get-ChildItem -Path $p -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {
                        $_.Name -like "*Internet Explorer*" -or $_.Name -like "*iexplore*" -or $_.Name -like "*Edge*"
                    } | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
                }
            }
            # 3. Clean desktop shortcuts
            $dtPaths = @(
                [Environment]::GetFolderPath('Desktop'),
                "$env:PUBLIC\Desktop",
                "D:\DOCS\desktop",
                "D:\MEGA\DOCS\desktop"
            )
            foreach ($p in $dtPaths) {
                if ($p -and (Test-Path $p)) {
                    Get-ChildItem -Path $p -Force -ErrorAction SilentlyContinue | Where-Object {
                        $_.Name -like "*Internet Explorer*" -or $_.Name -like "*iexplore*" -or $_.Name -like "*Edge*"
                    } | Remove-Item -Force -ErrorAction SilentlyContinue
                }
            }
            # 4. Enforce native policies to block Edge & IE shortcuts and reinstallations
            $edgeCmds = @(
                'add "HKLM\SOFTWARE\Policies\Microsoft\Internet Explorer\Main" /v "NotifyDisableIEOptions" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" /v "{871C5380-42A0-1069-A2EA-08002B30309D}" /t REG_DWORD /d 1 /f',
                'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\ClassicStartMenu" /v "{871C5380-42A0-1069-A2EA-08002B30309D}" /t REG_DWORD /d 1 /f',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "DoNotCreateTaskbarShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Edge" /v "DoNotCreateDesktopShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v "CreateDesktopShortcutDefault" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v "DoNotCreateTaskbarShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\EdgeUpdate" /v "DoNotCreateDesktopShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "CreateDesktopShortcutDefault" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "DoNotCreateTaskbarShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\EdgeUpdate" /v "DoNotCreateDesktopShortcut" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" /v "DisableEdgeDesktopShortcutCreation" /t REG_DWORD /d 1 /f /reg:64'
            )
            foreach ($cmd in $edgeCmds) {
                $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
                cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
                if ([Environment]::Is64BitOperatingSystem) {
                    cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
                }
            }
        }}
    }

    if ($controls["chk_browser_updaters"].IsChecked) {
        $actions += @{ Name = "Disable Browser Background Updaters (CentBrowser, Brave, Firefox — Reversible)"; Script = {
            Log-Message "Disabling background updaters for CentBrowser, Brave, and Firefox (preserving updater folders)..." "INFO"

            # 1. Stop running updater processes for Brave & CentBrowser (and Firefox updater.exe if running)
            foreach ($p in @("BraveUpdate", "CentBrowserUpdate", "opera_autoupdate")) {
                Get-Process -Name $p -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
            }
            Get-CimInstance Win32_Process -Filter "Name='updater.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
                if ($_.ExecutablePath -match "Firefox|Mozilla") {
                    Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
                }
            }

            # 2. Disable ONLY CentBrowser, Brave, and Firefox updater services (reversible, state saved in backup)
            $updServices = @(
                "brave", "bravem", "BraveElevationService",
                "CentBrowserUpdate", "CentBrowserElevationService",
                "MozillaMaintenance",
                "OperaBrowserAssistant"
            )
            foreach ($s in $updServices) {
                if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
                    Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $s -StartupType Disabled -ErrorAction SilentlyContinue
                    sc.exe config $s start= disabled 2>$null | Out-Null
                    Log-Message "Disabled browser updater service: $s" "SUCCESS"
                }
            }

            # 3. Disable (do NOT delete) ONLY CentBrowser, Brave, and Firefox scheduled updater tasks
            $updTaskPatterns = @(
                "BraveUpdate*",
                "CentBrowserUpdate*",
                "Firefox Default Browser Agent*",
                "*Mozilla*Maintenance*",
                "Opera scheduled Autoupdate*",
                "Opera GX scheduled Autoupdate*",
                "Opera scheduled assistant Autoupdate*"
            )
            foreach ($pat in $updTaskPatterns) {
                Get-ScheduledTask -TaskName $pat -ErrorAction SilentlyContinue | ForEach-Object {
                    try {
                        Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction Stop | Out-Null
                        Log-Message "Disabled browser updater task (reversible): $($_.TaskName)" "SUCCESS"
                    } catch {
                        Log-Message "Failed to disable task $($_.TaskName): $($_.Exception.Message)" "WARN"
                    }
                }
            }

            # 4. Apply reversible Registry policies (Update folders are strictly preserved)
            $regPolicies = @(
                "HKLM:\SOFTWARE\Policies\BraveSoftware\Update",
                "HKLM:\SOFTWARE\Policies\CentBrowser\Update"
            )
            foreach ($rp in $regPolicies) {
                if (-not (Test-Path $rp)) { New-Item -Path $rp -Force -ErrorAction SilentlyContinue | Out-Null }
                Set-ItemProperty -Path $rp -Name "UpdateDefault" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $rp -Name "AutoUpdateCheckPeriodMinutes" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            }

            $ffPol = "HKLM:\SOFTWARE\Policies\Mozilla\Firefox"
            if (-not (Test-Path $ffPol)) { New-Item -Path $ffPol -Force -ErrorAction SilentlyContinue | Out-Null }
            Set-ItemProperty -Path $ffPol -Name "DisableAppUpdate" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            $opPol = "HKLM:\SOFTWARE\Policies\Opera Software"
            if (-not (Test-Path $opPol)) { New-Item -Path $opPol -Force -ErrorAction SilentlyContinue | Out-Null }
            Set-ItemProperty -Path $opPol -Name "AutoUpdate" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Browser updater policies applied for CentBrowser, Brave, and Firefox (folders preserved)." "SUCCESS"
        }}
    }

    # 5. Explorer, Desktop, Taskbar & Start Menu (Dism++ Tweaks)

    # Relocate Documents to D:\DOCS
    if ($controls["chk_reloc_documents"] -and $controls["chk_reloc_documents"].IsChecked) {
        $actions += @{
            Name = "Relocate Documents Folder to D:\DOCS"
            Script = {
                Log-Message "Starting Documents relocation to D:\DOCS..." "INFO"
                try {
                    if (-not (Test-Path "D:\")) {
                        Log-Message "Drive D:\ does not exist! Documents relocation skipped safely." "WARN"
                        return
                    }
                    $targetDocs = "D:\DOCS"
                    if (-not (Test-Path $targetDocs)) {
                        [System.IO.Directory]::CreateDirectory($targetDocs) | Out-Null
                    }
                    $currDocs = [Environment]::GetFolderPath('MyDocuments')
                    if (-not $currDocs -or -not (Test-Path $currDocs)) {
                        try {
                            $currDocs = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -ErrorAction SilentlyContinue).Personal
                            if ($currDocs) { $currDocs = [Environment]::ExpandEnvironmentVariables($currDocs) }
                        } catch {}
                    }
                    if ($currDocs -and (Test-Path $currDocs) -and ($currDocs.TrimEnd('\') -ne $targetDocs.TrimEnd('\'))) {
                        Log-Message "Migrating existing Documents files from '$currDocs' to '$targetDocs'..." "INFO"
                        Get-ChildItem -Path $currDocs -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
                            try {
                                Move-Item -Path $_.FullName -Destination $targetDocs -Force -ErrorAction SilentlyContinue
                            } catch {
                                try { Copy-Item -Path $_.FullName -Destination $targetDocs -Recurse -Force -ErrorAction SilentlyContinue } catch {}
                            }
                        }
                    }
                    $usfKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
                    $sfKey  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders'
                    if (-not (Test-Path $usfKey)) { New-Item -Path $usfKey -Force | Out-Null }
                    if (-not (Test-Path $sfKey))  { New-Item -Path $sfKey -Force | Out-Null }
                    Set-ItemProperty -Path $usfKey -Name "Personal" -Value $targetDocs -Type ExpandString -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $usfKey -Name "{F42EE2D3-909F-4907-8871-4C22FC0BF756}" -Value $targetDocs -Type ExpandString -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $sfKey -Name "Personal" -Value $targetDocs -Type String -Force -ErrorAction SilentlyContinue
                    Remove-Item -Path (Join-Path $targetDocs "desktop.ini") -Force -ErrorAction SilentlyContinue
                    try {
                        $regApp = 'HKLM:\SOFTWARE\GIN-Win-Optimizer'
                        if (-not (Test-Path $regApp)) { New-Item -Path $regApp -Force | Out-Null }
                        Set-ItemProperty -Path $regApp -Name "Documents_Path" -Value $targetDocs -Type String -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $regApp -Name "Documents_Relocated_At" -Value (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') -Type String -Force -ErrorAction SilentlyContinue
                    } catch {}
                    Log-Message "Documents path successfully redirected to '$targetDocs'." "SUCCESS"
                } catch {
                    Log-Message "Documents relocation notice: $($_.Exception.Message)" "WARN"
                }
            }
        }
    }

    # Relocate Desktop to D:\DOCS\desktop
    if ($controls["chk_reloc_desktop"] -and $controls["chk_reloc_desktop"].IsChecked) {
        $actions += @{
            Name = "Relocate Desktop Folder to D:\DOCS\desktop"
            Script = {
                Log-Message "Starting Desktop relocation to D:\DOCS\desktop..." "INFO"
                try {
                    if (-not (Test-Path "D:\")) {
                        Log-Message "Drive D:\ does not exist! Desktop relocation skipped safely." "WARN"
                        return
                    }
                    $targetDesktop = "D:\DOCS\desktop"
                    if (-not (Test-Path $targetDesktop)) {
                        [System.IO.Directory]::CreateDirectory($targetDesktop) | Out-Null
                    }
                    $currDesktop = [Environment]::GetFolderPath('Desktop')
                    if (-not $currDesktop -or -not (Test-Path $currDesktop)) {
                        try {
                            $currDesktop = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders' -ErrorAction SilentlyContinue).Desktop
                            if ($currDesktop) { $currDesktop = [Environment]::ExpandEnvironmentVariables($currDesktop) }
                        } catch {}
                    }
                    if ($currDesktop -and (Test-Path $currDesktop) -and ($currDesktop.TrimEnd('\') -ne $targetDesktop.TrimEnd('\'))) {
                        Log-Message "Migrating existing Desktop files from '$currDesktop' to '$targetDesktop'..." "INFO"
                        Get-ChildItem -Path $currDesktop -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' } | ForEach-Object {
                            try {
                                Move-Item -Path $_.FullName -Destination $targetDesktop -Force -ErrorAction SilentlyContinue
                            } catch {
                                try { Copy-Item -Path $_.FullName -Destination $targetDesktop -Recurse -Force -ErrorAction SilentlyContinue } catch {}
                            }
                        }
                    }
                    $usfKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
                    $sfKey  = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders'
                    if (-not (Test-Path $usfKey)) { New-Item -Path $usfKey -Force | Out-Null }
                    if (-not (Test-Path $sfKey))  { New-Item -Path $sfKey -Force | Out-Null }
                    Set-ItemProperty -Path $usfKey -Name "Desktop" -Value $targetDesktop -Type ExpandString -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $usfKey -Name "{754AC886-DF64-4CBA-86B5-F7FBF4FBCEF5}" -Value $targetDesktop -Type ExpandString -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $usfKey -Name "{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}" -Value $targetDesktop -Type ExpandString -Force -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path $sfKey -Name "Desktop" -Value $targetDesktop -Type String -Force -ErrorAction SilentlyContinue
                    Remove-Item -Path (Join-Path $targetDesktop "desktop.ini") -Force -ErrorAction SilentlyContinue
                    try {
                        $regApp = 'HKLM:\SOFTWARE\GIN-Win-Optimizer'
                        if (-not (Test-Path $regApp)) { New-Item -Path $regApp -Force | Out-Null }
                        Set-ItemProperty -Path $regApp -Name "Desktop_Path" -Value $targetDesktop -Type String -Force -ErrorAction SilentlyContinue
                        Set-ItemProperty -Path $regApp -Name "Desktop_Relocated_At" -Value (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') -Type String -Force -ErrorAction SilentlyContinue
                    } catch {}
                    Log-Message "Desktop path successfully redirected to '$targetDesktop'." "SUCCESS"
                } catch {
                    Log-Message "Desktop relocation notice: $($_.Exception.Message)" "WARN"
                }
            }
        }
    }

    if ($controls["chk_ui_widgets"].IsChecked) {

        $actions += @{ Name = "Disable Windows 11 Widgets & News"; Script = {

            # Hide Widgets from Taskbar in Win11

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            # Disable News and Interests (Win10 feeds)

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" -Name "ShellFeedsTaskbarViewMode" -Value 2 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" -Name "HeadlinesOptIn" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            # Policies

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" -Name "AllowNewsAndInterests" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" -Name "EnableFeeds" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            # Propagate to all user profiles in HKEY_USERS

            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {

                $uSid = $_.PSChildName

                New-Item -Path "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null

                Set-ItemProperty -Path "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarDa" -Value 0 -Type DWord -ErrorAction SilentlyContinue

                New-Item -Path "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Feeds" -Force -ErrorAction SilentlyContinue | Out-Null

                Set-ItemProperty -Path "Registry::HKEY_USERS\$uSid\Software\Microsoft\Windows\CurrentVersion\Feeds" -Name "ShellFeedsTaskbarViewMode" -Value 2 -Type DWord -ErrorAction SilentlyContinue

            }

            # Uninstall WebExperience package

            Get-AppxPackage -AllUsers *WebExperience* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*WebExperience*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_teams_chat"].IsChecked) {

        $actions += @{ Name = "Remove Teams Chat Icon from Taskbar"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarMn" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarChat" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_copilot"].IsChecked) {

        $actions += @{ Name = "Disable Windows Copilot AI"; Script = {

            New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsCopilot" -Name "TurnOffWindowsCopilot" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowCopilotButton" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_recall"].IsChecked) {

        $actions += @{ Name = "Disable Windows Recall AI"; Script = {

            New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\WindowsAI" -Name "DisableAIDataAnalysis" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsAI" -Name "DisableAIDataAnalysis" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_start_ads"].IsChecked) {

        $actions += @{ Name = "Clean Start Menu: Clean Layout, Suggestions Off & Keep Jump Lists Active"; Script = {

            # Advanced Start Menu Settings
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_Layout" -Value 1 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_ShowClassicMode" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_ShowMoreTiles" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_ForceStartSize" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_AccountNotifications" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            # Show recently opened items in Jump Lists (Start, Taskbar, Quick Access): ON
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackDocs" -Value 1 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowRecent" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            # Disable recommendations, suggestions and promotional tips in Start
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SystemPaneSuggestionsEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338388Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338389Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353694Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-353696Enabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            # Explorer Policies: Hide recently added apps, but purge policies that block Jump Lists
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "HideRecentlyAddedApps" -Value 1 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "HideRecommendedSection" -Value 1 -Type DWord -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "NoRecentDocsHistory" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "ClearRecentDocsOnExit" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "NoFrequentFolders" -Force -ErrorAction SilentlyContinue
            Remove-ItemProperty -Path "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer" -Name "NoRecentDocsHistory" -Force -ErrorAction SilentlyContinue

            Purge-StartMenuLegacyJunk "Clean Start Menu"
        }}

    }

    if ($controls["chk_ui_explorer_ads"].IsChecked) {

        $actions += @{ Name = "Disable Explorer Sync Promo Ads"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowSyncProviderNotifications" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_welcome_screen"].IsChecked) {

        $actions += @{ Name = "Disable Finish Device Setup Screen"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement" -Name "ScoobeSystemSettingEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_lockscreen_clean"].IsChecked) {

        $actions += @{ Name = "Configure Lock Screen (Disable Tips/Ads, Show Background on Sign-In)"; Script = {

            Log-Message "Configuring clean Lock Screen..." "INFO"
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Force -ErrorAction SilentlyContinue | Out-Null
            # Disable fun facts, tips, tricks, and overlay ads on lock screen
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "RotatingLockScreenOverlayEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" -Name "SubscribedContent-338387Enabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            # Show lock screen background picture on sign-in screen
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Force -ErrorAction SilentlyContinue | Out-Null
            Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "DisableLogonBackgroundImage" -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" -Name "DisableLogonBackgroundImage" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Lock Screen configured (tips disabled, background enabled on sign-in screen)." "SUCCESS"

        }}

    }

    if ($controls["chk_ui_color_accent_theme"].IsChecked) {

        $actions += @{ Name = "Configure Theme: Classic XP/Win7 Blue (Blue Accent, Light Apps, Dark System)"; Script = {
            if (Test-IsWindowsServer) {
                Log-Message "Windows Server detected: skipping desktop color theme." "INFO"
                return
            }
            Log-Message "Applying Color Scheme: Classic XP/Win7 Blue Theme..." "INFO"
            Apply-Win7BlueTheme
            Log-Message "Color Scheme applied across user profiles." "SUCCESS"
        }}

    }

    if ($controls["chk_ui_text_scale_110"] -and $controls["chk_ui_text_scale_110"].IsChecked) {
        $targetAccScale = if ($script:customTextScaleFactor) { [int]$script:customTextScaleFactor } else { 110 }
        $actions += @{ Name = "Set Accessibility Text Size to ${targetAccScale}% (User Profile)"; Script = {
            if (Test-IsWindowsServer) {
                Log-Message "Windows Server detected: skipping text scale ${targetAccScale}%." "INFO"
                return
            }
            Log-Message "Setting Accessibility TextScaleFactor to ${targetAccScale}%..." "INFO"
            New-Item -Path "HKCU:\Software\Microsoft\Accessibility" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Accessibility" -Name "TextScaleFactor" -Value $targetAccScale -Type DWord -Force -ErrorAction SilentlyContinue
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uAcc = "Registry::HKEY_USERS\$($_.PSChildName)\Software\Microsoft\Accessibility"
                if (-not (Test-Path $uAcc)) { New-Item -Path $uAcc -Force -ErrorAction SilentlyContinue | Out-Null }
                Set-ItemProperty -Path $uAcc -Name "TextScaleFactor" -Value $targetAccScale -Type DWord -Force -ErrorAction SilentlyContinue
            }
            Log-Message "TextScaleFactor set to ${targetAccScale}%." "SUCCESS"
        }.GetNewClosure() }
    }

    if ($controls["chk_ui_terminal_no_paste_warn"] -and $controls["chk_ui_terminal_no_paste_warn"].IsChecked) {
        $actions += @{ Name = "Windows Terminal: Set multiLinePasteWarning = false"; Script = {
            if (Test-IsWindowsServer) {
                Log-Message "Windows Server detected: skipping Windows Terminal user profile tweak." "INFO"
                return
            }
            Log-Message "Updating Windows Terminal settings.json (multiLinePasteWarning = false)..." "INFO"
            $wtCandidates = @()
            Get-ChildItem "C:\Users" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $wtCandidates += "$($_.FullName)\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
                $wtCandidates += "$($_.FullName)\AppData\Local\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json"
                $wtCandidates += "$($_.FullName)\AppData\Local\Microsoft\Windows Terminal\settings.json"
            }
            $updatedCount = 0
            foreach ($wtPath in $wtCandidates) {
                if (Test-Path $wtPath) {
                    try {
                        $rawJson = [System.IO.File]::ReadAllText($wtPath, [System.Text.Encoding]::UTF8)
                        # Strip single-line // comments if present before parsing
                        $cleanJson = [regex]::Replace($rawJson, '(?m)^\s*//.*$', '')
                        $jsonObj = $cleanJson | ConvertFrom-Json -ErrorAction Stop
                        if ($null -eq $jsonObj.PSObject.Properties['multiLinePasteWarning']) {
                            $jsonObj | Add-Member -MemberType NoteProperty -Name 'multiLinePasteWarning' -Value $false
                        } else {
                            $jsonObj.multiLinePasteWarning = $false
                        }
                        $outJson = $jsonObj | ConvertTo-Json -Depth 12
                        [System.IO.File]::WriteAllText($wtPath, $outJson, (New-Object System.Text.UTF8Encoding($false)))
                        $updatedCount++
                        Log-Message "Updated Windows Terminal profile: $wtPath" "SUCCESS"
                    } catch {
                        Log-Message "Could not update $wtPath : $($_.Exception.Message)" "WARN"
                    }
                }
            }
            if ($updatedCount -eq 0) {
                Log-Message "No existing Windows Terminal settings.json found; skipping." "INFO"
            }
        }}
    }

    if ($controls["chk_ui_sound_vista"] -and $controls["chk_ui_sound_vista"].IsChecked) {
        $actions += @{ Name = "Apply Classic Vista-Style Sound Scheme (Optional)"; Script = {
            if (Test-IsWindowsServer) {
                Log-Message "Windows Server detected: skipping sound scheme." "INFO"
                return
            }
            Log-Message "Applying Classic Windows Vista-style sound scheme..." "INFO"
            New-Item -Path "HKCU:\AppEvents\Schemes" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\AppEvents\Schemes" -Name "(default)" -Value ".Default" -Type String -Force -ErrorAction SilentlyContinue
            # Enable startup sound flag (note: Win11 startup/shutdown sounds also depend on Fast Startup state)
            New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI\BootAnimation" -Name "DisableStartupSound" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Vista-style sound scheme applied (note: Win11 startup/shutdown sounds depend on shutdown/Fast Startup mode)." "SUCCESS"
        }}
    }

    if ($controls["chk_ui_mouse_inverted_large"].IsChecked) {

        $actions += @{ Name = "Configure Mouse Pointers: Inverted Large Scheme with Pointer Shadow"; Script = {

            Log-Message "Applying Inverted (large) mouse pointer scheme..." "INFO"
            New-Item -Path "HKCU:\Control Panel\Cursors" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "(default)" -Value "Инверсная (крупная)" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "AppStarting" -Value "%SystemRoot%\cursors\wait_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Arrow" -Value "%SystemRoot%\cursors\arrow_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Crosshair" -Value "%SystemRoot%\cursors\cross_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Hand" -Value "%SystemRoot%\cursors\aero_link_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Help" -Value "%SystemRoot%\cursors\help_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "IBeam" -Value "%SystemRoot%\cursors\beam_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "No" -Value "%SystemRoot%\cursors\no_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "NWPen" -Value "%SystemRoot%\cursors\pen_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "SizeAll" -Value "%SystemRoot%\cursors\move_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "SizeNESW" -Value "%SystemRoot%\cursors\size1_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "SizeNS" -Value "%SystemRoot%\cursors\size4_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "SizeNWSE" -Value "%SystemRoot%\cursors\size2_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "SizeWE" -Value "%SystemRoot%\cursors\size3_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "UpArrow" -Value "%SystemRoot%\cursors\up_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Wait" -Value "%SystemRoot%\cursors\busy_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Pin" -Value "%SystemRoot%\cursors\pin_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Person" -Value "%SystemRoot%\cursors\person_im.cur" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "Scheme Source" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Cursors" -Name "CursorBaseSize" -Value 32 -Type DWord -Force -ErrorAction SilentlyContinue

            # Enable pointer shadow
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "DropShadow" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            # Apply cursors live via Win32 API
            try {
                [Win32Utils.Win32Console]::SystemParametersInfo(0x0057, 0, [IntPtr]::Zero, 3) | Out-Null
            } catch {}
            Log-Message "Mouse pointer scheme (Inverted Large with shadow) applied." "SUCCESS"

        }}

    }

    if ($controls["chk_ui_classic_context"].IsChecked) {

        $actions += @{ Name = "Restore Classic Context Menu + Add CMD/PowerShell (Admin)"; Script = {

            $regKey = "HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32"

            New-Item -Path $regKey -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path $regKey -Name "(default)" -Value "" -ErrorAction SilentlyContinue

            # Clean previous context menu entries
            $bgShellBase = "HKCU:\Software\Classes\Directory\Background\shell"
            foreach ($oldKey in @("CmdAdmin", "PowerShellAdmin", "ServicesAdmin", "01CmdAdmin", "02PowerShellAdmin", "03DeviceManager", "04DiskManagement", "05RegistryEditor", "06Services")) {
                Remove-Item -Path "$bgShellBase\$oldKey" -Recurse -Force -ErrorAction SilentlyContinue
            }

            # Add => CMD - Admin
            $cmdKey = "$bgShellBase\01CmdAdmin"
            New-Item -Path "$cmdKey\command" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $cmdKey -Name "MUIVerb" -Value "=> CMD - Admin" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $cmdKey -Name "Icon" -Value "%SystemRoot%\System32\cmd.exe" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $cmdKey -Name "HasLUAShield" -Value "" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "$cmdKey\command" -Name "(default)" -Value "powershell.exe -NoProfile -WindowStyle Hidden -Command `"Start-Process -FilePath 'cmd.exe' -Verb RunAs -WorkingDirectory '%V' -ArgumentList '/k'`"" -Type String -Force -ErrorAction SilentlyContinue

            # Add => PowerShell - Admin
            $psKey = "$bgShellBase\02PowerShellAdmin"
            New-Item -Path "$psKey\command" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $psKey -Name "MUIVerb" -Value "=> PowerShell - Admin" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $psKey -Name "Icon" -Value "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -Type ExpandString -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $psKey -Name "HasLUAShield" -Value "" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "$psKey\command" -Name "(default)" -Value "powershell.exe -NoProfile -WindowStyle Hidden -Command `"Start-Process -FilePath 'powershell.exe' -Verb RunAs -WorkingDirectory '%V' -ArgumentList '-NoExit','-NoLogo'`"" -Type String -Force -ErrorAction SilentlyContinue

        }}

    }

    # Keep File Extensions Hidden & Clean Desktop (Standard per Vladimir's requirement)

    $actions += @{ Name = "Keep File Extensions Hidden & Clean Desktop"; Script = {

        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -Value 2 -Type DWord -ErrorAction SilentlyContinue

        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowSuperHidden" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        # Remove any desktop.ini leftover from Desktop

        $dtPath = [Environment]::GetFolderPath('Desktop')

        if ($dtPath) { Remove-Item -Path (Join-Path $dtPath 'desktop.ini') -Force -ErrorAction SilentlyContinue }

        Remove-Item -Path "$env:PUBLIC\Desktop\desktop.ini" -Force -ErrorAction SilentlyContinue

        if (Test-Path "D:\DOCS\desktop\desktop.ini") {
        Remove-Item -Path "D:\DOCS\desktop\desktop.ini" -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path "D:\MEGA\DOCS\desktop\desktop.ini") {

            Remove-Item -Path "D:\MEGA\DOCS\desktop\desktop.ini" -Force -ErrorAction SilentlyContinue

        }

    }}

    if ($controls["chk_ui_hide_search"].IsChecked) {

        $actions += @{ Name = "Hide Search Icon & Box from Taskbar"; Script = {

            # Enforce Taskbar Search complete suppression via native reg commands
            foreach ($cmd in $global:tbSearchCmds) {
                $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
                cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
                if ([Environment]::Is64BitOperatingSystem) {
                    cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
                }
            }

            # Propagate to all loaded user profiles in HKEY_USERS
            Get-ChildItem Registry::HKEY_USERS -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-' -and $_.PSChildName -notmatch '_Classes$' } | ForEach-Object {
                $uSid = $_.PSChildName
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Policies\Microsoft\Windows\Windows Search\" /v \"SearchOnTaskbarMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Policies\Microsoft\Windows\Windows Search\" /v \"DisableSearchBoxSuggestions\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Policies\Microsoft\Windows\Explorer\" /v \"DisableSearchBoxSuggestions\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Search\" /v \"SearchboxTaskbarMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Search\" /v \"SearchboxMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Search\" /v \"SearchboxTaskbarModePolicy\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                cmd.exe /c "reg.exe add \"HKU\$uSid\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\" /v \"SearchboxTaskbarMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
            }

            # Seed Default User profile so newly created accounts never show search box
            try {
                $defHive = "C:\Users\Default\NTUSER.DAT"
                if (Test-Path $defHive) {
                    cmd.exe /c "reg.exe load HKLM\DefUserHive \"$defHive\"" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Policies\Microsoft\Windows\Windows Search\" /v \"SearchOnTaskbarMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Policies\Microsoft\Windows\Windows Search\" /v \"DisableSearchBoxSuggestions\" /t REG_DWORD /d 1 /f" 2>$null | Out-Null
                    cmd.exe /c "reg.exe add \"HKLM\DefUserHive\Software\Microsoft\Windows\CurrentVersion\Search\" /v \"SearchboxTaskbarMode\" /t REG_DWORD /d 0 /f" 2>$null | Out-Null
                    [GC]::Collect()
                    Start-Sleep -Milliseconds 300
                    cmd.exe /c "reg.exe unload HKLM\DefUserHive" 2>$null | Out-Null
                }
            } catch {}

        }}

    }

    if ($controls["chk_ui_hide_taskview"].IsChecked) {

        $actions += @{ Name = "Hide Task View Button from Taskbar"; Script = {

            Apply-TaskbarPreferences
            Log-Message "Task View button hidden from Taskbar across all user profiles." "SUCCESS"

        }}

    }

    if ($controls["chk_ui_show_all_tray_icons"].IsChecked) {

        $actions += @{ Name = "Always Show All Icons in System Tray"; Script = {

            Promote-AllTrayIcons

        }}

    }

    if ($controls["chk_ui_never_combine_taskbar"].IsChecked) {

        $actions += @{ Name = "Never Combine Taskbar Buttons (Show Window Labels Across Full Width)"; Script = {

            Apply-TaskbarPreferences
            Log-Message "Never combine taskbar buttons applied across all user profiles." "SUCCESS"

        }}

    }

    if ($controls["chk_ui_show_this_pc"].IsChecked) {

        $actions += @{ Name = "Display 'This PC' Icon on Desktop"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Name "{20D04FE0-3AEA-1069-A2D8-08002B30309D}" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_desktop_show_user_folder"].IsChecked) {

        $actions += @{ Name = "Display User Profile Folder on Desktop"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Name "{59031a47-3f72-44a7-89c5-5595fe6b30ee}" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    } else {

        $actions += @{ Name = "Clean User Folder from Desktop"; Script = {

            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel" -Name "{59031a47-3f72-44a7-89c5-5595fe6b30ee}" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_clock_24h_seconds"].IsChecked) {

        $actions += @{ Name = "Enable 24h Clock & Seconds in Tray"; Script = {

            Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name "sTimeFormat" -Value "HH:mm:ss" -Type String -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Control Panel\International" -Name "sShortTime" -Value "HH:mm" -Type String -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ShowSecondsInSystemClock" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_region_time_czech"].IsChecked) {
        $actions += @{ Name = "Set TimeZone to Prague (UTC+1), Auto-DST & Czech Geo"; Script = {
            Log-Message "Setting TimeZone to W. Europe Standard Time (Prague, UTC+1, Auto-DST)..." "INFO"
            try { tzutil.exe /s "W. Europe Standard Time" 2>$null | Out-Null } catch {}
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" -Name "DynamicDaylightTimeDisabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\International\Geo" -Name "Nation" -Value "75" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\International\Geo" -Name "Name" -Value "CZ" -Type String -Force -ErrorAction SilentlyContinue
            Log-Message "TimeZone (Prague) and Auto-DST activated." "SUCCESS"
        }}
    }

    if ($controls["chk_ui_lang_keyboards"].IsChecked) {
        $actions += @{ Name = "Configure Preferred Keyboards (English #1 Default, Czech #2 if present, Russian #2/#3)"; Script = {
            Log-Message "Configuring keyboard layout priorities (EN #1 Default, CZ #2 if present, RU #2/#3)..." "INFO"
            $hasCzech = $false
            try {
                $uLangs = Get-WinUserLanguageList -ErrorAction SilentlyContinue
                if ($uLangs) {
                    foreach ($ul in $uLangs) {
                        if ($ul.LanguageTag -like "cs*" -or $ul.LanguageTag -eq "cs-CZ") { $hasCzech = $true }
                    }
                }
            } catch {}
            if (-not $hasCzech) {
                $pre = Get-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -ErrorAction SilentlyContinue
                if ($pre) {
                    foreach ($prop in $pre.PSObject.Properties) {
                        if ($prop.Value -eq "00000405" -or $prop.Value -eq "0405:00000405") { $hasCzech = $true }
                    }
                }
            }
            try {
                $newList = New-Object System.Collections.Generic.List[Microsoft.InternationalSettings.Commands.WinUserLanguage]
                $newList.Add((New-WinUserLanguage "en-US"))
                if ($hasCzech) {
                    Log-Message "Czech keyboard layout detected in system: setting Czech as #2." "INFO"
                    $newList.Add((New-WinUserLanguage "cs-CZ"))
                } else {
                    Log-Message "Czech keyboard layout not detected: configuring English #1, Russian #2." "INFO"
                }
                $newList.Add((New-WinUserLanguage "ru-RU"))
                Set-WinUserLanguageList -LanguageList $newList -Force -ErrorAction SilentlyContinue
            } catch {}
            try {
                Set-WinDefaultInputMethodOverride -InputTip "0409:00000409" -ErrorAction SilentlyContinue
            } catch {}
            New-Item -Path "HKCU:\Keyboard Layout\Preload" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "1" -Value "00000409" -Type String -Force -ErrorAction SilentlyContinue
            if ($hasCzech) {
                Set-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "2" -Value "00000405" -Type String -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "3" -Value "00000419" -Type String -Force -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "4" -ErrorAction SilentlyContinue
            } else {
                Set-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "2" -Value "00000419" -Type String -Force -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "3" -ErrorAction SilentlyContinue
                Remove-ItemProperty -Path "HKCU:\Keyboard Layout\Preload" -Name "4" -ErrorAction SilentlyContinue
            }
            New-Item -Path "HKCU:\Control Panel\International\User Profile" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Control Panel\International\User Profile" -Name "InputMethodOverride" -Value "0409:00000409" -Type String -Force -ErrorAction SilentlyContinue
            Log-Message "Preferred keyboards & English (US) default input method applied (OS display language preserved)." "SUCCESS"
        }}
    }

    if ($controls["chk_ui_regional_date_format"].IsChecked) {
        $actions += @{ Name = "Configure Regional Formats (ru-RU, dd.MM.yyyy, HH:mm:ss, Monday)"; Script = {
            Log-Message "Applying Russian regional format (ru-RU) and date/time formats..." "INFO"
            try { Set-Culture "ru-RU" -ErrorAction SilentlyContinue } catch {}
            $intl = "HKCU:\Control Panel\International"
            New-Item -Path $intl -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path $intl -Name "Locale" -Value "00000419" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "LocaleName" -Value "ru-RU" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "sShortDate" -Value "dd.MM.yyyy" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "sLongDate" -Value "d MMMM yyyy 'г.'" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "sShortTime" -Value "HH:mm" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "sTimeFormat" -Value "HH:mm:ss" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "iFirstDayOfWeek" -Value "0" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $intl -Name "iCalendarType" -Value "1" -Type String -Force -ErrorAction SilentlyContinue
            Log-Message "Regional format ru-RU (dd.MM.yyyy, HH:mm:ss, Monday first day) applied." "SUCCESS"
        }}
    }

    if ($controls["chk_tb_small_icons"].IsChecked) {

        $actions += @{ Name = "Use Small Taskbar Buttons"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarSmallIcons" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    } else {

        $actions += @{ Name = "Keep Standard Taskbar Buttons"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarSmallIcons" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_tb_lock"].IsChecked) {

        $actions += @{ Name = "Lock the Taskbar"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarSizeMove" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_tb_hide_action_center"].IsChecked) {

        $actions += @{ Name = "Hide Action Center in System Tray"; Script = {

            New-Item -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "HideActionCenter" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_tb_hide_people"].IsChecked) {
        $actions += @{ Name = "Hide People Button on Taskbar"; Script = {
            $peopleKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\People"
            if (-not (Test-Path $peopleKey)) { New-Item -Path $peopleKey -Force | Out-Null }
            Set-ItemProperty -Path $peopleKey -Name "PeopleBand" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path $peopleKey -Name "ShowTaskbarPinPople" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "PeopleBand" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            $polUser = "HKCU:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
            if (-not (Test-Path $polUser)) { New-Item -Path $polUser -Force | Out-Null }
            Set-ItemProperty -Path $polUser -Name "HidePeopleBar" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            $polMachine = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer"
            if (-not (Test-Path $polMachine)) { New-Item -Path $polMachine -Force | Out-Null }
            Set-ItemProperty -Path $polMachine -Name "HidePeopleBar" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        } }
    }

    if ($controls["chk_exp_open_this_pc"].IsChecked) {

        $actions += @{ Name = "Open File Explorer to 'This PC'"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ui_folder_view_list_sort_type"].IsChecked) {

        $actions += @{ Name = "Set Default Folder View to List & Sort by Type"; Script = {

            Apply-FolderViewListSortType

        }}

    }

    if ($controls["chk_exp_hide_user_folders"].IsChecked) {

        $actions += @{ Name = "Hide 6 User Folders from This PC"; Script = {

            $clsids = @(

                "{0DB7E03F-FC29-4DC6-9020-FF41B59E513A}",

                "{d3162b92-9365-467a-956b-92703aca08af}",

                "{B4BFCC3A-DB2C-424C-B029-7FE99A87C641}",

                "{f42ee2d3-909f-4907-8871-4c22fc0bf756}",

                "{088e3905-0323-4b02-9826-5d99428e115f}",

                "{3dfdf296-dbec-4fb4-81d1-6a3438bcf4de}"

            )

            foreach ($c in $clsids) {

                $p = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderDescriptions\$c\PropertyBag"

                if (Test-Path $p) {

                    Set-ItemProperty -Path $p -Name "ThisPCPolicy" -Value "Hide" -ErrorAction SilentlyContinue

                }

            }

        }}

    }

    if ($controls["chk_exp_no_shortcut_suffix"].IsChecked) {

        $actions += @{ Name = "Remove '- Shortcut' Suffix"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "link" -Value ([byte[]](0,0,0,0)) -Type Binary -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_exp_hide_quick_access_recent"].IsChecked) {

        $actions += @{ Name = "Hide Recent Files in Quick Access"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowRecent" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowFrequent" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_exp_show_full_path"].IsChecked) {

        $actions += @{ Name = "Show Full Path in Explorer Title Bar"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CabinetState" -Name "FullPath" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_exp_separate_process"].IsChecked) {

        $actions += @{ Name = "Launch Explorer Windows in Separate Process"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "SeparateProcess" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_exp_hide_nav_libraries"].IsChecked) {

        $actions += @{ Name = "Hide Libraries from Navigation Pane"; Script = {

            # Purge rogue phantom Desktop\NameSpace key that causes blank white ghost icon on Desktop
            Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue
            Remove-Item -Path "HKCU:\Software\Classes\CLSID\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue

            # Properly hide Libraries from Explorer Navigation Pane (Correct GUID: {031E4825-7B94-4dc3-B131-E946B44C8DD5})
            $libClsidPath = "HKCU:\Software\Classes\CLSID\{031E4825-7B94-4dc3-B131-E946B44C8DD5}"
            if (-not (Test-Path $libClsidPath)) { New-Item -Path $libClsidPath -Force -ErrorAction SilentlyContinue | Out-Null }
            Set-ItemProperty -Path $libClsidPath -Name "System.IsPinnedToNameSpaceTree" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    # 6. Context Menu Cleanup

    if ($controls["chk_ctx_cleanup_bloat"].IsChecked) {

        $actions += @{ Name = "Clean Right-Click Context Menu Bloat"; Script = {

            Remove-Item -Path "HKCR:\*\shellex\ContextMenuHandlers\ModernSharing" -Recurse -Force -ErrorAction SilentlyContinue

            Remove-Item -Path "HKCR:\SystemFileAssociations\.bmp\Shell\3D Edit" -Recurse -Force -ErrorAction SilentlyContinue

            Remove-Item -Path "HKCR:\SystemFileAssociations\.png\Shell\3D Edit" -Recurse -Force -ErrorAction SilentlyContinue

            Remove-Item -Path "HKCR:\SystemFileAssociations\.jpg\Shell\3D Edit" -Recurse -Force -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCR:\exefile\shellex\ContextMenuHandlers\Compatibility" -Name "(default)" -Value "" -ErrorAction SilentlyContinue

            # Intel Graphics Context Menu Clutter (Desktop Right-Click)
            $intelCtxList = @(
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxCUI",
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxcui",
                "HKLM:\SOFTWARE\Classes\Directory\background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKLM:\SOFTWARE\Classes\Directory\background\shellex\ContextMenuHandlers\igfxCUI",
                "HKCU:\Software\Classes\Directory\Background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKCU:\Software\Classes\Directory\Background\shellex\ContextMenuHandlers\igfxCUI"
            )
            foreach ($ic in $intelCtxList) {
                Remove-Item -Path $ic -Recurse -Force -ErrorAction SilentlyContinue
            }

            # OpenGit / Git Bash / Git GUI Context Menu Clutter (Desktop & Folder Right-Click)
            $gitCtxRoots = @(
                "HKCR:\Directory\Background\shell",
                "HKCR:\Directory\shell",
                "HKCR:\LibraryFolder\background\shell",
                "HKCR:\DesktopBackground\Shell",
                "HKLM:\SOFTWARE\Classes\Directory\Background\shell",
                "HKLM:\SOFTWARE\Classes\Directory\shell",
                "HKLM:\SOFTWARE\Classes\LibraryFolder\background\shell",
                "HKCU:\Software\Classes\Directory\Background\shell",
                "HKCU:\Software\Classes\Directory\shell"
            )
            foreach ($gRoot in $gitCtxRoots) {
                foreach ($gKey in @("git_shell", "git_gui")) {
                    Remove-Item -Path "$gRoot\$gKey" -Recurse -Force -ErrorAction SilentlyContinue
                }
                if (Test-Path $gRoot) {
                    Get-ChildItem -Path $gRoot -ErrorAction SilentlyContinue | ForEach-Object {
                        $subName = $_.PSChildName
                        $defVal = try { [Microsoft.Win32.Registry]::GetValue($_.Name, "", "") } catch { "" }
                        $muiVal = try { [Microsoft.Win32.Registry]::GetValue($_.Name, "MUIVerb", "") } catch { "" }
                        if (($subName -match '(?i)^(git_(shell|gui)|opengit)') -or ($defVal -match '(?i)(open\s*git|git\s*(bash|gui)\s*here)') -or ($muiVal -match '(?i)(open\s*git|git\s*(bash|gui)\s*here)')) {
                            Remove-Item -Path $_.PSPath -Recurse -Force -ErrorAction SilentlyContinue
                        }
                    }
                }
            }
            foreach ($gExt in @(
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\git_shell_ext64",
                "HKLM:\SOFTWARE\Classes\Directory\Background\shellex\ContextMenuHandlers\git_shell_ext64",
                "HKCU:\Software\Classes\Directory\Background\shellex\ContextMenuHandlers\git_shell_ext64"
            )) {
                Remove-Item -Path $gExt -Recurse -Force -ErrorAction SilentlyContinue
            }

        }}

    }

    if ($controls["chk_ctx_winrar_email"].IsChecked) {

        $actions += @{ Name = "WinRAR: Hide 'Compress & Email' Clutter"; Script = {

            New-Item -Path "HKCU:\Software\WinRAR\Interface" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKCU:\Software\WinRAR\Interface" -Name "ContextMenuEmail" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_ctx_intel_graphics"].IsChecked) {
        $actions += @{ Name = "Disable Intel Graphics Desktop Context Menu & Screen Rotation Hotkeys"; Script = {
            Log-Message "Removing Intel Graphics desktop context menu entries..." "INFO"
            $intelCtxPaths = @(
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxCUI",
                "HKCR:\Directory\Background\shellex\ContextMenuHandlers\igfxcui",
                "HKLM:\SOFTWARE\Classes\Directory\background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKLM:\SOFTWARE\Classes\Directory\background\shellex\ContextMenuHandlers\igfxCUI",
                "HKCU:\Software\Classes\Directory\Background\shellex\ContextMenuHandlers\igfxDTCM",
                "HKCU:\Software\Classes\Directory\Background\shellex\ContextMenuHandlers\igfxCUI"
            )
            foreach ($cp in $intelCtxPaths) {
                Remove-Item -Path $cp -Recurse -Force -ErrorAction SilentlyContinue
            }

            Log-Message "Disabling Intel hotkeys (screen rotation Ctrl+Alt+Arrows) and system tray icon..." "INFO"
            $intelRegTweaks = @(
                @{ Path = "HKCU:\Software\Intel\Display\igfxcui\HotKeys"; Name = "Enable"; Value = 0 },
                @{ Path = "HKLM:\SOFTWARE\Intel\Display\igfxcui\HotKeys"; Name = "Enable"; Value = 0 },
                @{ Path = "HKCU:\Software\Intel\IGFX\UI"; Name = "HotKey"; Value = 0 },
                @{ Path = "HKLM:\SOFTWARE\Intel\IGFX"; Name = "HotKey"; Value = 0 },
                @{ Path = "HKCU:\Software\Intel\Display\igfxcui\TrayIcon"; Name = "Enable"; Value = 0 },
                @{ Path = "HKLM:\SOFTWARE\Intel\Display\igfxcui\TrayIcon"; Name = "Enable"; Value = 0 },
                @{ Path = "HKCU:\Software\Intel\Display\igfxcui\Profiles"; Name = "Enable"; Value = 0 }
            )
            foreach ($tw in $intelRegTweaks) {
                if (-not (Test-Path $tw.Path)) {
                    New-Item -Path $tw.Path -Force -ErrorAction SilentlyContinue | Out-Null
                }
                Set-ItemProperty -Path $tw.Path -Name $tw.Name -Value $tw.Value -Type DWord -Force -ErrorAction SilentlyContinue
            }
            Log-Message "Intel Graphics context menu, hotkeys and screen rotation disabled." "SUCCESS"
        }}
    }

    # 7. Windows Update & System Diagnostics

    if ($controls["chk_wu_disable_auto_updates"].IsChecked) {
        $actions += @{ Name = "Configure Windows Update: Disable Auto-Update & Notifications (Manual Check Preserved)"; Script = {
            Log-Message "Applying reversible Windows Update policies (NoAutoUpdate=1, UpdateNotificationLevel=2) while preserving manual check..." "INFO"

            # 1. [v079] Stop WU services and enforce Manual (demand, Start=3) from BOTH Disabled(4) and Automatic(2)
            foreach ($s in @("UsoSvc", "wuauserv", "WaaSMedicSvc", "dosvc", "bits")) {
                Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
                cmd.exe /c "sc.exe stop $s" 2>$null | Out-Null
                $svcReg = "HKLM:\SYSTEM\CurrentControlSet\Services\$s"
                if (Test-Path $svcReg) {
                    $curStart = (Get-ItemProperty -Path $svcReg -Name "Start" -ErrorAction SilentlyContinue).Start
                    if ($curStart -ne 3) {
                        cmd.exe /c "sc.exe config $s start= demand" 2>$null | Out-Null
                        Set-ItemProperty -Path $svcReg -Name "Start" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
                        Log-Message "Set service '$s' from Start=$curStart to Manual (demand, Start=3) for manual-only updates." "INFO"
                    }
                }
            }

            # 2. [v079] Disable all WindowsUpdate and UpdateOrchestrator scheduled tasks (prevents UsoSvc auto-wake without deleting task definitions)
            foreach ($tPath in @("\Microsoft\Windows\WindowsUpdate\*", "\Microsoft\Windows\UpdateOrchestrator\*")) {
                Get-ScheduledTask -TaskPath $tPath -ErrorAction SilentlyContinue | ForEach-Object {
                    if ($_.State -ne 'Disabled') {
                        Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue | Out-Null
                    }
                }
            }

            # 3. Apply Microsoft official reversible policies:
            #    - Configure Automatic Updates: NoAutoUpdate = 1 (never auto-check/download/install)
            #    - Display options for update notifications: UpdateNotificationLevel = 2 (disable all notifications incl. restart warnings)
            #    - Remove UX-blocking keys (DisableWindowsUpdateAccess, SetDisableUXWUAccess, DoNotConnectToWindowsUpdateInternetLocations)
            $wuCmds = @(
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AutoInstallMinorUpdates" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "DetectionFrequencyEnabled" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoRebootWithLoggedOnUsers" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:32',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:32',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:32',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:32',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DoNotConnectToWindowsUpdateInternetLocations" /f /reg:64',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /f /reg:64',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetDisableUXWUAccess" /f /reg:64',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DoNotConnectToWindowsUpdateInternetLocations" /f /reg:32',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /f /reg:32',
                'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetDisableUXWUAccess" /f /reg:32',
                'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "CachedAUOptions" /t REG_DWORD /d 1 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "EnableFeaturedSoftware" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" /v "DODownloadMode" /t REG_DWORD /d 99 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "AllowAutoWindowsUpdateDownloadOverMeteredNetwork" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "IsContinuousRestartScheduled" /t REG_DWORD /d 0 /f /reg:64',
                'add "HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings" /v "RestartNotificationsAllowed2" /t REG_DWORD /d 0 /f /reg:64'
            )
            foreach ($cmd in $wuCmds) {
                $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
                cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
                if ([Environment]::Is64BitOperatingSystem) {
                    cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
                }
            }
            Invoke-BlockWin11AndPurgeKB5001716
            Log-Message "Windows 10 -> 11 upgrade hard-blocked and KB5001716 / Update Health Tools purged (Win10 only)." "SUCCESS"
            Log-Message "Windows Update policies applied: automatic updates & notifications disabled (Level 2); manual Check for updates preserved." "SUCCESS"
        }}
    }


    if ($controls["chk_wu_exclude_drivers"].IsChecked) {
        $actions += @{ Name = "Exclude Driver Updates from Windows Update (Dism++ Standard)"; Script = {
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "ExcludeWUDriversInQualityUpdate" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        }}
    }

    if ($controls["chk_wu_exclude_msrt"].IsChecked) {
        $actions += @{ Name = "Exclude MSRT from Windows Update (Dism++ Standard)"; Script = {
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\MRT" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\MRT" -Name "DontOfferThroughWUAU" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        }}
    }

    if ($controls["chk_wu_license_checks"].IsChecked) {
        $actions += @{ Name = "Disable Windows License Validation & Activation Scheduled Tasks"; Script = {
            Log-Message "Purging Windows License validation and activation tasks..." "INFO"
            $licenseTaskFolders = @(
                "\Microsoft\Windows\SoftwareProtectionPlatform",
                "\Microsoft\Windows\Windows Activation Technologies",
                "\Microsoft\Windows\Subscription",
                "\Microsoft\Windows\Clip"
            )
            foreach ($folder in $licenseTaskFolders) {
                try {
                    $ts = Get-ScheduledTask -TaskPath "$folder\*" -ErrorAction SilentlyContinue
                    foreach ($t in $ts) {
                        Disable-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -ErrorAction SilentlyContinue | Out-Null
                        Unregister-ScheduledTask -TaskName $t.TaskName -TaskPath $t.TaskPath -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
                        Log-Message "Disabled & Unregistered license task: $($t.TaskName)" "SUCCESS"
                    }
                } catch {}
            }
            $stubbornTasks = @(
                "\Microsoft\Windows\SoftwareProtectionPlatform\SvcRestartTask",
                "\Microsoft\Windows\SoftwareProtectionPlatform\SvcRestartTaskLogon",
                "\Microsoft\Windows\SoftwareProtectionPlatform\SvcRestartTaskNetwork",
                "\Microsoft\Windows\SoftwareProtectionPlatform\LicenseValidation",
                "\Microsoft\Windows\Windows Activation Technologies\ValidationTask",
                "\Microsoft\Windows\Windows Activation Technologies\ValidationTaskDeadline",
                "\Microsoft\Windows\Subscription\EnableLicenseAcquisition",
                "\Microsoft\Windows\Subscription\LicenseAcquisition",
                "\Microsoft\Windows\Clip\License Validation"
            )
            foreach ($st in $stubbornTasks) {
                schtasks.exe /change /tn "$st" /disable 2>$null | Out-Null
                schtasks.exe /delete /tn "$st" /f 2>$null | Out-Null
            }
            # Set Software Protection service to Demand/Manual so it does not auto-wake
            sc.exe config sppsvc start= demand 2>$null | Out-Null
            Log-Message "Windows License validation and activation background tasks purged." "SUCCESS"
        }}
    }

    if ($controls["chk_srv_office_tasks"] -and $controls["chk_srv_office_tasks"].IsChecked) {
        $actions += @{ Name = "Purge Office, AMD & WU Scheduled Tasks (v077)"; Script = {
            Log-Message "Purging Microsoft Office, AMD updater & WU Scheduled Start tasks..." "INFO"
            $purgeList = @(
                "\AMDInstallLauncher",
                "\AMDLinkUpdate",
                "\AMDScoSupportTypeUpdate",
                "\ModifyLinkUpdate",
                "\StartCN",
                "\Microsoft\Office\Office Automatic Updates 2.0",
                "\Microsoft\Office\Office ClickToRun Service Monitor",
                "\Microsoft\Office\Office Feature Updates",
                "\Microsoft\Office\Office Feature Updates Logon",
                "\Microsoft\Windows\WindowsUpdate\Scheduled Start"
            )
            foreach ($pt in $purgeList) {
                schtasks.exe /change /tn "$pt" /disable 2>$null | Out-Null
                schtasks.exe /delete /tn "$pt" /f 2>$null | Out-Null
            }
            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate" -Force | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\office\16.0\common\officeupdate" -Name "enableautomaticupdates" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            if (Test-Path "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration") {
                Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration" -Name "UpdatesEnabled" -Value "False" -Type String -Force -ErrorAction SilentlyContinue
            }
            if (Get-Service -Name "ClickToRunSvc" -ErrorAction SilentlyContinue) {
                sc.exe config ClickToRunSvc start= demand 2>$null | Out-Null
            }
            Log-Message "Office, AMD & WU Scheduled Start tasks purged successfully." "SUCCESS"
        }}
    }

    if ($controls["chk_sys_bsod_no_autoreboot"].IsChecked) {

        $actions += @{ Name = "Disable Auto-Reboot on BSOD"; Script = {

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "AutoReboot" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sys_small_minidump"].IsChecked) {

        $actions += @{ Name = "Configure Small Memory Minidump"; Script = {

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\CrashControl" -Name "CrashDumpEnabled" -Value 3 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sys_fast_startup_off"].IsChecked) {

        $actions += @{ Name = "Disable Fast Startup (Power)"; Script = {

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name "HiberbootEnabled" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sys_disable_remote_assist"].IsChecked) {

        $actions += @{ Name = "Disable Remote Assistance"; Script = {

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Remote Assistance" -Name "fAllowToGetHelp" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_sys_enable_photo_viewer"].IsChecked) {

        $actions += @{ Name = "Restore Classic Windows Photo Viewer"; Script = {

            $pvKey = "HKLM:\SOFTWARE\Microsoft\Windows Photo Viewer\Capabilities\FileAssociations"

            New-Item -Path $pvKey -Force -ErrorAction SilentlyContinue | Out-Null

            $pvVal = "PhotoViewer.FileAssoc.Tiff"

            @(".jpg", ".jpeg", ".png", ".bmp", ".gif", ".ico") | ForEach-Object {

                Set-ItemProperty -Path $pvKey -Name $_ -Value $pvVal -ErrorAction SilentlyContinue

            }

        }}

    }

    if ($controls["chk_sys_notepad_tweaks"].IsChecked) {

        $actions += @{ Name = "Notepad: Word Wrap & Status Bar"; Script = {

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Notepad" -Name "fWrap" -Value 1 -Type DWord -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Notepad" -Name "StatusBar" -Value 1 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    # 8. App Debloater

    if ($controls["chk_app_xbox"].IsChecked) {

        $actions += @{ Name = "Remove Xbox Packages & Disable Xbox Services"; Script = {

            $xboxApps = Get-AppxPackage -AllUsers *Xbox* -ErrorAction SilentlyContinue

            foreach ($x in $xboxApps) {

                Log-Message "Removing App: $($x.Name)..." "APPX"

                $x | Remove-AppxPackage -ErrorAction SilentlyContinue

            }

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Xbox*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

            foreach ($xs in @("XblAuthManager", "XblGameSave", "XboxGipSvc", "XboxNetApiSvc")) {
                if (Get-Service -Name $xs -ErrorAction SilentlyContinue) {
                    Stop-Service -Name $xs -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $xs -StartupType Disabled -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$xs" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
                }
            }
            Log-Message "Xbox packages removed and Xbox services disabled." "SUCCESS"

        }}

    }

    if ($controls["chk_app_gamebar_disable"].IsChecked) {
        $actions += @{ Name = "Disable Xbox Game Bar Recording & Controller Shortcut"; Script = {
            Log-Message "Disabling Xbox Game Bar recording & controller button Win+G shortcut..." "INFO"
            New-Item -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\System\GameConfigStore" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR" -Name "AllowGameDVR" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            New-Item -Path "HKCU:\Software\Microsoft\GameBar" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "UseNexusForGameBarEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AllowAutoGameMode" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\GameBar" -Name "AutoGameModeEnabled" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            Log-Message "Xbox Game Bar recording & Controller shortcut disabled." "SUCCESS"
        }}
    }

    if ($controls["chk_app_games"].IsChecked) {

        $actions += @{ Name = "Remove Promo Games & Stubs"; Script = {

            $gList = @("*CandyCrush*", "*SolitaireCollection*", "*TikTok*", "*Disney*", "*Spotify*")

            foreach ($g in $gList) {

                $gApps = Get-AppxPackage -AllUsers $g -ErrorAction SilentlyContinue

                foreach ($app in $gApps) {

                    Log-Message "Removing App: $($app.Name)..." "APPX"

                    $app | Remove-AppxPackage -ErrorAction SilentlyContinue

                }

                Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like $g } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

            }

        }}

    }

    if ($controls["chk_app_news"].IsChecked) {

        $actions += @{ Name = "Remove MSN News, Weather & Finance"; Script = {

            $nList = @("*BingNews*", "*BingWeather*", "*BingSports*", "*BingFinance*")

            foreach ($n in $nList) {

                $nApps = Get-AppxPackage -AllUsers $n -ErrorAction SilentlyContinue

                foreach ($app in $nApps) {

                    Log-Message "Removing App: $($app.Name)..." "APPX"

                    $app | Remove-AppxPackage -ErrorAction SilentlyContinue

                }

                Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like $n } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

            }

        }}

    }

    if ($controls["chk_app_office_stub"].IsChecked) {

        $actions += @{ Name = "Completely Remove Demo/Trial Microsoft Office & Commercial Trialware"; Script = {

            Log-Message "Purging demo Microsoft Office (1-month trial) & sponsored trial bloatware..." "INFO"
            $officeStubs = @(
                "*MicrosoftOfficeHub*",
                "*Office.OneNote*",
                "*Microsoft.Office.Desktop*",
                "*MyOffice*",
                "*Microsoft365*",
                "*Clipchamp*",
                "*Spotify*",
                "*Disney*",
                "*Netflix*",
                "*Amazon*",
                "*TikTok*",
                "*CandyCrush*",
                "*MarchofEmpires*",
                "*BubbleWitch*"
            )
            foreach ($p in $officeStubs) {
                Get-AppxPackage -AllUsers -Name $p -ErrorAction SilentlyContinue | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
                Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.PackageName -like $p -or $_.DisplayName -like $p } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue
            }
            Log-Message "Demo Office and commercial trialware removed." "SUCCESS"

        }}

    }

    if ($controls["chk_app_clipchamp"].IsChecked) {

        $actions += @{ Name = "Remove Clipchamp Video Editor"; Script = {

            Get-AppxPackage -AllUsers *Clipchamp* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*Clipchamp*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_app_people"].IsChecked) {

        $actions += @{ Name = "Remove People & Legacy Mail"; Script = {

            Get-AppxPackage -AllUsers *People* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*People*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_app_feedback"].IsChecked) {

        $actions += @{ Name = "Remove Feedback Hub"; Script = {

            Get-AppxPackage -AllUsers *WindowsFeedbackHub* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*WindowsFeedbackHub*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_app_get_help"].IsChecked) {

        $actions += @{ Name = "Remove Get Help & Tips"; Script = {

            Get-AppxPackage -AllUsers *GetHelp* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxPackage -AllUsers *Getstarted* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_app_phone"].IsChecked) {

        $actions += @{ Name = "Remove Phone Link App"; Script = {

            Get-AppxPackage -AllUsers *YourPhone* -ErrorAction SilentlyContinue | Remove-AppxPackage -ErrorAction SilentlyContinue

            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like "*YourPhone*" } | Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue

        }}

    }

    # 9. Services & Performance Tuning

    if ($controls["chk_srv_sysmain"].IsChecked) {

        $actions += @{ Name = "Disable SysMain / Superfetch"; Script = {

            Stop-Service -Name "SysMain" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "SysMain" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\SysMain" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_indexing"].IsChecked) {

        $actions += @{ Name = "Disable Windows Search Indexing"; Script = {

            Stop-Service -Name "WSearch" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "WSearch" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\WSearch" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_remote_reg"].IsChecked) {

        $actions += @{ Name = "Disable Remote Registry Service"; Script = {

            Stop-Service -Name "RemoteRegistry" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "RemoteRegistry" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\RemoteRegistry" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_delivery_opt"].IsChecked) {

        $actions += @{ Name = "Disable Delivery Optimization P2P"; Script = {

            Stop-Service -Name "DoSvc" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "DoSvc" -StartupType Disabled -ErrorAction SilentlyContinue

            New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Force -ErrorAction SilentlyContinue | Out-Null

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" -Name "DODownloadMode" -Value 0 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_reserved_storage"].IsChecked) {

        $actions += @{ Name = "Disable Windows Reserved Storage"; Script = {

            Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\ReserveManager" -Name "ShippedWithReserves" -Value 0 -Type DWord -ErrorAction SilentlyContinue

            try { dism.exe /Online /Set-ReservedStorageState /State:Disabled /Quiet } catch {}

        }}

    }

    if ($controls["chk_srv_hibernation"].IsChecked) {

        $actions += @{ Name = "Disable Hibernation & Delete hiberfil.sys"; Script = {

            powercfg.exe /hibernate off 2>$null | Out-Null

        }}

    }

    if ($controls["chk_srv_power_plan"].IsChecked) {
        $actions += @{ Name = "Configure Optimal Power Plan (Balanced for Laptops, High Perf for Desktops)"; Script = {
            $balancedGuid = "381b4222-f694-41f0-9685-ff5bb260df2e"
            $highGuid     = "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
            $ultimateGuid = "e9a42b02-d5df-448d-aa00-03f14749eb61"

            $chassis = (Get-CimInstance Win32_SystemEnclosure -ErrorAction SilentlyContinue).ChassisTypes
            $isLaptop = ($chassis -match "8|9|10|11|12|14|18|21|30|31|32" -or (Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue))

            # Purge any redundant duplicated schemes
            $allPlans = powercfg.exe /list | Where-Object { $_ -match "GUID схемы питания:\s+([a-f0-9\-]+)" }
            foreach ($pLine in $allPlans) {
                if ($pLine -match "GUID схемы питания:\s+([a-f0-9\-]+)") {
                    $g = $matches[1].Trim()
                    if ($g -ne $balancedGuid -and $g -ne $highGuid -and $g -ne $ultimateGuid) {
                        powercfg.exe /delete $g 2>$null | Out-Null
                    }
                }
            }

            if ($isLaptop) {
                powercfg.exe -setactive $balancedGuid 2>$null | Out-Null
                Log-Message "Laptop/APU detected: Activated Balanced power plan to ensure full GPU TDP headroom." "SUCCESS"
            } else {
                $curList = powercfg.exe /list
                if ($curList -match $highGuid) {
                    powercfg.exe -setactive $highGuid 2>$null | Out-Null
                    Log-Message "Desktop workstation: Activated High Performance power plan." "SUCCESS"
                } else {
                    powercfg.exe -setactive $balancedGuid 2>$null | Out-Null
                    Log-Message "Desktop workstation: Activated Balanced power plan." "SUCCESS"
                }
            }
        }}
    }

    if ($controls["chk_srv_power_sleep_screen"].IsChecked) {
        $actions += @{ Name = "Configure Power & Sleep Timeouts (Screen Never, Sleep DC 30m / AC Never, Screensaver 10m)"; Script = {
            Log-Message "Configuring display and sleep timeouts (Screen Never, Sleep DC 30m / AC Never)..." "INFO"
            try {
                powercfg.exe /change monitor-timeout-ac 0 2>$null | Out-Null
                powercfg.exe /change monitor-timeout-dc 0 2>$null | Out-Null
                powercfg.exe /change standby-timeout-ac 0 2>$null | Out-Null
                powercfg.exe /change standby-timeout-dc 30 2>$null | Out-Null
            } catch {}

            New-Item -Path "HKCU:\Control Panel\Desktop" -Force -ErrorAction SilentlyContinue | Out-Null
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "ScreenSaveTimeOut" -Value "600" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "ScreenSaverIsSecure" -Value "0" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "ScreenSaveActive" -Value "1" -Type String -Force -ErrorAction SilentlyContinue
            $saverPath = if (Test-Path "$env:SystemRoot\X-SAVER3.SCR") { "$env:SystemRoot\X-SAVER3.SCR" } elseif (Test-Path "$env:SystemRoot\system32\scrnsave.scr") { "$env:SystemRoot\system32\scrnsave.scr" } else { "C:\Windows\X-SAVER3.SCR" }
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "SCRNSAVE.EXE" -Value $saverPath -Type String -Force -ErrorAction SilentlyContinue
            Log-Message "Display timeouts (Never), Sleep (30m DC / Never AC) & Screensaver (10m) configured." "SUCCESS"
        }}
    }

    if ($controls["chk_srv_ssd_trim"].IsChecked) {
        $actions += @{ Name = "Deep SSD & NVMe M.2 Performance Optimization & ReTrim"; Script = {
            Log-Message "Configuring maximum SSD & NVMe M.2 filesystem optimizations..." "INFO"

            # 1. Enforce TRIM / Delete Notification for SSD / NVMe
            cmd.exe /c "fsutil.exe behavior set DisableDeleteNotify 0" 2>$null | Out-Null

            # 2. Disable LastAccess timestamps on NTFS (saves high-frequency write cycles on SSD)
            cmd.exe /c "fsutil.exe behavior set disablelastaccess 1" 2>$null | Out-Null

            # 3. Expand NTFS memory cache pool (NtfsMemoryUsage=2) to maximize NVMe/SSD I/O bandwidth
            cmd.exe /c "fsutil.exe behavior set NtfsMemoryUsage 2" 2>$null | Out-Null

            # 4. Disable 8.3 short filename generation (disable8dot3=1) to eliminate legacy directory overhead
            cmd.exe /c "fsutil.exe behavior set disable8dot3 1" 2>$null | Out-Null

            # 5. Disable HDD Scheduled Defragmentation (unnecessary wear on SSD/NVMe)
            Disable-ScheduledTask -TaskPath "\Microsoft\Windows\Defrag\" -TaskName "ScheduledDefrag" -ErrorAction SilentlyContinue
            cmd.exe /c "schtasks.exe /change /tn `"\Microsoft\Windows\Defrag\ScheduledDefrag`" /disable" 2>$null | Out-Null

            # 6. Disable Superfetch / SysMain and Prefetcher in Registry (HDD relics obsolete on SSD/NVMe)
            $memMgr = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters"
            if (Test-Path $memMgr) {
                Set-ItemProperty -Path $memMgr -Name "EnablePrefetcher" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
                Set-ItemProperty -Path $memMgr -Name "EnableSuperfetch" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
            }

            # 7. Execute active ReTrim across all attached SSD / NVMe fixed volumes
            Get-Volume -ErrorAction SilentlyContinue | Where-Object { $_.DriveType -eq "Fixed" -and $_.DriveLetter } | ForEach-Object {
                $dl = $_.DriveLetter
                Log-Message "Executing active ReTrim optimization on Drive ${dl}:..." "INFO"
                Optimize-Volume -DriveLetter $dl -ReTrim -Verbose -ErrorAction SilentlyContinue
            }

            Log-Message "Deep SSD & NVMe M.2 optimizations applied successfully." "SUCCESS"
        }}
    }

    if ($controls["chk_srv_pagefile_auto"].IsChecked) {

        $actions += @{ Name = "Configure Smart Dynamic Pagefile on C:"; Script = {

            Log-Message "Calculating optimal dynamic pagefile for Drive C:..." "INFO"

            try {

                # 1. Query Physical RAM (MB)
                $compSys = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
                $ramMB = if ($compSys -and $compSys.TotalPhysicalMemory) {
                    [math]::Round($compSys.TotalPhysicalMemory / 1MB)
                } else {
                    8192
                }

                # 2. Query Disk C: Free Space & Existing pagefile size
                $cDrive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -ErrorAction SilentlyContinue
                $rawFreeMB = if ($cDrive -and $cDrive.FreeSpace) { [math]::Floor($cDrive.FreeSpace / 1MB) } else { 10240 }

                # Check if pagefile.sys exists on C: to count its allocated space as reusable
                $pfItem = Get-Item "C:\pagefile.sys" -Force -ErrorAction SilentlyContinue
                $pfCurrentMB = if ($pfItem) { [math]::Ceiling($pfItem.Length / 1MB) } else { 0 }
                $effectiveFreeMB = $rawFreeMB + $pfCurrentMB

                # 3. Ultarix-Grade Pagefile Logic (4096 - 8192 MB standard to prevent 0xe0000008 OOM crashes on 32-bit/4GB PCs):
                $baseInit = 4096
                $baseMax  = 8192

                # 4. Free Space Guard for Disk C:
                # Guarantee at least 4 GB remains free on C:; if >= 14 GB effective free space, apply full 4096-8192 MB
                if ($effectiveFreeMB -ge 14336) {
                    $calcInit = 4096
                    $calcMax  = 8192
                } else {
                    $safeMinRemain = [math]::Max(2048, $effectiveFreeMB - 4096)
                    $calcMax = [math]::Min($baseMax, $safeMinRemain)
                    if ($calcMax -lt 2048) { $calcMax = 2048 }
                    $calcInit = [math]::Min($baseInit, [math]::Max(2048, [math]::Floor($calcMax / 2)))
                    if ($calcInit -gt $calcMax) { $calcInit = $calcMax }
                }

                Log-Message ("Detected RAM: {0} MB | C: Effective Free: {1} MB | Pagefile: {2} MB - {3} MB (Elastic)" -f $ramMB, $effectiveFreeMB, $calcInit, $calcMax) "INFO"

                # 5. Apply Pagefile Settings via Registry & WMI / CIM
                # Disable Windows automatic management so custom range takes effect
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "AutomaticManagedPagefile" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

                # Centralize pagefile strictly on C: (removes pagefile from other drives)
                $pagefileSetting = "C:\pagefile.sys $calcInit $calcMax"
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "PagingFiles" -Value @($pagefileSetting) -Type MultiString -Force -ErrorAction SilentlyContinue

                # CIM update for live management
                try {
                    $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction Stop
                    $cs.AutomaticManagedPagefile = $false
                    $cs | Set-CimInstance -ErrorAction SilentlyContinue
                    Get-CimInstance Win32_PageFileSetting -ErrorAction SilentlyContinue | Remove-CimInstance -ErrorAction SilentlyContinue
                    New-CimInstance -ClassName Win32_PageFileSetting -Property @{
                        Name = "C:\pagefile.sys"
                        InitialSize = [uint32]$calcInit
                        MaximumSize = [uint32]$calcMax
                    } -ErrorAction SilentlyContinue | Out-Null
                } catch {}

                Log-Message ("Smart dynamic pagefile configured on C: ({0} MB - {1} MB). Active upon reboot." -f $calcInit, $calcMax) "SUCCESS"

            } catch {

                Log-Message ("Failed to configure pagefile: " + $_.Exception.Message) "WARN"

            }

        }}

    }



    if ($controls["chk_srv_visual_appearance"].IsChecked) {

        $actions += @{ Name = "Visual Effects: Adjust for Best Appearance (Enable all visual effects & font smoothing)"; Script = {

            # 1. Explorer VisualFXSetting: 1 = Best Appearance (Обеспечить наилучший вид)
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" -Name "VisualFXSetting" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

            # 2. Desktop & Window Metrics (DragFullWindows, FontSmoothing, MinAnimate, Shadows)
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothing" -Value "2" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "FontSmoothingType" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "DragFullWindows" -Value "1" -Type String -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "CursorShadow" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop" -Name "UserPreferencesMask" -Value ([byte[]](0x9E,0x3E,0x07,0x80,0x12,0x00,0x00,0x00)) -Type Binary -Force -ErrorAction SilentlyContinue

            if (-not (Test-Path "HKCU:\Control Panel\Desktop\WindowMetrics")) {
                New-Item -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Force -ErrorAction SilentlyContinue | Out-Null
            }
            Set-ItemProperty -Path "HKCU:\Control Panel\Desktop\WindowMetrics" -Name "MinAnimate" -Value "1" -Type String -Force -ErrorAction SilentlyContinue

            # 3. Advanced Explorer Effects (Taskbar animations, Listview shadow/alpha, DropShadow, IconsOnly=0)
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAnimations" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ListviewAlphaSelect" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "ListviewShadow" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "DropShadow" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "IconsOnly" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue

            # 4. Desktop Window Manager (DWM) Aero Peek & Thumbnails
            if (-not (Test-Path "HKCU:\Software\Microsoft\Windows\DWM")) {
                New-Item -Path "HKCU:\Software\Microsoft\Windows\DWM" -Force -ErrorAction SilentlyContinue | Out-Null
            }
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "Composition" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "CompositionPolicy" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "EnableAeroPeek" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\DWM" -Name "AlwaysHibernateThumbnails" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_pca"].IsChecked) {

        $actions += @{ Name = "Disable Program Compatibility Assistant (PcaSvc)"; Script = {

            Stop-Service -Name "PcaSvc" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "PcaSvc" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\PcaSvc" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_trkwks"].IsChecked) {

        $actions += @{ Name = "Disable Distributed Link Tracking (TrkWks)"; Script = {

            Stop-Service -Name "TrkWks" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "TrkWks" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\TrkWks" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_iphlpsvc"].IsChecked) {

        $actions += @{ Name = "Disable IP Helper Service (iphlpsvc)"; Script = {

            Stop-Service -Name "iphlpsvc" -Force -ErrorAction SilentlyContinue

            Set-Service -Name "iphlpsvc" -StartupType Disabled -ErrorAction SilentlyContinue

            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\iphlpsvc" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_srv_oem_lenovo"].IsChecked) {
        $actions += @{ Name = "Purge / Disable Lenovo ImController Bloatware & Services"; Script = {
            Log-Message "Auditing Lenovo components and background ImController services..." "INFO"
            $mfg = try { (Get-CimInstance -ClassName Win32_ComputerSystem -ErrorAction SilentlyContinue).Manufacturer } catch { "" }
            $isLenovo = ($mfg -and $mfg -match "Lenovo")

            # 1. Terminate all Lenovo processes
            Stop-Process -Name "Lenovo.Modern.ImController*", "LenovoVantage*", "ClientBrokerAgent*" -Force -ErrorAction SilentlyContinue

            # 2. Process Lenovo services with Critical Hardware & Thermal Whitelist
            $criticalWhitelist = @('LITSSVC', 'IBMPMSVC', 'IBMPMDRV', 'LenovoFnAndFunctionKeys', 'LPlatSvc')
            $lenovoServices = Get-Service -ErrorAction SilentlyContinue | Where-Object {
                $_.Name -match '^Lenovo|^ImController' -or $_.DisplayName -match 'Lenovo|ImController|System Interface Foundation'
            }
            foreach ($svc in $lenovoServices) {
                if ($svc.Name -in $criticalWhitelist -or $svc.DisplayName -match 'ITS|Thermal Solution|Power Management|Fn and function') {
                    Set-Service -Name $svc.Name -StartupType Automatic -ErrorAction SilentlyContinue
                    Start-Service -Name $svc.Name -ErrorAction SilentlyContinue
                    Log-Message "Preserved critical Lenovo thermal/power service: $($svc.Name)" "INFO"
                    continue
                }

                Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
                if (-not $isLenovo) {
                    sc.exe delete $svc.Name 2>$null | Out-Null
                    Log-Message "Non-Lenovo system: Deleted service $($svc.Name)" "SUCCESS"
                } else {
                    Set-Service -Name $svc.Name -StartupType Disabled -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($svc.Name)" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
                    Log-Message "Lenovo device: Disabled background service $($svc.Name)" "SUCCESS"
                }
            }

            # 3. Deep recursive deletion of ALL Lenovo scheduled tasks (Plugins, TimeBasedEvents, BatteryGauge, Power Manager, etc.)
            try {
                # Method A: Get-ScheduledTask across all nested paths
                $allTasks = Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.TaskPath -like "\Lenovo*" -or $_.TaskName -like "*Lenovo*" }
                foreach ($lt in $allTasks) {
                    if ($lt.TaskName -notmatch '^(GIN|RustDesk)') {
                        Disable-ScheduledTask -TaskName $lt.TaskName -TaskPath $lt.TaskPath -ErrorAction SilentlyContinue | Out-Null
                        Unregister-ScheduledTask -TaskName $lt.TaskName -TaskPath $lt.TaskPath -Confirm:$false -ErrorAction SilentlyContinue | Out-Null
                        Log-Message "Purged Lenovo task: $($lt.TaskPath)$($lt.TaskName)" "SUCCESS"
                    }
                }
                # Method B: Direct schtasks deletion for nested and GUID-named tasks (e.g. ImController\TimeBasedEvents)
                $knownLenovoTasks = @(
                    "\Lenovo\BatteryGauge\*",
                    "\Lenovo\ImController\Plugins\LenovoSystemUpdatePlugin_DailySchedule",
                    "\Lenovo\ImController\Plugins\*",
                    "\Lenovo\ImController\TimeBasedEvents\*",
                    "\Lenovo\Power Manager\*",
                    "\Lenovo\Vantage\*"
                )
                try {
                    $rawSch = schtasks.exe /query /fo csv 2>$null | ConvertFrom-Csv
                    foreach ($row in $rawSch) {
                        $tn = $row.TaskName
                        if ($tn -and $tn -like "\Lenovo*") {
                            schtasks.exe /change /tn "$tn" /disable 2>$null | Out-Null
                            schtasks.exe /delete /tn "$tn" /f 2>$null | Out-Null
                            Log-Message "schtasks forced deletion: $tn" "SUCCESS"
                        }
                    }
                } catch {}
                # Method C: Delete empty Lenovo task folders
                $lenovoTaskFolders = @(
                    "\Lenovo\ImController\Plugins",
                    "\Lenovo\ImController\TimeBasedEvents",
                    "\Lenovo\ImController",
                    "\Lenovo\BatteryGauge",
                    "\Lenovo\Power Manager",
                    "\Lenovo"
                )
                foreach ($ltf in $lenovoTaskFolders) {
                    schtasks.exe /delete /tn "$ltf" /f 2>$null | Out-Null
                }
            } catch {}

            # 3.1 Purge Lenovo autostart registry entries
            $lenovoRunVals = @("Lenovo Vantage", "LenovoVantage", "Lenovo Hotkeys", "Lenovo Quick Clean", "Lenovo Welcome", "Lenovo Vantage Toolbar", "ImController")
            foreach ($rk in @("HKCU:\Software\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run", "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run")) {
                foreach ($val in $lenovoRunVals) {
                    Remove-ItemProperty -Path $rk -Name $val -Force -ErrorAction SilentlyContinue
                }
            }

            # 4. Remove directories if not Lenovo (or ImController on Lenovo)
            if (-not $isLenovo) {
                $lenovoDirs = @(
                    "$env:SystemRoot\Lenovo",
                    "$env:ProgramData\Lenovo",
                    "$env:ProgramFiles\Lenovo",
                    "${env:ProgramFiles(x86)}\Lenovo"
                )
                foreach ($ld in $lenovoDirs) {
                    if (Test-Path $ld) {
                        takeown.exe /F $ld /R /D Y 2>$null | Out-Null
                        icacls.exe $ld /grant administrators:F /T /C /Q 2>$null | Out-Null
                        Remove-Item -Path $ld -Recurse -Force -ErrorAction SilentlyContinue
                        Log-Message "Purged non-Lenovo folder: $ld" "SUCCESS"
                    }
                }
            } else {
                if (Test-Path "$env:SystemRoot\Lenovo\ImController") {
                    takeown.exe /F "$env:SystemRoot\Lenovo\ImController" /R /D Y 2>$null | Out-Null
                    icacls.exe "$env:SystemRoot\Lenovo\ImController" /grant administrators:F /T /C /Q 2>$null | Out-Null
                    Remove-Item -Path "$env:SystemRoot\Lenovo\ImController" -Recurse -Force -ErrorAction SilentlyContinue
                    Log-Message "Purged ImController bloat folder on Lenovo device." "SUCCESS"
                }
            }
        }}
    }

    if ($controls["chk_srv_startup_apps_clean"].IsChecked) {
        $actions += @{ Name = "Hardcore Purge of Third-Party Autostart Programs (Manual Launch Only)"; Script = {
            Log-Message "Auditing and purging third-party programs from Run keys & Startup folders..." "INFO"

            # Whitelist: NEVER touch Vladimir's tools, MEGAsync, remote access, or core security tray
            $whitelistPattern = '^(GIN|AntiGravity|RustDesk|MEGAsync|MEGA|SecurityHealth|WindowsDefender|GIN-)'

            # 1. Clean Registry Run & RunOnce keys
            $runKeyPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce",
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce"
            )

            # Third-party bloat patterns in Run keys to eradicate
            $bloatPatterns = @(
                'Lenovo', 'Vantage', 'ImController',
                'OfficeSyncProcess', 'Lync', 'Teams', 'OneDrive', 'OneNote',
                'Driver Booster', 'IObit', 'CCleaner',
                'Adobe', 'Acrobat', 'CCXProcess', 'AGMService',
                'Discord', 'Spotify', 'Steam', 'EpicGames', 'Skype', 'Viber', 'Telegram',
                'Chrome', 'GoogleUpdate', 'Edge', 'MicrosoftEdge', 'Opera',
                'Waves', 'MaxxAudio', 'Intel Graphics', 'igfx'
            )

            foreach ($rk in $runKeyPaths) {
                if (Test-Path $rk) {
                    $props = (Get-Item -Path $rk -ErrorAction SilentlyContinue).Property
                    foreach ($p in $props) {
                        if ($p -match $whitelistPattern) { continue }
                        $val = try { (Get-ItemProperty -Path $rk -Name $p -ErrorAction SilentlyContinue).$p } catch { "" }

                        $isBloat = $false
                        foreach ($bp in $bloatPatterns) {
                            if ($p -match $bp -or ($val -and $val -match $bp)) {
                                $isBloat = $true
                                break
                            }
                        }
                        if ($isBloat) {
                            Remove-ItemProperty -Path $rk -Name $p -Force -ErrorAction SilentlyContinue
                            Log-Message "Purged autostart entry [$rk]: $p" "SUCCESS"
                        }
                    }
                }
            }

            # 2. Clean Startup folders (.lnk / .bat / .cmd)
            $startupFolders = @(
                "C:\ProgramData\Microsoft\Windows\Start Menu\Programs\Startup",
                "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
            )
            Get-ChildItem -Path "C:\Users" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $uStartup = "$($_.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup"
                if (Test-Path $uStartup) { $startupFolders += $uStartup }
            }
            $startupFolders = $startupFolders | Select-Object -Unique

            foreach ($sf in $startupFolders) {
                if (Test-Path $sf) {
                    Get-ChildItem -Path $sf -File -ErrorAction SilentlyContinue | ForEach-Object {
                        $fName = $_.Name
                        if ($fName -match $whitelistPattern) { return }
                        foreach ($bp in $bloatPatterns) {
                            if ($fName -match $bp) {
                                Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue
                                Log-Message "Purged startup shortcut: $($_.FullName)" "SUCCESS"
                                break
                            }
                        }
                    }
                }
            }
            Log-Message "Third-party autostart programs purged successfully (Manual launch only)." "SUCCESS"
        }}
    }

    if ($controls["chk_srv_intel_graphics"].IsChecked) {
        $actions += @{ Name = "Disable Intel Graphics Background Services & Tray / Hotkey Modules"; Script = {
            Log-Message "Disabling Intel Graphics background services and helper processes..." "INFO"
            # 1. Terminate running helper processes
            Stop-Process -Name "igfxCUIService", "igfxEM", "igfxHK", "igfxTray", "hkcmd", "igfxpers" -Force -ErrorAction SilentlyContinue

            # 2. Disable Intel helper services
            $intelServices = @("igfxCUIService1.0.0.0", "igfxCUIService", "LMS", "cphs", "jhi_service", "ESRV_SVC_QUEENCREEK", "IntelAudioService", "dptftcs")
            foreach ($s in $intelServices) {
                if (Get-Service -Name $s -ErrorAction SilentlyContinue) {
                    Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
                    Set-Service -Name $s -StartupType Disabled -ErrorAction SilentlyContinue
                    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$s" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
                }
            }

            # 3. Clean Run keys in Registry
            $runPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
            )
            $intelRunValues = @("IgfxTray", "HotKeysCmds", "Persistence", "IntelGraphicsAdmin")
            foreach ($rp in $runPaths) {
                foreach ($rv in $intelRunValues) {
                    Remove-ItemProperty -Path $rp -Name $rv -Force -ErrorAction SilentlyContinue
                }
            }
            Log-Message "Intel Graphics background services and auto-start modules disabled." "SUCCESS"
        }}
    }

    if ($controls["chk_srv_conexant_audio"].IsChecked) {
        $actions += @{ Name = "Disable Conexant Audio Background Services & Windows Audio Enhancements"; Script = {
            Log-Message "Stopping and disabling Conexant Audio background services and Audio Enhancements..." "INFO"
            # 1. Terminate running Conexant helper processes
            Stop-Process -Name "CxUIU32", "CxUIU64", "CxAudS64", "CxUtil64", "CxHSSvc" -Force -ErrorAction SilentlyContinue

            # 2. Disable all services starting with Cx*
            $cxServices = Get-Service -Name "Cx*" -ErrorAction SilentlyContinue
            foreach ($svc in $cxServices) {
                Stop-Service -Name $svc.Name -Force -ErrorAction SilentlyContinue
                Set-Service -Name $svc.Name -StartupType Disabled -ErrorAction SilentlyContinue
                Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$($svc.Name)" -Name "Start" -Value 4 -Type DWord -ErrorAction SilentlyContinue
                Log-Message "Disabled service: $($svc.Name)" "SUCCESS"
            }

            # 3. Disable Windows Audio Enhancements (3D/Echo/FX) on all Render endpoints
            $renderRoot = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render"
            if (Test-Path $renderRoot) {
                Get-ChildItem $renderRoot -ErrorAction SilentlyContinue | ForEach-Object {
                    $prop = Join-Path $_.PSPath "Properties"
                    if (Test-Path $prop) {
                        Set-ItemProperty -Path $prop -Name "{1da5d803-d492-4edd-8c23-e0c0ffee7f0e},5" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
                    }
                }
                Log-Message "Disabled Audio Enhancements on all Render endpoints." "SUCCESS"
            }

            # 4. Keep Microsoft Store InstallService Manual and stopped when idle
            if (Get-Service -Name "InstallService" -ErrorAction SilentlyContinue) {
                Stop-Service -Name "InstallService" -Force -ErrorAction SilentlyContinue
                Set-Service -Name "InstallService" -StartupType Manual -ErrorAction SilentlyContinue
            }
        }}
    }

    # Ensure LAN Network Discovery, Printing, Accounting Database & SMB Services are always running (Ultarix Standard)
    $actions += @{ Name = "Ensure LAN Discovery, Printing, SMB & Accounting Services (Private Profile, Firewall, SMB, Spooler, NexusDB)"; Script = {
        # 1. Switch active and stored Network Profiles to Private (Doma/Kancelar) so Firewall never blocks local LAN
        try {
            Get-NetConnectionProfile -ErrorAction SilentlyContinue | Where-Object { $_.NetworkCategory -ne "Private" } | Set-NetConnectionProfile -NetworkCategory Private -ErrorAction SilentlyContinue
            Get-ChildItem "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles" -ErrorAction SilentlyContinue | ForEach-Object {
                Set-ItemProperty -Path $_.PSPath -Name "Category" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            }
        } catch {}

        # 2. Enable Guest SMB Auth, Admin Mapped Drives (EnableLinkedConnections), and UNC Script Execution (DisableUNCCheck)
        $sysPol = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
        if (-not (Test-Path $sysPol)) { New-Item -Path $sysPol -Force -ErrorAction SilentlyContinue | Out-Null }
        Set-ItemProperty -Path $sysPol -Name "EnableLinkedConnections" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $sysPol -Name "EnableLUA" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorAdmin" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $sysPol -Name "ConsentPromptBehaviorUser" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $sysPol -Name "PromptOnSecureDesktop" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $sysPol -Name "FilterAdministratorToken" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "ServiceDll" -Value "%SystemRoot%\System32\wkssvc.dll" -Type ExpandString -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "AllowInsecureGuestAuth" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanWorkstation\Parameters" -Name "RequireSecuritySignature" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LanmanWorkstation" -Name "AllowInsecureGuestAuth" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKLM:\SOFTWARE\Microsoft\Command Processor" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Command Processor" -Name "DisableUNCCheck" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        New-Item -Path "HKCU:\Software\Microsoft\Command Processor" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "HKCU:\Software\Microsoft\Command Processor" -Name "DisableUNCCheck" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue

    # Autonomous Taskbar Search Box Suppression (completely hide Search box/pill from Windows 10/11 Taskbar)
    $global:tbSearchCmds = @(
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "SearchOnTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Policies\Microsoft\Windows\Windows Search" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Policies\Microsoft\Windows\Explorer" /v "DisableSearchBoxSuggestions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarModePolicy" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:32',
        'add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v "SearchboxTaskbarMode" /t REG_DWORD /d 0 /f /reg:64'
    )
    foreach ($cmd in $global:tbSearchCmds) {
        $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
        cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
        if ([Environment]::Is64BitOperatingSystem) {
            cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
        }
    }

        # 3. Guarantee core LAN, Discovery, Printing, Compatibility & Link Tracking services are Automatic and Running
        $coreLanServices = @("FDResPub", "fdPHost", "LanmanWorkstation", "LanmanServer", "lmhosts", "Dnscache", "Spooler", "NlaSvc", "netprofm", "SSDPSRV", "upnphost")
        foreach ($svcName in $coreLanServices) {
            Set-Service -Name $svcName -StartupType Automatic -ErrorAction SilentlyContinue
            Start-Service -Name $svcName -ErrorAction SilentlyContinue
        }

        # 4. Protect Accounting Database Services if present (NexusDB / FORM studio / SQL Server DUEL / Firebird)
        if (Get-Service -Name "FSServer412Service" -ErrorAction SilentlyContinue) {
            Set-Service -Name "FSServer412Service" -StartupType Automatic -ErrorAction SilentlyContinue
            Start-Service -Name "FSServer412Service" -ErrorAction SilentlyContinue
        }
        Get-Service -Name "MSSQL*", "Firebird*", "nxServer*" -ErrorAction SilentlyContinue | ForEach-Object {
            if ($_.StartType -ne "Disabled") {
                Start-Service -Name $_.Name -ErrorAction SilentlyContinue
            }
        }

        # 5. Enable Windows Firewall rules for Network Discovery, File and Printer Sharing, and Accounting DB ports
        netsh.exe advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes >$null 2>&1
        netsh.exe advfirewall firewall set rule group="Network Discovery" new enable=Yes >$null 2>&1
        netsh.exe advfirewall firewall set rule group="@FirewallAPI.dll,-28502" new enable=Yes >$null 2>&1
        netsh.exe advfirewall firewall set rule group="@FirewallAPI.dll,-28752" new enable=Yes >$null 2>&1

        # 6. Ensure NIC Task Offload is enabled for stable Gigabit SMB & NexusDB throughput
        netsh.exe int ip set global taskoffload=enabled >$null 2>&1

        Log-Message "LAN Network Profile (Private), Firewall Rules, Printing (Spooler), SMB & Accounting Services active." "SUCCESS"
    }}

    # 10. Cache & Deep Cleaning

    if ($controls["chk_clean_user_temp"].IsChecked) {

        $actions += @{ Name = "Clean User Temp Directories"; Script = {

            Remove-Item -Path "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue

            Remove-Item -Path "$env:LOCALAPPDATA\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_clean_win_temp"].IsChecked) {

        $actions += @{ Name = "Clean Windows Temp Directory"; Script = {

            Remove-Item -Path "$env:SystemRoot\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_clean_soft_dist"].IsChecked) {

        $actions += @{ Name = "Clean SoftwareDistribution & Update Caches (v079)"; Script = {

            foreach ($s in @("UsoSvc", "wuauserv", "DoSvc", "bits")) {
                Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
                cmd.exe /c "sc.exe stop $s" 2>$null | Out-Null
            }

            foreach ($cPath in @(
                "$env:SystemRoot\SoftwareDistribution\Download\*",
                "$env:SystemRoot\SoftwareDistribution\DataStore\*",
                "$env:SystemRoot\SoftwareDistribution\PostRebootEventCache.V2\*",
                "$env:SystemRoot\ServiceProfiles\NetworkService\AppData\Local\Microsoft\Windows\DeliveryOptimization\Cache\*",
                "$env:ProgramData\USOPrivate\UpdateStore\*"
            )) {
                Remove-Item -Path $cPath -Recurse -Force -ErrorAction SilentlyContinue
            }

            # NOTE: Never start wuauserv/UsoSvc here, keeping updates strictly stopped & manual

        }}

    }

    if ($controls["chk_clean_thumb_cache"].IsChecked) {

        $actions += @{ Name = "Clean Thumbnail Cache Databases"; Script = {

            # Safely remove thumbcache files without stopping Explorer in the middle

            Get-ChildItem -Path "$env:LOCALAPPDATA\Microsoft\Windows\Explorer" -Filter "thumbcache_*.db" -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_clean_shaders_dns"].IsChecked) {

        $actions += @{ Name = "Clean DirectX Shader Cache & Flush DNS"; Script = {

            Remove-Item -Path "$env:LOCALAPPDATA\D3DSCache\*" -Recurse -Force -ErrorAction SilentlyContinue

            Clear-DnsClientCache -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_clean_event_logs"].IsChecked) {

        $actions += @{ Name = "Clear Windows Event Logs"; Script = {

            $evLogs = wevtutil.exe el

            $cCount = 0

            foreach ($el in $evLogs) {

                wevtutil.exe cl "$el" 2>$null

                $cCount++

            }

            Log-Message "Cleared $cCount Windows Event Logs successfully" "SUCCESS"

        }}

    }

    if ($controls["chk_clean_recycle_bin"].IsChecked) {

        $actions += @{ Name = "Empty Recycle Bin on All Drives"; Script = {

            Clear-RecycleBin -Force -ErrorAction SilentlyContinue

        }}

    }

    if ($controls["chk_clean_cleanmgr"].IsChecked) {

        $actions += @{ Name = "Run Cleanmgr Disk Cleanup (C: then D:)"; Script = {

            # 1. Prevent background Windows Maintenance from concurrently colliding

            Disable-ScheduledTask -TaskPath "\Microsoft\Windows\DiskCleanup\" -TaskName "SilentCleanup" -ErrorAction SilentlyContinue

            # 2. Check if another Disk Cleanup or System Cleanup is already running and wait in queue

            $activeCleanmgr = Get-Process -Name cleanmgr -ErrorAction SilentlyContinue

            if ($activeCleanmgr) {

                Log-Message "System Disk Cleanup is currently running ($($activeCleanmgr.Count) instance(s)). Queuing: waiting for active cleanup to finish..." "WARN"

                $waitSec = 0

                while ((Get-Process -Name cleanmgr -ErrorAction SilentlyContinue) -and ($waitSec -lt 45)) {

                    Start-Sleep -Seconds 2

                    $waitSec += 2

                    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

                }

                if (Get-Process -Name cleanmgr -ErrorAction SilentlyContinue) {

                    Log-Message "Stale system cleanup detected. Releasing disk lock to execute scheduled optimization queue..." "WARN"

                    Get-Process -Name cleanmgr, TiWorker -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue

                    Start-Sleep -Milliseconds 1000

                } else {

                    Log-Message "Active system cleanup finished. Starting optimizer disk cleanup in queue." "SUCCESS"

                }

            }

            # 3. Configure StateFlags6553 for drive cleanup

            $regClean = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches"

            Get-ChildItem $regClean -ErrorAction SilentlyContinue | ForEach-Object {

                if ($_.PSChildName -notmatch "Update Cleanup") {

                    Set-ItemProperty -Path $_.PSPath -Name "StateFlags6553" -Value 2 -Type DWord -ErrorAction SilentlyContinue

                } else {

                    Set-ItemProperty -Path $_.PSPath -Name "StateFlags6553" -Value 0 -Type DWord -ErrorAction SilentlyContinue

                }

            }

            # 4. STEP 1: Run Cleanmgr strictly for Drive C: and wait until 100% finished

            Log-Message "Starting sequential Disk Cleanup for Drive C:..." "INFO"

            Invoke-ProcessWithLiveOutput -FilePath "cleanmgr.exe" -Arguments "/autoclean /d C:" -TaskName "Cleanmgr Disk Cleanup (C:)" -TimeoutSeconds 240

            $settleC = 0

            while ((Get-Process -Name cleanmgr -ErrorAction SilentlyContinue) -and ($settleC -lt 30)) {

                Start-Sleep -Seconds 1

                $settleC++

                [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

            }

            Log-Message "Disk Cleanup for Drive C: completed successfully." "SUCCESS"

            # 5. STEP 2: Run Cleanmgr strictly for Drive D: sequentially AFTER C: finishes

            if (Test-Path "D:\") {

                Log-Message "Starting sequential Disk Cleanup for Drive D:..." "INFO"

                Invoke-ProcessWithLiveOutput -FilePath "cleanmgr.exe" -Arguments "/autoclean /d D:" -TaskName "Cleanmgr Disk Cleanup (D:)" -TimeoutSeconds 240

                $settleD = 0

                while ((Get-Process -Name cleanmgr -ErrorAction SilentlyContinue) -and ($settleD -lt 30)) {

                    Start-Sleep -Seconds 1

                    $settleD++

                    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

                }

                Log-Message "Disk Cleanup for Drive D: completed successfully." "SUCCESS"

            }

            # 6. Re-enable the SilentCleanup scheduled task

            Enable-ScheduledTask -TaskPath "\Microsoft\Windows\DiskCleanup\" -TaskName "SilentCleanup" -ErrorAction SilentlyContinue

            Purge-StartMenuLegacyJunk "Post-Cleanmgr"
        }}

    }

    if ($controls["chk_deep_dism_repair"].IsChecked) {

        $actions += @{ Name = "DISM Component Store Repair"; Script = {

            Invoke-ProcessWithLiveOutput -FilePath "dism.exe" -Arguments "/Online /Cleanup-Image /RestoreHealth" -TaskName "DISM RestoreHealth" -TimeoutSeconds 600

            # Re-assert reversible Windows Update policies (NoAutoUpdate=1, UpdateNotificationLevel=2) without disabling services
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "AUOptions" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoUpdate" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "SetUpdateNotificationLevel" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Name "UpdateNotificationLevel" -Value 2 -Type DWord -Force -ErrorAction SilentlyContinue

            Purge-StartMenuLegacyJunk "Post-DISM"
        }}

    }

    if ($controls["chk_deep_dism_resetbase"].IsChecked) {

        $actions += @{ Name = "Deep WinSxS Cleanup (ResetBase)"; Script = {

            Invoke-ProcessWithLiveOutput -FilePath "dism.exe" -Arguments "/Online /Cleanup-Image /StartComponentCleanup /ResetBase" -TaskName "DISM ResetBase" -TimeoutSeconds 600

        }}

    }

    if ($controls["chk_deep_sfc_compact"].IsChecked) {

        $actions += @{ Name = "SFC Scannow & CompactOS Query"; Script = {

            Invoke-ProcessWithLiveOutput -FilePath "sfc.exe" -Arguments "/scannow" -TaskName "SFC Scannow" -TimeoutSeconds 400

            compact.exe /CompactOS:query 2>$null | Out-Null

            Purge-StartMenuLegacyJunk "Post-SFC"
        }}

    }

    # Execute all queued actions

    $total = $actions.Count

    if ($total -eq 0) {

        Log-Message "No optimization tasks selected. Please check at least one option." "WARN"

        $btnStartTop.IsEnabled = $true

        $btnStartBottom.IsEnabled = $true

        if ($btnSkipTop) { $btnSkipTop.IsEnabled = $false }

        if ($btnSkipBottom) { $btnSkipBottom.IsEnabled = $false }

        if ($btnPresetFast) { $btnPresetFast.IsEnabled = $true }
    $btnSelectAll.IsEnabled = $true

        $btnDeselectAll.IsEnabled = $true

        $btnPresetOffice.IsEnabled = $true

        $btnPresetGaming.IsEnabled = $true

        return

    }

    Log-Message "====================================================================" "INFO"

    $backupDir = Backup-GinOptimizerState
    if ($backupDir) {
        Log-Message "Backup saved before changes: $backupDir" "INFO"
    }
    Log-Message "STARTING GIN-WIN-OPTIMIZER ENGINE v079. Total tasks selected: $total" "INFO" 

    Log-Message "====================================================================" "INFO"

    $current = 0

    foreach ($act in $actions) {

        $current++

        $pct = [int](($current / $total) * 100)

        $pbProgress.Value = $pct

        $loc = $t[$global:currentLang]

        $txtStatus.Text = "$($loc['StatusRunning']) $pct% ($current/$total) - $($act.Name)"

        Log-Message "[$current/$total] Running: $($act.Name)..." "INFO"

        try {

            & $act.Script

            Log-Message "[$current/$total] Successfully applied: $($act.Name)" "SUCCESS"

        } catch {

            $err = $_.Exception.Message

            Log-Message "[$current/$total] Warning in $($act.Name): $err" "WARN"

        }

    }

    # Clean Desktop: Remove any stray desktop.ini or artifacts
    $dtPath = [Environment]::GetFolderPath('Desktop')
    if ($dtPath) { Remove-Item -Path (Join-Path $dtPath 'desktop.ini') -Force -ErrorAction SilentlyContinue }
    Remove-Item -Path "$env:PUBLIC\Desktop\desktop.ini" -Force -ErrorAction SilentlyContinue
    if (Test-Path "D:\MEGA\DOCS\desktop\desktop.ini") {
        Remove-Item -Path "D:\MEGA\DOCS\desktop\desktop.ini" -Force -ErrorAction SilentlyContinue
    }

    # Purge rogue phantom Desktop\NameSpace key (removes blank white ghost icon from Desktop)
    Remove-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Desktop\NameSpace\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -Path "HKCU:\Software\Classes\CLSID\{031E4825-7B94-4dc3-B131-E946B7CD0BE5}" -Recurse -Force -ErrorAction SilentlyContinue

    Purge-StartMenuLegacyJunk "Final Pre-Restart Sweep"

    # CRITICAL POST-OPTIMIZATION FINAL LOCK: Enforce reversible WU policy & Notification Level 2 (manual check preserved)
    $finalLockCmds = @(
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AutoInstallMinorUpdates" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "DetectionFrequencyEnabled" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoRebootWithLoggedOnUsers" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" /v "NoAutoUpdate" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetUpdateNotificationLevel" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "UpdateNotificationLevel" /t REG_DWORD /d 2 /f /reg:32',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DoNotConnectToWindowsUpdateInternetLocations" /f /reg:64',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "DisableWindowsUpdateAccess" /f /reg:64',
        'delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "SetDisableUXWUAccess" /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "ExcludeWUDriversInQualityUpdate" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" /v "ExcludeWUDriversInQualityUpdate" /t REG_DWORD /d 1 /f /reg:32',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "AUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "CachedAUOptions" /t REG_DWORD /d 1 /f /reg:64',
        'add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update" /v "EnableFeaturedSoftware" /t REG_DWORD /d 0 /f /reg:64',
        'add "HKLM\SOFTWARE\Policies\Microsoft\MRT" /v "DontOfferThroughWUAU" /t REG_DWORD /d 1 /f /reg:64'
    )
    if ($controls["chk_wu_disable_auto_updates"].IsChecked) {
        foreach ($cmd in $finalLockCmds) {
            $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
            cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
            if ([Environment]::Is64BitOperatingSystem) {
                cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
            }
        }
        foreach ($s in @("UsoSvc", "wuauserv", "WaaSMedicSvc", "dosvc", "bits")) {
            Stop-Service -Name $s -Force -ErrorAction SilentlyContinue
            cmd.exe /c "sc.exe config $s start= demand" 2>$null | Out-Null
            Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Services\$s" -Name "Start" -Value 3 -Type DWord -Force -ErrorAction SilentlyContinue
        }
        foreach ($tPath in @("\Microsoft\Windows\WindowsUpdate\*", "\Microsoft\Windows\UpdateOrchestrator\*")) {
            Get-ScheduledTask -TaskPath $tPath -ErrorAction SilentlyContinue | ForEach-Object {
                if ($_.State -ne 'Disabled') {
                    Disable-ScheduledTask -TaskName $_.TaskName -TaskPath $_.TaskPath -ErrorAction SilentlyContinue | Out-Null
                }
            }
        }
    }

    # [v078] Enforce KB5001716 purge & Windows 10 -> 11 hard block on all Windows 10 hosts
    Invoke-BlockWin11AndPurgeKB5001716

    # Autonomous Taskbar Unpin verification right before Explorer restarts
    try {
        $ruUnpin = [char]0x043E + [char]0x0442 + [char]0x043A + [char]0x0440 + [char]0x0435 + [char]0x043F + [char]0x0438 + [char]0x0442 + [char]0x044C
        $ruPanel = [char]0x043F + [char]0x0430 + [char]0x043D + [char]0x0435 + [char]0x043B
        $appsFolder = (New-Object -ComObject Shell.Application).NameSpace("shell:::{4234d49b-0245-4df3-b780-3893943456e1}")
        if ($appsFolder) {
            foreach ($item in $appsFolder.Items()) {
                if ($item.Name -like "*Edge*" -or $item.Path -like "*Edge*" -or $item.Path -like "*iexplore*" -or $item.Name -like "*Internet Explorer*") {
                    foreach ($verb in $item.Verbs()) {
                        $cleanVerb = ($verb.Name -replace "&", "").Trim()
                        if (($cleanVerb -match "(?i)unpin.*taskbar") -or ($cleanVerb -match "(?i)odepnout.*panel") -or ($cleanVerb -match "$ruUnpin.*$ruPanel")) {
                            $verb.DoIt()
                        }
                    }
                }
            }
        }
    } catch {}

    # Refresh Windows Shell & Taskbar: Restart explorer.exe so all changes apply immediately!
    Log-Message "Applying Taskbar changes and restarting Explorer shell..." "INFO"
    try {
        # Pre-restart sweep: Enforce all taskbar, tray and theme preferences BEFORE stopping Explorer
        Apply-TaskbarPreferences
        if ($controls["chk_ui_show_all_tray_icons"].IsChecked) {
            Promote-AllTrayIcons
        }
        if ($controls["chk_ui_color_accent_theme"].IsChecked) {
            Apply-Win7BlueTheme
        }
        if ($controls["chk_ui_folder_view_list_sort_type"].IsChecked) {
            Apply-FolderViewListSortType
        }

        Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 1200

        # Mid-restart sweep while Explorer is down
        Apply-TaskbarPreferences
        if ($controls["chk_ui_show_all_tray_icons"].IsChecked) {
            Promote-AllTrayIcons
        }
        if ($controls["chk_ui_folder_view_list_sort_type"].IsChecked) {
            Apply-FolderViewListSortType
        }
        if ($script:targetThisPcName) {
            Set-GinThisPcIconName $script:targetThisPcName
        }

        if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
            try {
                Start-Process -FilePath "runas.exe" -ArgumentList '/trustlevel:0x20000 "explorer.exe"' -WindowStyle Hidden -ErrorAction SilentlyContinue
                Start-Sleep -Milliseconds 1200
            } catch {}
            if (-not (Get-Process -Name explorer -ErrorAction SilentlyContinue)) {
                Start-Process explorer.exe -ErrorAction SilentlyContinue
            }
        }
        Start-Sleep -Milliseconds 1500
        # Post-restart sweep: Ensure Edge didn't get pinned by default initialization
        $appsFolder = (New-Object -ComObject Shell.Application).NameSpace("shell:::{4234d49b-0245-4df3-b780-3893943456e1}")
        if ($appsFolder) {
            foreach ($item in $appsFolder.Items()) {
                if ($item.Name -like "*Edge*" -or $item.Path -like "*Edge*") {
                    foreach ($verb in $item.Verbs()) {
                        $cleanVerb = ($verb.Name -replace "&", "").Trim()
                        if (($cleanVerb -match "(?i)unpin.*taskbar") -or ($cleanVerb -match "(?i)odepnout.*panel") -or ($cleanVerb -match "$ruUnpin.*$ruPanel")) {
                            $verb.DoIt()
                        }
                    }
                }
            }
        }
        # Final post-restart re-assert of Taskbar Search suppression
        if ($controls["chk_ui_hide_search"].IsChecked) {
            foreach ($cmd in $global:tbSearchCmds) {
                $cmdNative = $cmd -replace '\\s*/reg:(64|32)', ''
                cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
                if ([Environment]::Is64BitOperatingSystem) {
                    cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
                }
            }
        }

        # Final post-restart re-assert of System Tray icons promotion (Windows 10 & 11)
        if ($controls["chk_ui_show_all_tray_icons"].IsChecked) {
            Promote-AllTrayIcons
        }

        # Final post-restart re-assert of Taskbar preferences (Task View hidden, Never combine buttons)
        Apply-TaskbarPreferences

        # Final post-restart re-assert of Windows 7 Blue Theme
        if ($controls["chk_ui_color_accent_theme"].IsChecked) {
            Apply-Win7BlueTheme
        }

        # Final post-restart re-assert of Folder View List and Sort by Type
        if ($script:targetThisPcName) {
            Set-GinThisPcIconName $script:targetThisPcName
        }
        if ($controls["chk_ui_folder_view_list_sort_type"].IsChecked) {
            Apply-FolderViewListSortType
            try {
                $shellApp = New-Object -ComObject Shell.Application
                foreach ($win in $shellApp.Windows()) {
                    try {
                        $doc = $win.Document
                        if ($doc) {
                            $doc.CurrentViewMode = 3
                            try { $doc.SortColumns = "prop:System.ItemTypeText;System.ItemNameDisplay;" } catch {}
                        }
                    } catch {}
                }
            } catch {}
        }

        # Final post-restart re-assert of WU lock in case Explorer restart or service triggered background check
        if ($controls["chk_wu_disable_auto_updates"].IsChecked) {
            foreach ($cmd in $finalLockCmds) {
                $cmdNative = $cmd -replace '\s*/reg:(64|32)', ''
                cmd.exe /c "reg.exe $cmdNative" 2>$null | Out-Null
                if ([Environment]::Is64BitOperatingSystem) {
                    cmd.exe /c "reg.exe $cmd" 2>$null | Out-Null
                }
            }
        }
    } catch {}

    $diskSnapshotAfter = & $getFixedDriveFreeBytes
    $freedBytes = [int64]($diskSnapshotAfter.Total - $diskSnapshotBefore.Total)
    $driveGains = [System.Collections.Generic.List[string]]::new()
    try {
        foreach ($dKey in ($diskSnapshotAfter.Drives.Keys | Sort-Object)) {
            if ($diskSnapshotBefore.Drives.ContainsKey($dKey)) {
                $dDiff = [int64]($diskSnapshotAfter.Drives[$dKey] - $diskSnapshotBefore.Drives[$dKey])
                if ($dDiff -ge 1MB) {
                    if ($dDiff -ge 1GB) {
                        $driveGains.Add(("{0} +{1:N2} GB" -f $dKey, ($dDiff / 1GB)))
                    } else {
                        $driveGains.Add(("{0} +{1:N0} MB" -f $dKey, ($dDiff / 1MB)))
                    }
                }
            }
        }
    } catch {}
    $driveDetailStr = if ($driveGains.Count -gt 0) { " [" + ($driveGains -join ", ") + "]" } else { "" }

    if ($freedBytes -ge 1GB) {
        $freedGb = [math]::Round($freedBytes / 1GB, 2)
        $freedMb = [math]::Round($freedBytes / 1MB, 0)
        $freedSummaryEn = "~$freedGb GB ($freedMb MB)$driveDetailStr"
        $freedSummaryCs = "~$freedGb GB ($freedMb MB)$driveDetailStr"
        $freedSummaryRu = "~$freedGb ГБ ($freedMb МБ)$driveDetailStr"
        $freedShort = "~$freedGb GB"
    } elseif ($freedBytes -ge 1MB) {
        $freedMb = [math]::Round($freedBytes / 1MB, 1)
        $freedSummaryEn = "~$freedMb MB$driveDetailStr"
        $freedSummaryCs = "~$freedMb MB$driveDetailStr"
        $freedSummaryRu = "~$freedMb МБ$driveDetailStr"
        $freedShort = "~$freedMb MB"
    } elseif ($freedBytes -gt 0) {
        $freedKb = [math]::Round($freedBytes / 1KB, 0)
        $freedSummaryEn = "~$freedKb KB"
        $freedSummaryCs = "~$freedKb KB"
        $freedSummaryRu = "~$freedKb КБ"
        $freedShort = "~$freedKb KB"
    } else {
        $freedSummaryEn = "~0 MB (no net disk space change)"
        $freedSummaryCs = "~0 MB (bez čisté změny místa na disku)"
        $freedSummaryRu = "~0 МБ (место на диске не изменилось)"
        $freedShort = "~0 MB"
    }

    $pbProgress.Value = 100

    if ($pbSubTask) { $pbSubTask.Value = 100 }

    $loc = $t[$global:currentLang]

    $txtStatus.Text = "$($loc['StatusDone']) $total"

    if ($txtSubStatus) { $txtSubStatus.Text = "All operations finished successfully." }

    Log-Message "====================================================================" "INFO"

    Log-Message "ALL SELECTED OPERATIONS COMPLETED ($total of $total)!" "SUCCESS"

    Log-Message "Approx. disk space freed: $freedSummaryEn" "SUCCESS"

    Log-Message "All execution results and details are preserved in the Terminal Log above." "INFO"

    Log-Message "System restart is recommended to finalize all changes." "INFO"

    Log-Message "====================================================================" "INFO"

    # Play completion sound: exactly two short, low-pitch, clearly audible confirmation tones (~320 Hz)

    try {

        [Win32Utils.Win32Console]::Beep(320, 180) | Out-Null

        Start-Sleep -Milliseconds 90

        [Win32Utils.Win32Console]::Beep(320, 220) | Out-Null

    } catch {

        try {

            [System.Console]::Beep(320, 180)

            Start-Sleep -Milliseconds 90

            [System.Console]::Beep(320, 220)

        } catch {

            try { [System.Media.SystemSounds]::Asterisk.Play() } catch {}

        }

    }

    $btnStartTop.IsEnabled = $true

    $btnStartBottom.IsEnabled = $true

    if ($btnSkipTop) { $btnSkipTop.IsEnabled = $false }

    if ($btnSkipBottom) { $btnSkipBottom.IsEnabled = $false }

    if ($btnPresetFast) { $btnPresetFast.IsEnabled = $true }
    $btnSelectAll.IsEnabled = $true

    $btnDeselectAll.IsEnabled = $true

    $btnPresetOffice.IsEnabled = $true

    $btnPresetGaming.IsEnabled = $true

    try {
        New-Item -Path "HKLM:\SOFTWARE\GIN-Win-Optimizer" -Force -ErrorAction SilentlyContinue | Out-Null
        Set-ItemProperty -Path "HKLM:\SOFTWARE\GIN-Win-Optimizer" -Name "FirstRunCompleted" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        Set-ItemProperty -Path "HKLM:\SOFTWARE\GIN-Win-Optimizer" -Name "LastVersion" -Value "v079" -Type String -Force -ErrorAction SilentlyContinue
    } catch {}

    # Big clear completion banner in Terminal Log (NO popup MessageBox per Vladimir directive)
    $bannerText = switch ($global:currentLang) {
        "en" {
            "`r`n" + ("=" * 76) + "`r`n" +
            "  >>> [DONE] ALL OPTIMIZATION TASKS COMPLETED SUCCESSFULLY! <<<`r`n" +
            "  Tasks executed: $total of $total`r`n" +
            "  Approx. disk space freed: $freedSummaryEn`r`n" +
            "  PLEASE RESTART YOUR COMPUTER WHEN YOU HAVE TIME (BUTTON [⚡ REBOOT]).`r`n" +
            ("=" * 76) + "`r`n"
        }
        "cs" {
            "`r`n" + ("=" * 76) + "`r`n" +
            "  >>> [HOTOVO] VŠECHNY ÚLOHY OPTIMALIZACE BYLY ÚSPĚŠNĚ DOKONČENY! <<<`r`n" +
            "  Provedeno úloh: $total z $total`r`n" +
            "  Přibližně uvolněno místa na disku: $freedSummaryCs`r`n" +
            "  RESTARTUJTE POČÍTAČ, AŽ BUDETE MÍT ČAS (TLAČÍTKO [⚡ REBOOT]).`r`n" +
            ("=" * 76) + "`r`n"
        }
        "ru" {
            "`r`n" + ("=" * 76) + "`r`n" +
            "  >>> [ГОТОВО] ВСЕ ОПЕРАЦИИ ОПТИМИЗАЦИИ УСПЕШНО ЗАВЕРШЕНЫ! <<<`r`n" +
            "  Выполнено задач: $total из $total`r`n" +
            "  Освобождено места на диске (примерно): $freedSummaryRu`r`n" +
            "  ЖЕЛАТЕЛЬНО ПЕРЕЗАГРУЗИТЬ КОМПЬЮТЕР, КОГДА БУДЕТ ВРЕМЯ (КНОПКА [⚡ REBOOT]).`r`n" +
            ("=" * 76) + "`r`n"
        }
    }
    if ($txtConsoleLog -is [System.Windows.Controls.RichTextBox]) {
        $tr = New-Object System.Windows.Documents.TextRange($txtConsoleLog.Document.ContentEnd, $txtConsoleLog.Document.ContentEnd)
        $tr.Text = $bannerText
        $yellowBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#facc15")
        $tr.ApplyPropertyValue([System.Windows.Documents.TextElement]::ForegroundProperty, $yellowBrush)
        $tr.ApplyPropertyValue([System.Windows.Documents.TextElement]::FontWeightProperty, [System.Windows.FontWeights]::Bold)
    } else {
        $txtConsoleLog.AppendText($bannerText)
    }
    $txtConsoleLog.ScrollToEnd()
    if ($txtStatus) {
        $txtStatus.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#facc15")
        $txtStatus.FontWeight = [System.Windows.FontWeights]::Bold
        $txtStatus.Text = switch ($global:currentLang) {
            "en" { "✅ COMPLETED! Please restart your computer when you have time." }
            "cs" { "✅ HOTOVO! Restartujte počítač, až budete mít čas." }
            "ru" { "✅ ГОТОВО! Желательно перезагрузить компьютер, когда будет время." }
        }
    }
    if ($txtSubStatus) {
        $txtSubStatus.Text = "All $total tasks finished. Freed: $freedShort"
    }
}

# Wire Start Buttons

$btnStartTop.Add_Click($executeOptimization)

$btnStartBottom.Add_Click($executeOptimization)

# Show UI Dialog with robust exception guard

try {

    $window.ShowDialog() | Out-Null

} catch {

    [System.Windows.MessageBox]::Show("Unexpected Error: " + $_.Exception.ToString(), "GIN-Win-Optimizer v077 Error", [System.Windows.MessageBoxButton]::OK, [System.Windows.MessageBoxImage]::Error)

}

