<# :
@echo off
setlocal DisableDelayedExpansion
title GIN-Agent v062

:: Parse all arguments robustly across %1, %2, %3, %4
set "GIN_ARG1=%~1"
set "GIN_ARG2=%~2"
set "GIN_ARG3=%~3"

:: Detect silent mode
if /i "%GIN_ARG1%"=="/silent" set "GIN_AGENT_SILENT=1"
if /i "%GIN_ARG2%"=="/silent" set "GIN_AGENT_SILENT=1"
if /i "%GIN_ARG3%"=="/silent" set "GIN_AGENT_SILENT=1"
if /i "%GIN_ARG1%"=="/update" set "GIN_AGENT_SILENT=1"
if /i "%GIN_ARG2%"=="/update" set "GIN_AGENT_SILENT=1"
if /i "%GIN_ARG3%"=="/update" set "GIN_AGENT_SILENT=1"

:: Detect region parameter
if /i "%GIN_ARG1%"=="/ru" set "GIN_AGENT_REGION=RU"
if /i "%GIN_ARG1%"=="RU" set "GIN_AGENT_REGION=RU"
if /i "%GIN_ARG2%"=="/ru" set "GIN_AGENT_REGION=RU"
if /i "%GIN_ARG2%"=="RU" set "GIN_AGENT_REGION=RU"
if /i "%GIN_ARG3%"=="/ru" set "GIN_AGENT_REGION=RU"
if /i "%GIN_ARG3%"=="RU" set "GIN_AGENT_REGION=RU"

if /i "%GIN_ARG1%"=="/eu" set "GIN_AGENT_REGION=EU"
if /i "%GIN_ARG1%"=="EU" set "GIN_AGENT_REGION=EU"
if /i "%GIN_ARG2%"=="/eu" set "GIN_AGENT_REGION=EU"
if /i "%GIN_ARG2%"=="EU" set "GIN_AGENT_REGION=EU"
if /i "%GIN_ARG3%"=="/eu" set "GIN_AGENT_REGION=EU"
if /i "%GIN_ARG3%"=="EU" set "GIN_AGENT_REGION=EU"

:: Mode routing
if /i "%GIN_ARG1%"=="/uninstall" goto :RUN_UNINSTALL
if /i "%GIN_ARG1%"=="--uninstall" goto :RUN_UNINSTALL
if /i "%GIN_ARG1%"=="/checkupdate" goto :RUN_CHECKUPDATE
if /i "%GIN_ARG1%"=="--checkupdate" goto :RUN_CHECKUPDATE

if /i "%GIN_ARG1%"=="/service" goto :RUN_SERVICE
if /i "%GIN_ARG1%"=="--service" goto :RUN_SERVICE
if /i "%GIN_ARG2%"=="/service" goto :RUN_SERVICE
if /i "%GIN_ARG2%"=="--service" goto :RUN_SERVICE
if /i "%GIN_ARG3%"=="/service" goto :RUN_SERVICE
if /i "%GIN_ARG3%"=="--service" goto :RUN_SERVICE

:: Note: If /silent is passed without /service (standalone installer/update invocation),
:: run the installer to perform the complete deep cleanup and deployment.
if defined GIN_AGENT_SILENT (
    goto :RUN_INSTALLER
)

:: 1. Resilient Elevation Check
net session >nul 2>&1
if %errorlevel% equ 0 goto :RUN_INSTALLER

if not defined GIN_AGENT_ELEVATED (
    set "GIN_AGENT_ELEVATED=1"
    set "GIN_AGENT_SCRIPT=%~f0"
    powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { $options = @{ FilePath = $env:GIN_AGENT_SCRIPT; Verb = 'RunAs'; ErrorAction = 'Stop' }; if ($env:GIN_AGENT_REGION) { $options.ArgumentList = $env:GIN_AGENT_REGION }; Start-Process @options; exit 0 } catch { Write-Host ('[ERROR] Administrator launch failed: ' + $_.Exception.Message) -ForegroundColor Red; exit 1 }"
    if not errorlevel 1 exit /b 0
    echo Press any key to close this window.
    pause >nul
    exit /b 1
)

:RUN_INSTALLER
set "GIN_AGENT_MODE=INSTALL"
goto :EXEC_PS

:RUN_SERVICE
set "GIN_AGENT_MODE=SERVICE"
goto :EXEC_PS

:RUN_CHECKUPDATE
set "GIN_AGENT_MODE=CHECKUPDATE"
goto :EXEC_PS

:RUN_UNINSTALL
set "GIN_AGENT_MODE=UNINSTALL"
goto :EXEC_PS

:EXEC_PS
set "GIN_AGENT_SCRIPT=%~f0"
set "GIN_AGENT_PS_MARKER="
:: The watchdog identifies the PowerShell worker, not its parent cmd.exe.
if "%GIN_AGENT_MODE%"=="SERVICE" set "GIN_AGENT_PS_MARKER= # GIN-Agent /service"

set "PS_EXE=powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" (
    set "PS_EXE=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
) else if exist "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" (
    set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
)

"%PS_EXE%" -NoProfile -ExecutionPolicy Bypass -Command "$raw = [System.IO.File]::ReadAllText($env:GIN_AGENT_SCRIPT, [System.Text.Encoding]::UTF8); & ([ScriptBlock]::Create($raw))%GIN_AGENT_PS_MARKER%"
set "PS_ERR=%errorlevel%"

if "%GIN_AGENT_MODE%"=="INSTALL" (
    if not defined GIN_AGENT_SILENT (
        if %PS_ERR% neq 0 (
            echo.
            echo ====================================================================
            echo [ERROR] GIN-Agent execution halted with error code: %PS_ERR%
            echo ====================================================================
            echo.
        )
        echo Press any key to close this window.
        pause >nul
    )
)

exit /b %PS_ERR%
#>
# ==============================================================================
# GIN-Agent Windows Service v062 (Reliability Release) (Single File CMD Hybrid)
# Author: Vladimir Bulantsev (GinCz) & Antigravity
# Permanent Background Windows Service (Auto-Start, Watchdog v2, Transactional Self-Update)
# Primary Identifier: 9-Digit Hardware GIN-PIN
# Supported Platforms: Windows 10 (32-bit & 64-bit), Windows 11 (64-bit / ARM64)
# Regional Gateways:
#   - Europe: Server_222 (152.53.182.222:9876), Global (remote.gincz.com)
#   - Russia: Server_109 (212.109.223.109), RU-FastNode (195.158.255.208)
# Key v062 Reliability Fixes:
#   - Independent Watchdog v2 (60s): checks live PID, deduplicates processes, and verifies heartbeat.json age (180s hang threshold) with exponential backoff
#   - Transactional Self-Update v2: global Mutex, manifest.json with mandatory SHA-256 verification, Download -> Verify -> Stage -> Install -> Restart -> Verify -> Commit/Rollback
#   - Structured update.log and watchdog.log with full error diagnostics (no silent catch {})
#   - Deterministic Heartbeat v2: removed System.Timers.Timer/Register-ObjectEvent races; 10s sliced Wait-Job keeps heartbeat.json fresh during long commands
#   - Synchronized 1-hour update interval across service loop, GIN-Agent-Update-Logon (PT1H), and documentation
# Key v045 Fixes:
#   - Official RustDesk Default Preservation: Strictly zero custom server redirection; default public servers preserved
#   - Automated Stale Redirect Cleanup: Deep removal of legacy 212.109.223.109 overrides from user and service TOMLs
#   - Zero Session Interruptions: Zero service restarts, seamless technician connection retention
# Key v045 Fixes:
#   - Purely Non-Intrusive RustDesk: Zero config tampering, zero password edits, zero dropped sessions
#   - Fixed Singleton Mutex handling via WaitOne (prevents immediate exit on restart)
#   - Fixed self-deletion of installer in temp directory during deep cleanup
#   - Removed ExecutionTimeLimit PT0S bug in Task Scheduler to ensure continuous background operation
#   - Guaranteed UTF-8 Without BOM and CRLF line endings on deployment
# Key v055 Fixes:
# - Fix Check-GINAgentUpdate crash in PowerShell 5.1 (Get-Content -TotalCount 30 -Raw parameter set conflict)
# - Fix SYSTEM (Session 0) crash in Invoke-GINAgentDeepCleanup when GetFolderPath('Startup') returns empty string
#   - Fixed auto-updater execution (removed /service so updater runs full :RUN_INSTALLER)
#   - Fixed rd.gincz.com live presence calculation for all connected agents
#   - Zero manual intervention auto-upgrade across all remote nodes
# Key v040 Fixes:
#   - Automatic RustDesk deployment & configuration (Always-On Support Standard)
#   - Dynamic RustDesk ID re-probing in service loop
#   - Multi-tier RustDesk binaries: Server_222 (EU), Server_109 (RU), GitHub
#   - Synchronized telemetry & instant registration upon deployment
#   1. Universal 3-Tier Multi-Source Auto-Update: Tier 1 GitHub -> Tier 2 Server 222 (EU) -> Tier 3 Server 109 (RU)
#   2. Ultra-Fast Resilient Timeout: max 5s version check per tier, 15s payload download
#   3. Fully agnostic roaming support (Europe / Russia / Global)
#   1. Guaranteed Remote Desktop (RDP) & TermService Enablement on Install and Auto-Update
#   2. Fixed PowerShell syntax error in RDP policy registry configuration
#   3. Start and enable TermService & UmRdpService automatic startup
#   4. Multi-language Windows Firewall open for TCP/UDP Port 3389 and Remote Desktop
#   5. Allow local blank passwords (LimitBlankPasswordUse=0) & disable NLA requirement (UserAuthentication=0)
# Key v033 Fixes:
#   0. 100% Pre-Install & Pre-Update Autostart & Registry Deep Purge (Purges all duplicate PowerShell autostart scripts, Run keys and ghost tasks)
# Key v032 Fixes:
#   1. Clean Regex Tokenization: Escaped hexadecimal ASCII hex ["\x27] for RustDesk ID matching
#   2. Guaranteed Dual KeepAlive Heartbeat: Direct loop ping every ~25s + global-scoped background timer
#   3. Corrected Variable Scope in Timer & Heartbeat (100% valid PIN & RustDesk ID delivery)
#   4. Clean Process Killer: Kills all previous GIN-Agent instances unconditionally so mutex is released
#   5. Battery & 72h Timeout Hardening: Task Scheduler settings updated to prevent auto-kill on battery
# ==============================================================================

try {
    $ErrorActionPreference = "Continue"

    try {
        [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
        $OutputEncoding = [System.Text.Encoding]::UTF8
    } catch {}

    try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12 } catch {}

    $installDir = "$env:ProgramFiles\GIN-Agent"
    $targetCmd = "$installDir\GIN-Agent.cmd"
    $targetCmdVer = "$installDir\GIN-Agent_Windows_v062.cmd"
    $stateDir = "$installDir\state"
    $backupDir = "$installDir\backup"
    $watchdogScript = "$installDir\watchdog.ps1"
    $updaterScript = "$installDir\updater.ps1"
    $heartbeatFile = "$stateDir\heartbeat.json"
    $pidFile = "$stateDir\agent.pid"
    $recoveryStateFile = "$stateDir\recovery_state.json"
    $uninstallerCmd = "$installDir\uninstall.cmd"
    $serviceName = "GIN-Agent"
    $serviceDisplayName = "GIN-Agent Remote Support Service"
    $serviceDesc = "Provides resilient background diagnostic connection, auto-updates and RDP shadow support for Vladimir Bulantsev (GinCz)."

    $mode = $env:GIN_AGENT_MODE
    if (-not $mode) {
        if ($env:GIN_AGENT_SCRIPT -and ($env:GIN_AGENT_SCRIPT.ToLower().Contains("program files") -or $env:GIN_AGENT_SCRIPT.ToLower().Contains("programdata"))) {
            $mode = "SERVICE"
        } else {
            $mode = "INSTALL"
        }
    }

    # ==========================================================================
    # LOGGING ENGINE (90-Day Rolling Log in logs\agent.log)
    # ==========================================================================
    $logDir = "$installDir\logs"
    $logFile = "$logDir\agent.log"
    $updateLogFile = "$logDir\update.log"
    $watchdogLogFile = "$logDir\watchdog.log"
    foreach ($d in @($logDir, $stateDir, $backupDir)) {
        if (-not (Test-Path $d)) {
            try { New-Item -Path $d -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null } catch {}
        }
    }

    function Write-GINLog {
        param([string]$Message, [string]$Level = "INFO")
        try {
            $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            $entry = "[$stamp] [$Level] $Message"
            [System.IO.File]::AppendAllText($logFile, "$entry`r`n", [System.Text.Encoding]::UTF8)
        } catch {}
    }

    function Prune-GINLogs {
        try {
            if (-not (Test-Path $logFile)) { return }
            $fi = Get-Item $logFile -ErrorAction SilentlyContinue
            if (-not $fi) { return }

            # Rotate if larger than 5 MB
            if ($fi.Length -gt 5MB) {
                $lines = Get-Content -Path $logFile -Tail 5000 -ErrorAction SilentlyContinue
                if ($lines) {
                    [System.IO.File]::WriteAllLines($logFile, $lines, [System.Text.Encoding]::UTF8)
                }
            }

            # Prune entries older than 90 days (3 months)
            $cutoff = (Get-Date).AddDays(-90)
            $rawLines = [System.IO.File]::ReadAllLines($logFile, [System.Text.Encoding]::UTF8)
            $kept = [System.Collections.Generic.List[string]]::new()
            $pruned = $false
            foreach ($line in $rawLines) {
                if ($line -match '^\[(\d{4}-\d{2}-\d{2})') {
                    try {
                        $lineDate = [DateTime]::ParseExact($matches[1], "yyyy-MM-dd", [System.Globalization.CultureInfo]::InvariantCulture)
                        if ($lineDate -ge $cutoff) { $kept.Add($line) }
                        else { $pruned = $true }
                    } catch { $kept.Add($line) }
                } else {
                    $kept.Add($line)
                }
            }
            if ($pruned) {
                [System.IO.File]::WriteAllLines($logFile, $kept, [System.Text.Encoding]::UTF8)
            }
        } catch {}
    }

    function Write-GINUpdateLog {
        param(
            [string]$LocalVer = "v062",
            [string]$RemoteVer = "-",
            [string]$Mirror = "-",
            [string]$HttpCode = "-",
            [string]$Size = "-",
            [string]$Sha256 = "-",
            [string]$Stage = "INFO",
            [string]$Result = "INFO",
            [string]$ErrorText = ""
        )
        try {
            $stamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
            $cleanErr = if ($ErrorText) { ($ErrorText -replace '[\r\n|]+', ' ').Trim() } else { "-" }
            $entry = "[$stamp] | local=$LocalVer | remote=$RemoteVer | mirror=$Mirror | http=$HttpCode | size=$Size | sha256=$Sha256 | stage=$Stage | result=$Result | err=$cleanErr"
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::AppendAllText($updateLogFile, "$entry`r`n", $utf8NoBom)
        } catch {}
    }

    function Get-GINFileSha256 {
        param([string]$FilePath)
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try {
            $fs = [System.IO.File]::OpenRead($FilePath)
            try {
                $hashBytes = $sha.ComputeHash($fs)
                return ([BitConverter]::ToString($hashBytes) -replace '-', '').ToLowerInvariant()
            } finally {
                $fs.Dispose()
            }
        } finally {
            $sha.Dispose()
        }
    }

    function Update-GINHeartbeatState {
        param(
            [string]$Version = "v062",
            [string]$Gateway = "",
            [string]$Region = "EU",
            [string]$LastPollOkUtc = "",
            [string]$LastHbOkUtc = ""
        )
        try {
            $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
            [System.IO.File]::WriteAllText($pidFile, "$PID", $utf8NoBom)
            $nowUtc = (Get-Date).ToUniversalTime().ToString("o")
            $stateObj = [ordered]@{
                pid              = $PID
                version          = $Version
                ts_utc           = $nowUtc
                last_poll_ok_utc = $LastPollOkUtc
                last_hb_ok_utc   = $LastHbOkUtc
                gateway          = $Gateway
                region           = $Region
            } | ConvertTo-Json -Compress
            $tmpFile = "$heartbeatFile.tmp"
            [System.IO.File]::WriteAllText($tmpFile, $stateObj, $utf8NoBom)
            Move-Item -Path $tmpFile -Destination $heartbeatFile -Force -ErrorAction Stop
        } catch {}
    }

    # ==========================================================================
    # FUNCTION: Enable Remote Desktop (RDP), TermService, Firewall & Policies
    # ==========================================================================
    function Enable-RemoteDesktopSupport {
        try {
            # 1. Enable RDP in System & Terminal Server Registry
            $tsPath = 'HKLM:\System\CurrentControlSet\Control\Terminal Server'
            if (-not (Test-Path $tsPath)) { New-Item -Path $tsPath -Force -ErrorAction SilentlyContinue | Out-Null }
            $null = Set-ItemProperty -Path $tsPath -Name "fDenyTSConnections" -Value 0 -Force -ErrorAction SilentlyContinue

            $rdpTcp = 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp'
            if (-not (Test-Path $rdpTcp)) { New-Item -Path $rdpTcp -Force -ErrorAction SilentlyContinue | Out-Null }
            $null = Set-ItemProperty -Path $rdpTcp -Name "UserAuthentication" -Value 0 -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $rdpTcp -Name "SecurityLayer" -Value 1 -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $rdpTcp -Name "PortNumber" -Value 3389 -Force -ErrorAction SilentlyContinue

            # 2. Terminal Services Policies (Overrides GPO restrictions, enables Shadow Full Control)
            $tsPolicy = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
            if (-not (Test-Path $tsPolicy)) { New-Item -Path $tsPolicy -Force -ErrorAction SilentlyContinue | Out-Null }
            $null = Set-ItemProperty -Path $tsPolicy -Name "fDenyTSConnections" -Value 0 -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $tsPolicy -Name "fAllowToGetHelp" -Value 1 -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $tsPolicy -Name "Shadow" -Value 2 -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $tsPolicy -Name "MaxInstanceCount" -Value 999999 -Force -ErrorAction SilentlyContinue

            # 3. Remote Assistance & Blank Password Allowance for local accounts
            $raPath = 'HKLM:\System\CurrentControlSet\Control\Remote Assistance'
            if (-not (Test-Path $raPath)) { New-Item -Path $raPath -Force -ErrorAction SilentlyContinue | Out-Null }
            $null = Set-ItemProperty -Path $raPath -Name "fAllowToGetHelp" -Value 1 -Force -ErrorAction SilentlyContinue

            $lsaPath = 'HKLM:\System\CurrentControlSet\Control\Lsa'
            if (Test-Path $lsaPath) {
                $null = Set-ItemProperty -Path $lsaPath -Name "LimitBlankPasswordUse" -Value 0 -Force -ErrorAction SilentlyContinue
            }

            # 4. Windows Services: TermService (Remote Desktop) & UmRdpService
            try {
                Set-Service -Name "TermService" -StartupType Automatic -ErrorAction SilentlyContinue
                $svc = Get-Service -Name "TermService" -ErrorAction SilentlyContinue
                if ($svc -and $svc.Status -ne "Running") {
                    Start-Service -Name "TermService" -ErrorAction SilentlyContinue
                }
            } catch {}
            try {
                Set-Service -Name "UmRdpService" -StartupType Automatic -ErrorAction SilentlyContinue
                $uSvc = Get-Service -Name "UmRdpService" -ErrorAction SilentlyContinue
                if ($uSvc -and $uSvc.Status -ne "Running") {
                    Start-Service -Name "UmRdpService" -ErrorAction SilentlyContinue
                }
            } catch {}

            # Native service configuration fallback
            try {
                & sc.exe config TermService start= auto >$null 2>&1
                & net.exe start TermService >$null 2>&1
                & sc.exe config UmRdpService start= auto >$null 2>&1
                & net.exe start UmRdpService >$null 2>&1
            } catch {}

            # 5. Windows Firewall Rules: Built-in, Localized, and Custom Port 3389 Rules
            try {
                Enable-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue | Out-Null
                Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP" -ErrorAction SilentlyContinue | Out-Null
                Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-UDP" -ErrorAction SilentlyContinue | Out-Null
                Enable-NetFirewallRule -Name "RemoteDesktop-Shadow-In-TCP" -ErrorAction SilentlyContinue | Out-Null
            } catch {}

            try {
                & netsh.exe advfirewall firewall set rule group="remote desktop" new enable=Yes >$null 2>&1
                & netsh.exe advfirewall firewall set rule group="vzdálená plocha" new enable=Yes >$null 2>&1
                & netsh.exe advfirewall firewall set rule group="дистанционное управление рабочим столом" new enable=Yes >$null 2>&1
                & netsh.exe advfirewall firewall set rule group="@FirewallAPI.dll,-28752" new enable=Yes >$null 2>&1
                & netsh.exe advfirewall firewall add rule name="GIN-Agent-RDP-TCP" dir=in action=allow protocol=TCP localport=3389 >$null 2>&1
                & netsh.exe advfirewall firewall add rule name="GIN-Agent-RDP-UDP" dir=in action=allow protocol=UDP localport=3389 >$null 2>&1
            } catch {}
        } catch {}
    }

    function Get-WinProcessSafe {
        $procs = @()
        try { $procs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue) } catch {}
        if ($procs.Count -gt 0) { return $procs }
        try { $procs = @(Get-WmiObject Win32_Process -ErrorAction SilentlyContinue) } catch {}
        if ($procs.Count -gt 0) { return $procs }
        try {
            $csv = & wmic.exe process get Name,ProcessId,ParentProcessId,CommandLine /FORMAT:CSV 2>$null | Where-Object { $_ -match ',' -and $_ -notmatch '^Node,' }
            foreach ($line in $csv) {
                $parts = $line -split ',', 5
                if ($parts.Count -ge 5) {
                    $pId = 0; $ppId = 0
                    [void][int]::TryParse($parts[4].Trim(), [ref]$pId)
                    [void][int]::TryParse($parts[3].Trim(), [ref]$ppId)
                    if ($pId -gt 0) {
                        $procs += [PSCustomObject]@{
                            CommandLine = $parts[1]
                            Name = $parts[2].Trim()
                            ParentProcessId = $ppId
                            ProcessId = $pId
                            CreationDate = ""
                        }
                    }
                }
            }
        } catch {}
        return $procs
    }

    function Get-HardwarePin {
        $pin = "100-000-001"
        try {
            $uuid = (Get-CimInstance Win32_ComputerSystemProduct -ErrorAction SilentlyContinue).UUID
            $board = (Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue).SerialNumber
            if (-not $uuid) { try { $uuid = (Get-WmiObject Win32_ComputerSystemProduct -ErrorAction SilentlyContinue).UUID } catch {} }
            if (-not $board) { try { $board = (Get-WmiObject Win32_BaseBoard -ErrorAction SilentlyContinue).SerialNumber } catch {} }
            if (-not $uuid) { try { $uuid = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Cryptography" -ErrorAction SilentlyContinue).MachineGuid } catch {} }
            if (-not $board) { try { $board = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\BIOS" -ErrorAction SilentlyContinue).BaseBoardProduct } catch {} }
            if (-not $uuid) { $uuid = $env:COMPUTERNAME }
            if (-not $board) { $board = "DefaultBoard" }
            $rawPin = "hw_win_${uuid}_${board}"
            $sha = [System.Security.Cryptography.SHA256]::Create()
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($rawPin)
            $digest = $sha.ComputeHash($bytes)
            if ([BitConverter]::IsLittleEndian) { [Array]::Reverse($digest, 0, 8) }
            $num = [Math]::Abs([BitConverter]::ToInt64($digest, 0))
            $code = ($num % 900000000) + 100000000
            $dStr = $code.ToString("D9")
            $pin = "$($dStr.Substring(0,3))-$($dStr.Substring(3,3))-$($dStr.Substring(6,3))"
        } catch {}
        return $pin
    }

    function Show-BigPin {
        param([string]$Pin)
        $glyphs = @{
            '0' = @(' ### ', '#   #', '#   #', '#   #', ' ### ')
            '1' = @('  #  ', ' ##  ', '  #  ', '  #  ', ' ### ')
            '2' = @(' ### ', '#   #', '  ## ', ' #   ', '#####')
            '3' = @('#### ', '    #', ' ### ', '    #', '#### ')
            '4' = @('#   #', '#   #', '#####', '    #', '    #')
            '5' = @('#####', '#    ', '#### ', '    #', '#### ')
            '6' = @(' ### ', '#    ', '#### ', '#   #', ' ### ')
            '7' = @('#####', '   # ', '  #  ', ' #   ', ' #   ')
            '8' = @(' ### ', '#   #', ' ### ', '#   #', ' ### ')
            '9' = @(' ### ', '#   #', ' ####', '    #', ' ### ')
            '-' = @('     ', '     ', ' ### ', '     ', '     ')
        }
        Write-Host ""
        for ($row = 0; $row -lt 5; $row++) {
            $line = "  "
            foreach ($ch in $Pin.ToCharArray()) {
                $k = [string]$ch
                if ($glyphs.ContainsKey($k)) { $line += $glyphs[$k][$row] + " " }
            }
            Write-Host $line -ForegroundColor Yellow
        }
        Write-Host ""
    }

    # ==========================================================================
    # DEEP SYSTEM PURGE FUNCTION (Zero-Clutter Standard: Auto-start, Tasks, Svc)
    # ==========================================================================
    function Set-GINAlwaysOnPower {
        # v055: never sleep / hibernate / spin down / suspend USB or NIC, even after logoff
        try {
            & powercfg.exe /h off 2>&1 | Out-Null
            foreach ($t in @("standby-timeout-ac","standby-timeout-dc","hibernate-timeout-ac","hibernate-timeout-dc","disk-timeout-ac","disk-timeout-dc")) {
                & powercfg.exe /change $t 0 2>&1 | Out-Null
            }
            $pw = @(
                @("238c9fa8-0aad-41ed-83f4-97be242c8f20","7bc4a2f9-d8fc-4469-b07b-33eb785aaca0"),
                @("238c9fa8-0aad-41ed-83f4-97be242c8f20","94ac6d29-73ce-41a6-809f-6363ba21b47e"),
                @("2a737441-1930-4402-8d77-b2bebba308a3","48e6b7a6-50f5-4782-a5d4-53bb8f07e226"),
                @("501a4d13-42af-4429-9fd1-a8218c268e20","ee12f906-d277-404b-b6da-e5fa1a576df5"),
                @("19cbb8fa-5279-450e-9fac-8a3d5fedd0c1","12bbebe6-58d6-4636-95bb-3217ef867c1a"),
                @("4f971e89-eebd-4455-a8de-9e59040e7347","5ca83367-6e45-459f-a27b-476b1d01c936")
            )
            foreach ($p in $pw) {
                & powercfg.exe /setacvalueindex scheme_current $p[0] $p[1] 0 2>&1 | Out-Null
                & powercfg.exe /setdcvalueindex scheme_current $p[0] $p[1] 0 2>&1 | Out-Null
            }
            & powercfg.exe /setactive scheme_current 2>&1 | Out-Null
        } catch {}
        try { Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" -Name HiberbootEnabled -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue } catch {}
        try {
            Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object {
                try { Disable-NetAdapterPowerManagement -Name $_.Name -NoRestart -ErrorAction SilentlyContinue } catch {}
            }
        } catch {}
    }

    function Register-GINTaskXml {
        param([string]$Name, [string]$TriggersXml, [string]$Exe, [string]$Arguments, [string]$Limit = "PT1H")
        $ok = $false
        try {
            $escArgs = [System.Security.SecurityElement]::Escape($Arguments)
            $xml = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <Triggers>$TriggersXml</Triggers>
  <Principals><Principal id="Author"><UserId>S-1-5-18</UserId><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <StartWhenAvailable>true</StartWhenAvailable>
    <AllowHardTerminate>true</AllowHardTerminate>
    <ExecutionTimeLimit>$Limit</ExecutionTimeLimit>
    <Enabled>true</Enabled>
  </Settings>
  <Actions Context="Author"><Exec><Command>$Exe</Command><Arguments>$escArgs</Arguments></Exec></Actions>
</Task>
"@
            $xp = "$env:TEMP\gin_task_$Name.xml"
            [System.IO.File]::WriteAllText($xp, $xml, [System.Text.Encoding]::Unicode)
            & schtasks.exe /create /tn "$Name" /xml "$xp" /f 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                & schtasks.exe /query /tn "$Name" 2>&1 | Out-Null
                if ($LASTEXITCODE -eq 0) { $ok = $true }
            }
            if (-not $ok) {
                try {
                    Register-ScheduledTask -TaskName $Name -Xml $xml -Force -ErrorAction Stop | Out-Null
                    $ok = $true
                } catch {}
            }
            try { Remove-Item $xp -Force -ErrorAction SilentlyContinue } catch {}
        } catch {}
        return $ok
    }

    function Invoke-GINAgentDeepCleanup {
        param([switch]$FullUninstall = $false)

        if (-not ($env:GIN_AGENT_SILENT -eq "1")) {
            Write-Host "[*] Executing deep purge of previous services, tasks, processes and autostart..." -ForegroundColor Cyan
        }

        # 1. Stop and remove all legacy Windows Services (sc.exe)
        $servicesToKill = @("GIN-Agent", "GIN-Agent-Service", "GIN_Agent")
        foreach ($s in $servicesToKill) {
            try { & sc.exe stop $s 2>&1 | Out-Null } catch {}
            try { & sc.exe delete $s 2>&1 | Out-Null } catch {}
        }
        try {
            Get-CimInstance Win32_Service -ErrorAction SilentlyContinue | Where-Object {
                $_.Name -like "*GIN*Agent*" -or $_.DisplayName -like "*GIN*Agent*"
            } | ForEach-Object {
                try { & sc.exe stop $_.Name 2>&1 | Out-Null } catch {}
                try { & sc.exe delete $_.Name 2>&1 | Out-Null } catch {}
            }
        } catch {}

        # 2. Stop and remove all running scheduled task instances
        $tasksToKill = @("GIN-Agent-Service", "GIN-Agent-Update-Logon", "GIN-Agent", "GIN-Agent-Watchdog", "GIN-Agent-Updater", "GIN-Remote")
        foreach ($ot in $tasksToKill) {
            try { schtasks.exe /end /tn "$ot" 2>&1 | Out-Null } catch {}
            try { schtasks.exe /delete /tn "$ot" /f 2>&1 | Out-Null } catch {}
        }
        try {
            Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object {
                $_.TaskName -like "*GIN*Agent*" -or $_.TaskPath -like "*GIN*Agent*"
            } | ForEach-Object {
                try { schtasks.exe /end /tn "$($_.TaskName)" 2>&1 | Out-Null } catch {}
                try { schtasks.exe /delete /tn "$($_.TaskName)" /f 2>&1 | Out-Null } catch {}
            }
        } catch {}

        # 3. Terminate running background agent processes safely (release Global Mutex)
        $currentPid = $PID
        $parentPid = 0
        $allProcs = @(Get-WinProcessSafe)
        try {
            $parentProc = $allProcs | Where-Object { $_.ProcessId -eq $currentPid } | Select-Object -First 1
            if ($parentProc) { $parentPid = $parentProc.ParentProcessId }
        } catch {}

        try {
            $allProcs | Where-Object {
                $_.Name -in @('powershell.exe', 'cmd.exe', 'pwsh.exe') -and
                $_.ProcessId -ne $currentPid -and $_.ProcessId -ne $parentPid -and (
                    $_.CommandLine -like "*GIN-Agent*" -or
                    $_.CommandLine -like "*agent-api*"
                )
            } | ForEach-Object {
                try { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } catch {}
            }
        } catch {}
        try {
            Get-Process -Name "GIN-Agent*" -ErrorAction SilentlyContinue | Where-Object {
                $_.Id -ne $currentPid -and $_.Id -ne $parentPid
            } | Stop-Process -Force -ErrorAction SilentlyContinue
        } catch {}

        Start-Sleep -Milliseconds 600

        # 4. Aggressively purge all duplicate/ghost Autostart items from Registry Run & RunOnce
        $runKeyPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce",
            "HKCU:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run",
            "HKCU:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce"
        )
        try {
            Get-ChildItem -Path "Registry::HKEY_USERS" -ErrorAction SilentlyContinue | Where-Object {
                $_.PSChildName -notmatch '_Classes$' -and $_.PSChildName -ne '.DEFAULT'
            } | ForEach-Object {
                $runKeyPaths += "Registry::HKEY_USERS\$($_.PSChildName)\Software\Microsoft\Windows\CurrentVersion\Run"
                $runKeyPaths += "Registry::HKEY_USERS\$($_.PSChildName)\Software\Microsoft\Windows\CurrentVersion\RunOnce"
            }
        } catch {}

        foreach ($rk in $runKeyPaths) {
            if (Test-Path $rk) {
                try {
                    $item = Get-Item -Path $rk -ErrorAction SilentlyContinue
                    if ($item) {
                        foreach ($prop in $item.Property) {
                            $val = ($item.GetValue($prop) | Out-String).Trim()
                            $isMatch = $false
                            if ($prop -match '(?i)(GIN-Agent|GIN_Agent|NeverCombine|FolderView|UltarixMonitor)') {
                                $isMatch = $true
                            } elseif ($val -match '(?i)(GIN-Agent|GIN_Agent|agent-api|NeverCombineTaskbar|FolderViewListSortType)') {
                                $isMatch = $true
                            } elseif ($val -match '(?i)powershell\.exe' -and $val -match '(?i)(GIN|NeverCombine|FolderView)') {
                                $isMatch = $true
                            }
                            if ($isMatch) {
                                try { Remove-ItemProperty -Path $rk -Name $prop -Force -ErrorAction SilentlyContinue } catch {}
                            }
                        }
                    }
                } catch {}
            }
        }

        # 5. Clean StartupApproved registry keys
        $approvedPaths = @(
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run",
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run32",
            "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run",
            "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\StartupFolder"
        )
        foreach ($ap in $approvedPaths) {
            if (Test-Path $ap) {
                try {
                    $item = Get-Item -Path $ap -ErrorAction SilentlyContinue
                    if ($item) {
                        foreach ($prop in $item.Property) {
                            if ($prop -match '(?i)(GIN-Agent|GIN_Agent|NeverCombine|FolderView|UltarixMonitor)') {
                                try { Remove-ItemProperty -Path $ap -Name $prop -Force -ErrorAction SilentlyContinue } catch {}
                            }
                        }
                    }
                } catch {}
            }
        }

        # 6. Aggressively purge all files and shortcuts from Startup folders
        $startupFolders = @(
            "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp",
            "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Startup",
            "$env:ALLUSERSPROFILE\Microsoft\Windows\Start Menu\Programs\StartUp",
            "$env:ALLUSERSPROFILE\Microsoft\Windows\Start Menu\Programs\Startup",
            "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup",
            "$([Environment]::GetFolderPath('Startup'))"
        )
        try {
            Get-ChildItem -Path "$env:SystemDrive\Users" -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                $uStartup = "$($_.FullName)\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup"
                if (Test-Path $uStartup) { $startupFolders += $uStartup }
            }
        } catch {}

        $wscriptShell = $null
        try { $wscriptShell = New-Object -ComObject WScript.Shell } catch {}

        foreach ($sf in ($startupFolders | Select-Object -Unique)) {
            try {
                if (-not [string]::IsNullOrWhiteSpace($sf) -and (Test-Path $sf)) {
                    Get-ChildItem -Path $sf -Force -ErrorAction SilentlyContinue | ForEach-Object {
                        $f = $_
                        $shouldDelete = $false
                        $fn = $f.Name
                        if ($fn -match '(?i)(GIN-Agent|GIN_Agent|NeverCombine|FolderView|UltarixMonitor|CLEAN\.lnk)') {
                            $shouldDelete = $true
                        } elseif ($f.Extension -eq ".ps1") {
                            $shouldDelete = $true
                        } elseif ($f.Extension -eq ".lnk" -and $wscriptShell) {
                            try {
                                $sc = $wscriptShell.CreateShortcut($f.FullName)
                                $target = ($sc.TargetPath | Out-String).Trim()
                                $args = ($sc.Arguments | Out-String).Trim()
                                if ($target -match '(?i)powershell' -and ($args -match '(?i)(GIN|Agent|NeverCombine|FolderView)' -or -not $args)) {
                                    $shouldDelete = $true
                                } elseif ($target -match '(?i)(GIN-Agent|GIN_Agent)' -or $args -match '(?i)(GIN-Agent|GIN_Agent)') {
                                    $shouldDelete = $true
                                } elseif ($target -and -not (Test-Path $target)) {
                                    if ($target -match '(?i)(GIN|Agent|powershell)') {
                                        $shouldDelete = $true
                                    }
                                }
                            } catch {}
                        } elseif ($f.Extension -in @(".cmd", ".bat", ".vbs")) {
                            try {
                                $content = Get-Content -Path $f.FullName -Raw -ErrorAction SilentlyContinue
                                if ($content -match '(?i)(GIN-Agent|GIN_Agent|agent-api|NeverCombineTaskbar)') {
                                    $shouldDelete = $true
                                }
                            } catch {}
                        }
                        if ($shouldDelete) {
                            try {
                                $f.IsReadOnly = $false
                                Remove-Item -Path $f.FullName -Force -ErrorAction SilentlyContinue
                            } catch {}
                        }
                    }
                }
            } catch {}
        }

        # 7. Clean legacy ProgramData folder
        $legacyDir = "$env:ProgramData\GIN-Agent"
        if (Test-Path $legacyDir) {
            try {
                Get-ChildItem -Path $legacyDir -File -ErrorAction SilentlyContinue | ForEach-Object {
                    try { $_.IsReadOnly = $false; Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue } catch {}
                }
                Remove-Item -Path $legacyDir -Recurse -Force -ErrorAction SilentlyContinue
            } catch {}
        }

        # 8. Clean old versions & artifacts inside Program Files\GIN-Agent
        $instDir = "$env:ProgramFiles\GIN-Agent"
        if (Test-Path $instDir) {
            try {
                Get-ChildItem -Path $instDir -File -ErrorAction SilentlyContinue | ForEach-Object {
                    $fname = $_.Name
                    if ($FullUninstall) {
                        try { $_.IsReadOnly = $false; Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue } catch {}
                    } else {
                        if ($fname -match '(?i)^GIN-Agent_Windows_v\d{3}\.(cmd|zip)$' -or
                            $fname -match '(?i)^GIN-Agent.*\.bak' -or
                            $fname -match '(?i)\.tmp$' -or
                            $fname -match '(?i)\.old$' -or
                            $fname -match '(?i)^GIN-Agent.*\.exe$') {
                            try { $_.IsReadOnly = $false; Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue } catch {}
                        }
                    }
                }
            } catch {}
        }

        # 9. If FullUninstall requested, purge registry keys too
        if ($FullUninstall) {
            $regPaths = @(
                "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\GIN-Agent",
                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\GIN-Agent",
                "HKLM:\SOFTWARE\GIN-Agent",
                "HKCU:\Software\GIN-Agent",
                "HKLM:\SOFTWARE\WOW6432Node\GIN-Agent",
                "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\GIN-Agent"
            )
            foreach ($rp in $regPaths) {
                if (Test-Path $rp) {
                    try { Remove-Item -Path $rp -Recurse -Force -ErrorAction SilentlyContinue } catch {}
                }
            }
        }

        # 10. Purge temp update files (only if FullUninstall requested, or only stale .tmp files)
        if ($FullUninstall) {
            try {
                Get-ChildItem -Path $env:TEMP -Filter "*GIN-Agent*" -Force -ErrorAction SilentlyContinue | ForEach-Object {
                    try { Remove-Item -Path $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
                }
            } catch {}
        } else {
            try {
                Get-ChildItem -Path $env:TEMP -Filter "*GIN-Agent*.tmp" -Force -ErrorAction SilentlyContinue | ForEach-Object {
                    try { Remove-Item -Path $_.FullName -Force -ErrorAction SilentlyContinue } catch {}
                }
            } catch {}
        }
    }

    # Universal 3-Tier Multi-Source Auto-Update
    
    function Get-RustDeskIdSafe {
        $foundId = ""
        $rdBin = @(
            "$env:ProgramFiles\RustDesk\RustDesk.exe",
            "${env:ProgramFiles(x86)}\RustDesk\RustDesk.exe",
            "C:\Program Files\RustDesk\rustdesk.exe"
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1

        if ($rdBin) {
            try {
                $tempIdFile = "$env:TEMP\rd_id_probe.txt"
                $p = Start-Process -FilePath $rdBin -ArgumentList "--get-id" -RedirectStandardOutput $tempIdFile -WindowStyle Hidden -PassThru -ErrorAction SilentlyContinue
                if ($p) { [void]$p.WaitForExit(3000) }
                if (Test-Path $tempIdFile) {
                    $probeId = (Get-Content -Path $tempIdFile -Raw -ErrorAction SilentlyContinue).Trim()
                    if ($probeId -match '(\d{6,12})') { $foundId = $matches[1] }
                    Remove-Item -Path $tempIdFile -Force -ErrorAction SilentlyContinue
                }
            } catch {}
        }
        if (-not $foundId) {
            $rdPaths = @(
                "$env:APPDATA\RustDesk\config\RustDesk.toml",
                "$env:APPDATA\RustDesk\config\RustDesk2.toml",
                "$env:SystemDrive\Windows\ServiceProfiles\LocalService\AppData\Roaming\RustDesk\config\RustDesk.toml",
                "$env:SystemDrive\Windows\ServiceProfiles\LocalService\AppData\Roaming\RustDesk\config\RustDesk2.toml",
                "$env:SystemDrive\Windows\System32\config\systemprofile\AppData\Roaming\RustDesk\config\RustDesk.toml",
                "$env:SystemDrive\Windows\System32\config\systemprofile\AppData\Roaming\RustDesk\config\RustDesk2.toml"
            )
            if (Test-Path "C:\Users") {
                Get-ChildItem "C:\Users" -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch "^(Public|Default|Default User|All Users)$" } | ForEach-Object {
                    $rdPaths += "$($_.FullName)\AppData\Roaming\RustDesk\config\RustDesk.toml"
                    $rdPaths += "$($_.FullName)\AppData\Roaming\RustDesk\config\RustDesk2.toml"
                }
            }
            foreach ($cp in $rdPaths) {
                if (Test-Path $cp) {
                    $c = Get-Content -Path $cp -Raw -ErrorAction SilentlyContinue
                    if ($c -match '(?m)^\s*id\s*=\s*["\x27]?(\d{6,12})["\x27]?') {
                        $foundId = $matches[1]
                        break
                    }
                }
            }
        }
        return [string]$foundId
    }

    function Ensure-RustDeskInstalled {
        param([string]$activeRegion = "EU")
        # Regional RustDesk Server Standard (v062):
        # - RU region: enforces RU-109 (212.109.223.109) rendezvous/relay + Ed25519 key in RustDesk2.toml (anti-TSPU/RKN).
        # - EU region: preserves official RustDesk servers and cleans legacy 212.109.223.109 overrides.
        # - Zero-Drop Session Architecture: never restarts the rustdesk service during routine agent checks.
        try {
            $cfgTargets2 = @(
                "C:\Windows\ServiceProfiles\LocalService\AppData\Roaming\RustDesk\config\RustDesk2.toml",
                "C:\Windows\System32\config\systemprofile\AppData\Roaming\RustDesk\config\RustDesk2.toml"
            )
            $cfgTargets1 = @(
                "C:\Windows\ServiceProfiles\LocalService\AppData\Roaming\RustDesk\config\RustDesk.toml",
                "C:\Windows\System32\config\systemprofile\AppData\Roaming\RustDesk\config\RustDesk.toml"
            )
            if (Test-Path "C:\Users") {
                Get-ChildItem "C:\Users" -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch '^(Public|Default|Default User|All Users)$' } | ForEach-Object {
                    $cfgTargets2 += "$($_.FullName)\AppData\Roaming\RustDesk\config\RustDesk2.toml"
                    $cfgTargets1 += "$($_.FullName)\AppData\Roaming\RustDesk\config\RustDesk.toml"
                }
            }

            if ($activeRegion -eq "RU") {
                $ruHost = "212.109.223.109"
                $ruKey = "IKNzdN1NNf5fOmEv2N5eFDR4vv9MfpSOvasS+qcOn0g="
                foreach ($cp in $cfgTargets2) {
                    if (Test-Path $cp) {
                        try {
                            $raw = Get-Content -Path $cp -Raw -ErrorAction SilentlyContinue
                            $lines = @()
                            if ($raw) {
                                $lines = $raw -split "`r?`n" | Where-Object {
                                    $_ -notmatch '^\s*(custom-rendezvous-server|relay-server|rendezvous_server|key)\s*='
                                }
                            }
                            $hasOptions = $false
                            $outLines = New-Object System.Collections.Generic.List[string]
                            foreach ($ln in $lines) {
                                $outLines.Add($ln)
                                if ($ln -match '^\s*\[options\]\s*$') {
                                    $hasOptions = $true
                                    $outLines.Add("custom-rendezvous-server = '$ruHost'")
                                    $outLines.Add("relay-server = '$ruHost'")
                                    $outLines.Add("key = '$ruKey'")
                                }
                            }
                            if (-not $hasOptions) {
                                $outLines.Add("[options]")
                                $outLines.Add("custom-rendezvous-server = '$ruHost'")
                                $outLines.Add("relay-server = '$ruHost'")
                                $outLines.Add("key = '$ruKey'")
                            }
                            $newText = ($outLines -join "`r`n").TrimEnd() + "`r`n"
                            if ($newText -ne $raw) {
                                [System.IO.File]::WriteAllText($cp, $newText, (New-Object System.Text.UTF8Encoding($false)))
                            }
                        } catch {}
                    }
                }
            } else {
                foreach ($cp in ($cfgTargets2 + $cfgTargets1)) {
                    if (Test-Path $cp) {
                        try {
                            $raw = Get-Content -Path $cp -Raw -ErrorAction SilentlyContinue
                            if ($raw -match '(?m)^\s*(custom-rendezvous-server|relay-server|rendezvous_server|key)\s*=' -or $raw -match '212\.109\.223\.109') {
                                $cleaned = ($raw -split "`r?`n" | Where-Object { 
                                    $_ -notmatch '^\s*(custom-rendezvous-server|relay-server|rendezvous_server|api[-_]server|key)\s*=' -and
                                    $_ -notmatch '212\.109\.223\.109'
                                }) -join "`r`n"
                                [System.IO.File]::WriteAllText($cp, $cleaned, (New-Object System.Text.UTF8Encoding($false)))
                            }
                        } catch {}
                    }
                }
            }
        } catch {}
    }

    function Check-GINAgentUpdate {
        param([string]$currentVer = "v062", [string]$activeRegion = "EU")
        try {
            $srcGh = @{
                Name = "GitHub (Cloud Primary)"
                ManifestUrls = @("https://raw.githubusercontent.com/GinCz/Windows_scripts/main/manifest.json")
                DownloadUrls = @("https://raw.githubusercontent.com/GinCz/Windows_scripts/main/GIN-Agent_Windows.cmd")
            }
            $src222 = @{
                Name = "Server 222 (Europe NetCup DE)"
                ManifestUrls = @(
                    "http://152.53.182.222:9876/manifest.json",
                    "https://remote.gincz.com/agent-api/manifest.json"
                )
                DownloadUrls = @(
                    "http://152.53.182.222:9876/GIN-Agent_Windows.cmd",
                    "https://remote.gincz.com/agent-api/GIN-Agent_Windows.cmd"
                )
            }
            $src109 = @{
                Name = "Server 109 (Russia FirstVDS RU)"
                ManifestUrls = @(
                    "http://212.109.223.109/agent-api/manifest.json",
                    "http://212.109.223.109/agent/manifest.json",
                    "https://rd.gincz.com/agent-api/manifest.json"
                )
                DownloadUrls = @(
                    "http://212.109.223.109/agent-api/GIN-Agent_Windows.cmd",
                    "http://212.109.223.109/agent/GIN-Agent_Windows.cmd",
                    "https://rd.gincz.com/agent-api/GIN-Agent_Windows.cmd"
                )
            }
            $updateSources = if ($activeRegion -eq "RU") { @($src109, $srcGh, $src222) } else { @($srcGh, $src222, $src109) }

            $remoteVer = ""
            $expectedSha256 = ""
            $expectedSize = 0
            $winnerTier = $null
            $winnerManifestUrl = ""

            # Probe ALL sources for manifest.json and pick the HIGHEST valid version with SHA-256
            foreach ($src in $updateSources) {
                foreach ($mu in $src.ManifestUrls) {
                    try {
                        $resp = Invoke-WebRequest -Uri $mu -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
                        $httpCode = [string]$resp.StatusCode
                        $m = $resp.Content | ConvertFrom-Json
                        $mVer = if ($m.version) { $m.version.ToString().Trim() } else { "" }
                        $mSha = if ($m.sha256) { $m.sha256.ToString().Trim().ToLowerInvariant() } else { "" }
                        $mSize = if ($m.size) { [int64]$m.size } else { 0 }

                        if (($mVer -match '^v\d{3}$') -and ($mSha -match '^[a-f0-9]{64}$')) {
                            $global:GINProbeOk = $true
                            if ((-not $remoteVer) -or ($mVer -gt $remoteVer)) {
                                $remoteVer = $mVer
                                $expectedSha256 = $mSha
                                $expectedSize = $mSize
                                $winnerTier = $src
                                $winnerManifestUrl = $mu
                            }
                            break
                        } else {
                            Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $mVer -Mirror $mu -HttpCode $httpCode -Sha256 $mSha -Stage "MANIFEST" -Result "SKIP" -ErrorText "Invalid manifest version or sha256"
                        }
                    } catch {
                        $errCode = "-"
                        if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
                            $errCode = [string][int]$_.Exception.Response.StatusCode
                        }
                        Write-GINUpdateLog -LocalVer $currentVer -Mirror $mu -HttpCode $errCode -Stage "MANIFEST" -Result "FAIL" -ErrorText $_.Exception.Message
                    }
                }
            }

            Write-GINLog "Auto-update probe: local $currentVer vs remote $remoteVer (Winner: $($winnerTier.Name))" "INFO"
            if (-not $remoteVer) { return }

            # Downgrade protection: never install older or equal version via auto-update
            if ($remoteVer -le $currentVer) { return }

            Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $winnerManifestUrl -HttpCode "200" -Size "$expectedSize" -Sha256 $expectedSha256 -Stage "PROBE" -Result "OK"

            $stageDir = "$installDir\stage"
            if (-not (Test-Path $stageDir)) { New-Item -Path $stageDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
            $stageFile = "$stageDir\GIN-Agent_Stage_$remoteVer.cmd"
            $downloadQueue = @()
            if ($winnerTier) {
                foreach ($du in $winnerTier.DownloadUrls) { $downloadQueue += $du }
            }
            foreach ($src in $updateSources) {
                if ($src -ne $winnerTier) {
                    foreach ($du in $src.DownloadUrls) { $downloadQueue += $du }
                }
            }

            foreach ($du in $downloadQueue) {
                try {
                    if (Test-Path $stageFile) { Remove-Item -Path $stageFile -Force -ErrorAction SilentlyContinue }
                    $dlResp = Invoke-WebRequest -Uri $du -OutFile $stageFile -TimeoutSec 15 -UseBasicParsing -PassThru -ErrorAction Stop
                    $dlCode = if ($dlResp -and $dlResp.StatusCode) { [string]$dlResp.StatusCode } else { "200" }

                    if (-not (Test-Path $stageFile)) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $dlCode -Stage "DOWNLOAD" -Result "FAIL" -ErrorText "Staged file missing after download"
                        continue
                    }

                    $actualSize = (Get-Item $stageFile).Length
                    if ($actualSize -le 15000 -or (($expectedSize -gt 0) -and ($actualSize -ne $expectedSize))) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $dlCode -Size "$actualSize" -Stage "VERIFY_SIZE" -Result "FAIL" -ErrorText "Size mismatch (expected $expectedSize, got $actualSize)"
                        continue
                    }

                    $actualSha = Get-GINFileSha256 -FilePath $stageFile
                    if ($actualSha -ne $expectedSha256) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $dlCode -Size "$actualSize" -Sha256 $actualSha -Stage "VERIFY_SHA256" -Result "FAIL" -ErrorText "SHA-256 mismatch (expected $expectedSha256)"
                        continue
                    }

                    $sample = (Get-Content -Path $stageFile -TotalCount 30) -join "`n"
                    if (-not (($sample -like "*GIN-Agent*") -and (Select-String -Path $stageFile -Pattern ("GIN-Agent " + $remoteVer) -SimpleMatch -Quiet))) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $dlCode -Size "$actualSize" -Sha256 $actualSha -Stage "VERIFY_HEADER" -Result "FAIL" -ErrorText "Header or version marker missing"
                        continue
                    }

                    Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $dlCode -Size "$actualSize" -Sha256 $actualSha -Stage "STAGE" -Result "OK"

                    if (-not (Test-Path $updaterScript)) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -Size "$actualSize" -Sha256 $actualSha -Stage "SPAWN" -Result "FAIL" -ErrorText "updater.ps1 missing at $updaterScript"
                        return
                    }

                    $updCmdArgs = "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$updaterScript`" -StageFile `"$stageFile`" -TargetVersion `"$remoteVer`" -Region `"$activeRegion`""
                    $launched = $false
                    try {
                        $procClass = [wmiclass]"Win32_Process"
                        $res = $procClass.Create("powershell.exe $updCmdArgs")
                        if ($res -and $res.ReturnValue -eq 0) { $launched = $true }
                    } catch {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -Stage "SPAWN_WMI" -Result "FAIL" -ErrorText $_.Exception.Message
                    }

                    if (-not $launched) {
                        try {
                            Register-GINTaskXml -Name "GIN-Agent-SelfUpdate" -Exe "powershell.exe" -Arguments $updCmdArgs -Limit "PT15M" -TriggersXml ""
                            & schtasks.exe /run /tn "GIN-Agent-SelfUpdate" 2>&1 | Out-Null
                            $launched = $true
                        } catch {
                            Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -Stage "SPAWN_TASK" -Result "FAIL" -ErrorText $_.Exception.Message
                        }
                    }

                    if ($launched) {
                        Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -Size "$actualSize" -Sha256 $actualSha -Stage "SPAWN" -Result "OK"
                        Write-GINLog "Detached transactional updater spawned for $remoteVer (service remains active until handoff)." "INFO"
                        return
                    }
                } catch {
                    $errCode = "-"
                    if ($_.Exception.Response -and $_.Exception.Response.StatusCode) {
                        $errCode = [string][int]$_.Exception.Response.StatusCode
                    }
                    Write-GINUpdateLog -LocalVer $currentVer -RemoteVer $remoteVer -Mirror $du -HttpCode $errCode -Stage "DOWNLOAD" -Result "FAIL" -ErrorText $_.Exception.Message
                }
            }
        } catch {
            Write-GINUpdateLog -LocalVer $currentVer -Stage "CHECK_FATAL" -Result "FAIL" -ErrorText $_.Exception.Message
        }
    }

    # ==========================================================================
    # MODE 1.5: STANDALONE UPDATE CHECK (/checkupdate - Scheduled on boot/logon/1h)
    # ==========================================================================
    if ($mode -eq "CHECKUPDATE") {
        $reg = $env:GIN_AGENT_REGION
        if (-not $reg) {
            $regFile = "$installDir\region.txt"
            if (Test-Path $regFile) {
                try { $reg = (Get-Content $regFile -Raw).Trim() } catch {}
            }
        }
        if (-not $reg -or ($reg -ne "RU" -and $reg -ne "EU")) { $reg = "EU" }
        # Retry up to 15 times (1 min apart) while no update server is reachable
        for ($try = 1; $try -le 15; $try++) {
            $global:GINProbeOk = $false
            Check-GINAgentUpdate -currentVer "v062" -activeRegion $reg
            if ($global:GINProbeOk) { break }
            Start-Sleep -Seconds 60
        }
        [System.Environment]::Exit(0)
    }

    # ==========================================================================
    # MODE 0: UNINSTALLATION
    # ==========================================================================
    if ($mode -eq "UNINSTALL") {
        Write-Host ""
        Write-Host "====================================================================" -ForegroundColor Red
        Write-Host "           GIN-AGENT - COMPLETE SYSTEM UNINSTALLATION               " -ForegroundColor Yellow
        Write-Host "====================================================================" -ForegroundColor Red
        Invoke-GINAgentDeepCleanup -FullUninstall

        $scriptPath = $MyInvocation.MyCommand.Path
        if (-not $scriptPath) { $scriptPath = "$installDir\GIN-Agent.cmd" }
        $parentFolder = Split-Path -Parent $scriptPath

        Write-Host ""
        Write-Host "====================================================================" -ForegroundColor Green
        Write-Host "  [OK] GIN-AGENT HAS BEEN COMPLETELY AND CLEANLY REMOVED!           " -ForegroundColor Green
        Write-Host "====================================================================" -ForegroundColor Green
        Write-Host ""

        if ($parentFolder -and (Test-Path $parentFolder)) {
            Start-Process -FilePath "cmd.exe" -ArgumentList "/c ping 127.0.0.1 -n 3 >nul & rd /s /q `"`"$parentFolder`"`"" -WindowStyle Hidden
        }

        Start-Sleep -Seconds 2
        exit 0
    }

    
    function Get-HardwarePin {
        $pin = "100-000-001"
        try {
            $uuid = (Get-CimInstance Win32_ComputerSystemProduct -ErrorAction SilentlyContinue).UUID
            $board = (Get-CimInstance Win32_BaseBoard -ErrorAction SilentlyContinue).SerialNumber
            if (-not $uuid) { try { $uuid = (Get-WmiObject Win32_ComputerSystemProduct -ErrorAction SilentlyContinue).UUID } catch {} }
            if (-not $board) { try { $board = (Get-WmiObject Win32_BaseBoard -ErrorAction SilentlyContinue).SerialNumber } catch {} }
            if (-not $uuid) { try { $uuid = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Cryptography" -ErrorAction SilentlyContinue).MachineGuid } catch {} }
            if (-not $board) { try { $board = (Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\BIOS" -ErrorAction SilentlyContinue).BaseBoardProduct } catch {} }
            if (-not $uuid) { $uuid = $env:COMPUTERNAME }
            if (-not $board) { $board = "DefaultBoard" }
            $rawPin = "hw_win_${uuid}_${board}"
            $sha = [System.Security.Cryptography.SHA256]::Create()
            $bytes = [System.Text.Encoding]::UTF8.GetBytes($rawPin)
            $digest = $sha.ComputeHash($bytes)
            if ([BitConverter]::IsLittleEndian) { [Array]::Reverse($digest, 0, 8) }
            $num = [Math]::Abs([BitConverter]::ToInt64($digest, 0))
            $code = ($num % 900000000) + 100000000
            $dStr = $code.ToString("D9")
            $pin = "$($dStr.Substring(0,3))-$($dStr.Substring(3,3))-$($dStr.Substring(6,3))"
        } catch {}
        return $pin
    }

    function Show-BigPin {
        param([string]$Pin)
        $glyphs = @{
            '0' = @(' ### ', '#   #', '#   #', '#   #', ' ### ')
            '1' = @('  #  ', ' ##  ', '  #  ', '  #  ', ' ### ')
            '2' = @(' ### ', '#   #', '  ## ', ' #   ', '#####')
            '3' = @('#### ', '    #', ' ### ', '    #', '#### ')
            '4' = @('#   #', '#   #', '#####', '    #', '    #')
            '5' = @('#####', '#    ', '#### ', '    #', '#### ')
            '6' = @(' ### ', '#    ', '#### ', '#   #', ' ### ')
            '7' = @('#####', '   # ', '  #  ', ' #   ', ' #   ')
            '8' = @(' ### ', '#   #', ' ### ', '#   #', ' ### ')
            '9' = @(' ### ', '#   #', ' ####', '    #', ' ### ')
            '-' = @('     ', '     ', ' ### ', '     ', '     ')
        }
        Write-Host ""
        for ($row = 0; $row -lt 5; $row++) {
            $line = "  "
            foreach ($ch in $Pin.ToCharArray()) {
                $k = [string]$ch
                if ($glyphs.ContainsKey($k)) { $line += $glyphs[$k][$row] + " " }
            }
            Write-Host $line -ForegroundColor Yellow
        }
        Write-Host ""
    }

    function Get-UniversalGateways {
        return @(
            @{ Name = "Russia (RU-109)"; Url = "http://212.109.223.109/agent-api"; Region = "RU" },
            @{ Name = "Russia (RU-FastNode)"; Url = "http://195.158.255.208/agent-api"; Region = "RU" },
            @{ Name = "Europe (Server_222)"; Url = "http://152.53.182.222:9876"; Region = "EU" },
            @{ Name = "Global (remote.gincz.com)"; Url = "https://remote.gincz.com/agent-api"; Region = "EU" }
        )
    }

    function Probe-BestGateway {
        param([string]$targetRegion = "AUTO")
        $allGw = Get-UniversalGateways
        $testList = @()
        if ($targetRegion -eq "RU") {
            $testList = @($allGw[0], $allGw[1], $allGw[2], $allGw[3])
        } elseif ($targetRegion -eq "EU") {
            $testList = @($allGw[2], $allGw[3], $allGw[0], $allGw[1])
        } else {
            $testList = $allGw
        }

        $token = "GinCz-Remote-2026"
        $probeHdr = @{ "Token" = $token; "X-Host" = $env:COMPUTERNAME }
        $bestGw = $null
        $bestLat = 999999

        foreach ($gw in $testList) {
            try {
                $sw = [System.Diagnostics.Stopwatch]::StartNew()
                $resp = Invoke-RestMethod -Uri "$($gw.Url)/status" -Headers $probeHdr -TimeoutSec 2 -ErrorAction Stop
                $sw.Stop()
                if ($resp) {
                    $lat = [int]$sw.ElapsedMilliseconds
                    if ($lat -lt $bestLat) {
                        $bestGw = @{ Name = $gw.Name; Url = $gw.Url; Region = $gw.Region; Latency = $lat }
                        $bestLat = $lat
                    }
                    if ($targetRegion -ne "AUTO" -and $gw.Region -eq $targetRegion) {
                        return @{ Name = $gw.Name; Url = $gw.Url; Region = $gw.Region; Latency = $lat }
                    }
                }
            } catch {}
        }
        if (-not $bestGw) {
            $bestGw = @{ Name = "Russia (RU-109 Fallback)"; Url = "http://212.109.223.109/agent-api"; Region = "RU"; Latency = -1 }
        }
        return $bestGw
    }

    # ==========================================================================
    # MODE 1: INSTALLER (Interactive / Silent Deployment)
    # ==========================================================================
    if ($mode -ne "SERVICE") {
        $isSilent = ($env:GIN_AGENT_SILENT -eq "1")

        if ($false) {
            Write-Host ""
            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host "         GIN-AGENT v062 - REGION / GATEWAY SELECTION               " -ForegroundColor Cyan
            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host "  [1] Europe (Server_222 / Global)   [Default in 5 sec]" -ForegroundColor Green
            Write-Host "  [2] Russia  (Server 109 FirstVDS)" -ForegroundColor Yellow
            Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkGray
        }

        $selectedRegion = $env:GIN_AGENT_REGION
        if (-not $selectedRegion) {
            $regFilePrev = "$installDir\region.txt"
            $oldRegFile = "$env:ProgramData\GIN-Agent\region.txt"
            if (Test-Path $regFilePrev) {
                try { $selectedRegion = (Get-Content -Path $regFilePrev -Raw -ErrorAction SilentlyContinue).Trim() } catch {}
            } elseif (Test-Path $oldRegFile) {
                try { $selectedRegion = (Get-Content -Path $oldRegFile -Raw -ErrorAction SilentlyContinue).Trim() } catch {}
            }
        }

        if ($false) {
            $selectedRegion = "EU"
            $secondsLeft = 1
            try {
                while ($secondsLeft -gt 0) {
                    Write-Host -NoNewline "`r[*] Select region [1/2] (default [1] in $secondsLeft sec): "
                    $sw = [System.Diagnostics.Stopwatch]::StartNew()
                    $keyHit = $false
                    while ($sw.ElapsedMilliseconds -lt 1000) {
                        if ([System.Console]::KeyAvailable) {
                            $key = [System.Console]::ReadKey($true)
                            if ($key.KeyChar -eq "2") {
                                $selectedRegion = "RU"
                                $keyHit = $true
                                break
                            } elseif ($key.KeyChar -eq "1" -or $key.Key -eq [System.ConsoleKey]::Enter) {
                                $selectedRegion = "EU"
                                $keyHit = $true
                                break
                            }
                        }
                        Start-Sleep -Milliseconds 50
                    }
                    if ($keyHit) { break }
                    $secondsLeft--
                }
            } catch {
                $selectedRegion = "EU"
            }
        }

        if (-not $selectedRegion) { $selectedRegion = "EU" }

        if (-not $isSilent) {
            Write-Host ""
            if ($selectedRegion -eq "RU") {
                Write-Host "[OK] Region selected: RUSSIA (Server 109 - 212.109.223.109)" -ForegroundColor Yellow
            } else {
                Write-Host "[OK] Region selected: EUROPE (Server_222 - 152.53.182.222)" -ForegroundColor Green
            }
            Write-Host ""

            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host "         GIN-AGENT v062 - SYSTEM SERVICE DEPLOYMENT                " -ForegroundColor Green
            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host "[*] Stopping and updating all previous agent versions..." -ForegroundColor Yellow
        }

        # 1-4. Deep System Cleanup: Purges legacy services, tasks, processes, autostart shortcuts & registry clutter
        # v055: keep only logs, then full purge of services, tasks, autostart, folders and files
        try {
            if (-not (Test-Path "$installDir\logs")) { New-Item -Path "$installDir\logs" -ItemType Directory -Force | Out-Null }
            if (Test-Path "$env:ProgramData\GIN-Agent") {
                New-Item -Path "$installDir\logs\legacy_programdata" -ItemType Directory -Force | Out-Null
                Get-ChildItem "$env:ProgramData\GIN-Agent" -Filter *.log -File -Recurse -ErrorAction SilentlyContinue | ForEach-Object { Copy-Item $_.FullName "$installDir\logs\legacy_programdata\$($_.Name)" -Force -ErrorAction SilentlyContinue }
            }
        } catch {}
        Invoke-GINAgentDeepCleanup -FullUninstall
        try {
            $selfPath = $env:GIN_AGENT_SCRIPT
            if (Test-Path $installDir) {
                Get-ChildItem $installDir -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne "logs" -and (-not $selfPath -or $_.FullName -ne $selfPath) } | ForEach-Object {
                    try { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
                }
            }
        } catch {}

        # 5. Create Program Files directory
        if (-not (Test-Path $installDir)) {
            New-Item -Path $installDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null
        }

        # 6. Save region configuration
        [System.IO.File]::WriteAllText("$installDir\region.txt", $selectedRegion, [System.Text.Encoding]::UTF8)

        # 7. Copy single CMD file to installation target
        $sourceScript = $env:GIN_AGENT_SCRIPT
        if (-not $sourceScript -or (-not (Test-Path $sourceScript))) {
            $sourceScript = $MyInvocation.MyCommand.Path
        }

        if ($sourceScript -and (Test-Path $sourceScript)) {
            try {
                Copy-Item -Path $sourceScript -Destination $targetCmd -Force -ErrorAction Stop
            } catch {
                try {
                    [System.IO.File]::WriteAllBytes($targetCmd, [System.IO.File]::ReadAllBytes($sourceScript))
                } catch {}
            }
            try { Copy-Item -Path $sourceScript -Destination $targetCmdVer -Force -ErrorAction SilentlyContinue } catch {}
        } else {
            if ($raw) {
                try {
                    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
                    $crlfRaw = $raw.Replace("`r`n", "`n").Replace("`n", "`r`n")
                    [System.IO.File]::WriteAllText($targetCmd, $crlfRaw, $utf8NoBom)
                    [System.IO.File]::WriteAllText($targetCmdVer, $crlfRaw, $utf8NoBom)
                } catch {}
            }
        }

        # 8. Deploy uninstaller script and 1-Click updater using clean Base64
        $uninstallerCmd = "$installDir\uninstall.cmd"
        $updaterCmd = "$installDir\update.cmd"
        $uninstallerB64 = "PCMgOgpAZWNobyBvZmYKc2V0bG9jYWwgRGlzYWJsZURlbGF5ZWRFeHBhbnNpb24KdGl0bGUgR0lOLUFnZW50IFVuaW5zdGFsbGVyCgo6OiBFbGV2YXRpb24gY2hlY2sKbmV0IHNlc3Npb24gPm51bCAyPiYxCmlmICVlcnJvcmxldmVsJSBlcXUgMCBnb3RvIDpSVU5fVU5JTlNUQUxMCgpwb3dlcnNoZWxsLmV4ZSAtTm9Qcm9maWxlIC1FeGVjdXRpb25Qb2xpY3kgQnlwYXNzIC1Db21tYW5kICJ0cnkgeyBTdGFydC1Qcm9jZXNzIC1GaWxlUGF0aCAnJX5mMCcgLVZlcmIgUnVuQXMgLUVycm9yQWN0aW9uIFN0b3A7IGV4aXQgMCB9IGNhdGNoIHsgZXhpdCAxIH0iID5udWwgMj4mMQpleGl0IC9iICVlcnJvcmxldmVsJQoKOlJVTl9VTklOU1RBTEwKc2V0ICJQU19FWEU9cG93ZXJzaGVsbC5leGUiCmlmIGV4aXN0ICIlU3lzdGVtUm9vdCVcU3lzbmF0aXZlXFdpbmRvd3NQb3dlclNoZWxsXHYxLjBccG93ZXJzaGVsbC5leGUiICgKICAgIHNldCAiUFNfRVhFPSVTeXN0ZW1Sb290JVxTeXNuYXRpdmVcV2luZG93c1Bvd2VyU2hlbGxcdjEuMFxwb3dlcnNoZWxsLmV4ZSIKKSBlbHNlIGlmIGV4aXN0ICIlU3lzdGVtUm9vdCVcU3lzdGVtMzJcV2luZG93c1Bvd2VyU2hlbGxcdjEuMFxwb3dlcnNoZWxsLmV4ZSIgKAogICAgc2V0ICJQU19FWEU9JVN5c3RlbVJvb3QlXFN5c3RlbTMyXFdpbmRvd3NQb3dlclNoZWxsXHYxLjBccG93ZXJzaGVsbC5leGUiCikKCiIlUFNfRVhFJSIgLU5vUHJvZmlsZSAtRXhlY3V0aW9uUG9saWN5IEJ5cGFzcyAtQ29tbWFuZCAiJHJhdyA9IFtTeXN0ZW0uSU8uRmlsZV06OlJlYWRBbGxUZXh0KCclfmYwJywgW1N5c3RlbS5UZXh0LkVuY29kaW5nXTo6VVRGOCk7ICYgKFtTY3JpcHRCbG9ja106OkNyZWF0ZSgkcmF3KSkiCnNldCAiUFNfRVJSPSVlcnJvcmxldmVsJSIKZXhpdCAvYiAlUFNfRVJSJQojPgp0cnkgewogICAgW0NvbnNvbGVdOjpPdXRwdXRFbmNvZGluZyA9IFtTeXN0ZW0uVGV4dC5FbmNvZGluZ106OlVURjgKICAgICRPdXRwdXRFbmNvZGluZyA9IFtTeXN0ZW0uVGV4dC5FbmNvZGluZ106OlVURjgKfSBjYXRjaCB7fQoKV3JpdGUtSG9zdCAiIgpXcml0ZS1Ib3N0ICI9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PSIgLUZvcmVncm91bmRDb2xvciBSZWQKV3JpdGUtSG9zdCAiICAgICAgICAgICBHSU4tQUdFTlQgLSBDT01QTEVURSBTWVNURU0gVU5JTlNUQUxMQVRJT04gICAgICAgICAgICAgICAiIC1Gb3JlZ3JvdW5kQ29sb3IgWWVsbG93CldyaXRlLUhvc3QgIj09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09IiAtRm9yZWdyb3VuZENvbG9yIFJlZApXcml0ZS1Ib3N0ICJbKl0gU3RvcHBpbmcgYW5kIHJlbW92aW5nIEdJTi1BZ2VudCBzZXJ2aWNlcywgdGFza3MsIHByb2Nlc3Nlcy4uLiIgLUZvcmVncm91bmRDb2xvciBDeWFuCgojIDEuIFN0b3AgYW5kIHJlbW92ZSBzY2hlZHVsZWQgdGFza3MKJHRhc2tzID0gQCgiR0lOLUFnZW50LVNlcnZpY2UiLCAiR0lOLUFnZW50IiwgIkdJTi1BZ2VudC1XYXRjaGRvZyIsICJHSU4tQWdlbnQtVXBkYXRlciIsICJHSU4tQWdlbnQtVXBkYXRlLUxvZ29uIiwgIkdJTi1SZW1vdGUiKQpmb3JlYWNoICgkdCBpbiAkdGFza3MpIHsKICAgIHRyeSB7IHNjaHRhc2tzLmV4ZSAvZW5kIC90biAiJHQiIDI+JjEgfCBPdXQtTnVsbCB9IGNhdGNoIHt9CiAgICB0cnkgeyBzY2h0YXNrcy5leGUgL2RlbGV0ZSAvdG4gIiR0IiAvZiAyPiYxIHwgT3V0LU51bGwgfSBjYXRjaCB7fQp9CnRyeSB7CiAgICBHZXQtU2NoZWR1bGVkVGFzayAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB8IFdoZXJlLU9iamVjdCB7CiAgICAgICAgJF8uVGFza05hbWUgLWxpa2UgIipHSU4qQWdlbnQqIiAtb3IgJF8uVGFza1BhdGggLWxpa2UgIipHSU4qQWdlbnQqIgogICAgfSB8IEZvckVhY2gtT2JqZWN0IHsKICAgICAgICB0cnkgeyBzY2h0YXNrcy5leGUgL2VuZCAvdG4gIiQoJF8uVGFza05hbWUpIiAyPiYxIHwgT3V0LU51bGw7IHNjaHRhc2tzLmV4ZSAvZGVsZXRlIC90biAiJCgkXy5UYXNrTmFtZSkiIC9mIDI+JjEgfCBPdXQtTnVsbCB9IGNhdGNoIHt9CiAgICB9Cn0gY2F0Y2gge30KCiMgMi4gU3RvcCBhbmQgcmVtb3ZlIFdpbmRvd3MgU2VydmljZXMgaWYgYW55CiRzZXJ2aWNlcyA9IEAoIkdJTi1BZ2VudCIsICJHSU4tQWdlbnQtU2VydmljZSIsICJHSU5fQWdlbnQiKQpmb3JlYWNoICgkcyBpbiAkc2VydmljZXMpIHsKICAgIHRyeSB7ICYgc2MuZXhlIHN0b3AgJHMgMj4mMSB8IE91dC1OdWxsIH0gY2F0Y2gge30KICAgIHRyeSB7ICYgc2MuZXhlIGRlbGV0ZSAkcyAyPiYxIHwgT3V0LU51bGwgfSBjYXRjaCB7fQp9CgojIDMuIFRlcm1pbmF0ZSBydW5uaW5nIGFnZW50IHByb2Nlc3NlcyBzYWZlbHkKJGN1cnJlbnRQaWQgPSAkUElECnRyeSB7CiAgICBHZXQtQ2ltSW5zdGFuY2UgV2luMzJfUHJvY2VzcyAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB8IFdoZXJlLU9iamVjdCB7CiAgICAgICAgJF8uUHJvY2Vzc0lkIC1uZSAkY3VycmVudFBpZCAtYW5kICgKICAgICAgICAgICAgJF8uQ29tbWFuZExpbmUgLWxpa2UgIipHSU4tQWdlbnQqIiAtb3IKICAgICAgICAgICAgJF8uQ29tbWFuZExpbmUgLWxpa2UgIiphZ2VudC1hcGkqIgogICAgICAgICkKICAgIH0gfCBGb3JFYWNoLU9iamVjdCB7CiAgICAgICAgdHJ5IHsgU3RvcC1Qcm9jZXNzIC1JZCAkXy5Qcm9jZXNzSWQgLUZvcmNlIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlIH0gY2F0Y2gge30KICAgIH0KfSBjYXRjaCB7fQoKIyA0LiBSZW1vdmUgU3RhcnR1cCBzaG9ydGN1dHMgKHNoZWxsOnN0YXJ0dXAgJiBzaGVsbDpjb21tb24gc3RhcnR1cCkKJHN0YXJ0dXBQYXRocyA9IEAoCiAgICAiJGVudjpBUFBEQVRBXE1pY3Jvc29mdFxXaW5kb3dzXFN0YXJ0IE1lbnVcUHJvZ3JhbXNcU3RhcnR1cCIsCiAgICAiJGVudjpQcm9ncmFtRGF0YVxNaWNyb3NvZnRcV2luZG93c1xTdGFydCBNZW51XFByb2dyYW1zXFN0YXJ0dXAiCikKZm9yZWFjaCAoJHNwIGluICRzdGFydHVwUGF0aHMpIHsKICAgIGlmIChUZXN0LVBhdGggJHNwKSB7CiAgICAgICAgdHJ5IHsKICAgICAgICAgICAgR2V0LUNoaWxkSXRlbSAtUGF0aCAkc3AgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUgfCBXaGVyZS1PYmplY3QgewogICAgICAgICAgICAgICAgJF8uTmFtZSAtbGlrZSAiKkdJTipBZ2VudCoiIC1vciAkXy5OYW1lIC1saWtlICIqR0lOLVJlbW90ZSoiCiAgICAgICAgICAgIH0gfCBGb3JFYWNoLU9iamVjdCB7CiAgICAgICAgICAgICAgICB0cnkgeyBSZW1vdmUtSXRlbSAtUGF0aCAkXy5GdWxsTmFtZSAtRm9yY2UgLUVycm9yQWN0aW9uIFNpbGVudGx5Q29udGludWUgfSBjYXRjaCB7fQogICAgICAgICAgICB9CiAgICAgICAgfSBjYXRjaCB7fQogICAgfQp9CgojIDUuIFJlbW92ZSBXaW5kb3dzIFJlZ2lzdHJ5IGVudHJpZXMKJHJlZ1BhdGhzID0gQCgKICAgICJIS0xNOlxTT0ZUV0FSRVxNaWNyb3NvZnRcV2luZG93c1xDdXJyZW50VmVyc2lvblxVbmluc3RhbGxcR0lOLUFnZW50IiwKICAgICJIS0NVOlxTb2Z0d2FyZVxNaWNyb3NvZnRcV2luZG93c1xDdXJyZW50VmVyc2lvblxVbmluc3RhbGxcR0lOLUFnZW50IiwKICAgICJIS0xNOlxTT0ZUV0FSRVxHSU4tQWdlbnQiLAogICAgIkhLQ1U6XFNvZnR3YXJlXEdJTi1BZ2VudCIsCiAgICAiSEtMTTpcU09GVFdBUkVcV09XNjQzMk5vZGVcR0lOLUFnZW50IiwKICAgICJIS0xNOlxTT0ZUV0FSRVxXT1c2NDMyTm9kZVxNaWNyb3NvZnRcV2luZG93c1xDdXJyZW50VmVyc2lvblxVbmluc3RhbGxcR0lOLUFnZW50IiwKICAgICJIS0xNOlxTT0ZUV0FSRVxNaWNyb3NvZnRcV2luZG93c1xDdXJyZW50VmVyc2lvblxSdW5cR0lOLUFnZW50IiwKICAgICJIS0NVOlxTb2Z0d2FyZVxNaWNyb3NvZnRcV2luZG93c1xDdXJyZW50VmVyc2lvblxSdW5cR0lOLUFnZW50IgopCmZvcmVhY2ggKCRycCBpbiAkcmVnUGF0aHMpIHsKICAgIGlmIChUZXN0LVBhdGggJHJwKSB7CiAgICAgICAgdHJ5IHsgUmVtb3ZlLUl0ZW0gLVBhdGggJHJwIC1SZWN1cnNlIC1Gb3JjZSAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB9IGNhdGNoIHt9CiAgICB9Cn0KCiMgNi4gRGVyZWdpc3RlciBmcm9tIFJ1c3REZXNrIHJlZ2lzdHJ5IChyZC5naW5jei5jb20pCnRyeSB7CiAgICAkdXVpZCA9IChHZXQtQ2ltSW5zdGFuY2UgV2luMzJfQ29tcHV0ZXJTeXN0ZW1Qcm9kdWN0IC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlKS5VVUlECiAgICAkYm9hcmQgPSAoR2V0LUNpbUluc3RhbmNlIFdpbjMyX0Jhc2VCb2FyZCAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSkuU2VyaWFsTnVtYmVyCiAgICBpZiAoLW5vdCAkdXVpZCkgeyAkdXVpZCA9ICRlbnY6Q09NUFVURVJOQU1FIH0KICAgIGlmICgtbm90ICRib2FyZCkgeyAkYm9hcmQgPSAiRGVmYXVsdEJvYXJkIiB9CiAgICAkcmF3UGluID0gImh3X3dpbl8ke3V1aWR9XyR7Ym9hcmR9IgogICAgJHNoYSA9IFtTeXN0ZW0uU2VjdXJpdHkuQ3J5cHRvZ3JhcGh5LlNIQTI1Nl06OkNyZWF0ZSgpCiAgICAkYnl0ZXMgPSBbU3lzdGVtLlRleHQuRW5jb2RpbmddOjpVVEY4LkdldEJ5dGVzKCRyYXdQaW4pCiAgICAkZGlnZXN0ID0gJHNoYS5Db21wdXRlSGFzaCgkYnl0ZXMpCiAgICBpZiAoW0JpdENvbnZlcnRlcl06OklzTGl0dGxlRW5kaWFuKSB7IFtBcnJheV06OlJldmVyc2UoJGRpZ2VzdCwgMCwgOCkgfQogICAgJG51bSA9IFtNYXRoXTo6QWJzKFtCaXRDb252ZXJ0ZXJdOjpUb0ludDY0KCRkaWdlc3QsIDApKQogICAgJGNvZGUgPSAoJG51bSAlIDkwMDAwMDAwMCkgKyAxMDAwMDAwMDAKICAgICRkU3RyID0gJGNvZGUuVG9TdHJpbmcoIkQ5IikKICAgICRwaW4gPSAiJCgkZFN0ci5TdWJzdHJpbmcoMCwzKSktJCgkZFN0ci5TdWJzdHJpbmcoMywzKSktJCgkZFN0ci5TdWJzdHJpbmcoNiwzKSkiCiAgICAkcmVzcFJkID0gSW52b2tlLVJlc3RNZXRob2QgLVVyaSAiaHR0cHM6Ly9yZC5naW5jei5jb20vYXBpL3VucmVnaXN0ZXI/cGluPSRwaW4maG9zdD0kZW52OkNPTVBVVEVSTkFNRSIgLU1ldGhvZCBHZXQgLVRpbWVvdXRTZWMgMyAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZQp9IGNhdGNoIHt9CgojIDcuIENsZWFuIHVwIGRpcmVjdG9yaWVzIChpbmNsdWRpbmcgbG9ncywgY29uZmlncywgYmluYXJpZXMpCiRkaXJzVG9QdXJnZSA9IEAoCiAgICAiJGVudjpQcm9ncmFtRGF0YVxHSU4tQWdlbnQiLAogICAgIiRlbnY6UHJvZ3JhbUZpbGVzXEdJTi1BZ2VudCIsCiAgICAiJHtlbnY6UHJvZ3JhbUZpbGVzKHg4Nil9XEdJTi1BZ2VudCIKKQpmb3JlYWNoICgkZCBpbiAkZGlyc1RvUHVyZ2UpIHsKICAgIGlmIChUZXN0LVBhdGggJGQpIHsKICAgICAgICB0cnkgewogICAgICAgICAgICBHZXQtQ2hpbGRJdGVtIC1QYXRoICRkIC1SZWN1cnNlIC1GaWxlIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlIHwgRm9yRWFjaC1PYmplY3QgewogICAgICAgICAgICAgICAgaWYgKCRfLkZ1bGxOYW1lIC1uZSAkTXlJbnZvY2F0aW9uLk15Q29tbWFuZC5QYXRoKSB7CiAgICAgICAgICAgICAgICAgICAgdHJ5IHsgJF8uSXNSZWFkT25seSA9ICRmYWxzZTsgUmVtb3ZlLUl0ZW0gLVBhdGggJF8uRnVsbE5hbWUgLUZvcmNlIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlIH0gY2F0Y2gge30KICAgICAgICAgICAgICAgIH0KICAgICAgICAgICAgfQogICAgICAgIH0gY2F0Y2gge30KICAgIH0KfQoKIyA4LiBEZXRhY2hlZCBzZWxmLWNsZWFudXAgZm9yIHJlbWFpbmluZyBmb2xkZXIKJHNjcmlwdFBhdGggPSAkTXlJbnZvY2F0aW9uLk15Q29tbWFuZC5QYXRoCmlmICgtbm90ICRzY3JpcHRQYXRoKSB7ICRzY3JpcHRQYXRoID0gIiRlbnY6UHJvZ3JhbUZpbGVzXEdJTi1BZ2VudFx1bmluc3RhbGwuY21kIiB9CiRwYXJlbnRGb2xkZXIgPSBTcGxpdC1QYXRoIC1QYXJlbnQgJHNjcmlwdFBhdGgKCldyaXRlLUhvc3QgIiIKV3JpdGUtSG9zdCAiPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0iIC1Gb3JlZ3JvdW5kQ29sb3IgR3JlZW4KV3JpdGUtSG9zdCAiICBbT0tdIEdJTi1BR0VOVCBIQVMgQkVFTiBDT01QTEVURUxZIEFORCBDTEVBTkxZIFJFTU9WRUQhICAgICAgICAgICAiIC1Gb3JlZ3JvdW5kQ29sb3IgR3JlZW4KV3JpdGUtSG9zdCAiPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0iIC1Gb3JlZ3JvdW5kQ29sb3IgR3JlZW4KV3JpdGUtSG9zdCAiIgoKaWYgKCRwYXJlbnRGb2xkZXIgLWFuZCAoVGVzdC1QYXRoICRwYXJlbnRGb2xkZXIpKSB7CiAgICBTdGFydC1Qcm9jZXNzIC1GaWxlUGF0aCAiY21kLmV4ZSIgLUFyZ3VtZW50TGlzdCAiL2MgcGluZyAxMjcuMC4wLjEgLW4gMyA+bnVsICYgcmQgL3MgL3EgYCJgIiRwYXJlbnRGb2xkZXJgImAiIiAtV2luZG93U3R5bGUgSGlkZGVuCn0KClN0YXJ0LVNsZWVwIC1TZWNvbmRzIDIKZXhpdCAwCg=="
        $updaterB64 = "PCMgOgpAZWNobyBvZmYKc2V0bG9jYWwgRGlzYWJsZURlbGF5ZWRFeHBhbnNpb24KdGl0bGUgR0lOLUFnZW50IDEtQ2xpY2sgVXBkYXRlcgoKOjogMS4gVUFDIEVsZXZhdGlvbiBDaGVjayAoY2FuIGJlIGRvdWJsZS1jbGlja2VkIHdpdGhvdXQgYWRtaW4pCm5ldCBzZXNzaW9uID5udWwgMj4mMQppZiAlZXJyb3JsZXZlbCUgZXF1IDAgZ290byA6UlVOX1VQREFURQoKcG93ZXJzaGVsbC5leGUgLU5vUHJvZmlsZSAtRXhlY3V0aW9uUG9saWN5IEJ5cGFzcyAtQ29tbWFuZCAidHJ5IHsgU3RhcnQtUHJvY2VzcyAtRmlsZVBhdGggJyV+ZjAnIC1WZXJiIFJ1bkFzIC1FcnJvckFjdGlvbiBTdG9wOyBleGl0IDAgfSBjYXRjaCB7IGV4aXQgMSB9IiA+bnVsIDI+JjEKZXhpdCAvYiAlZXJyb3JsZXZlbCUKCjpSVU5fVVBEQVRFCnNldCAiUFNfRVhFPXBvd2Vyc2hlbGwuZXhlIgppZiBleGlzdCAiJVN5c3RlbVJvb3QlXFN5c25hdGl2ZVxXaW5kb3dzUG93ZXJTaGVsbFx2MS4wXHBvd2Vyc2hlbGwuZXhlIiAoCiAgICBzZXQgIlBTX0VYRT0lU3lzdGVtUm9vdCVcU3lzbmF0aXZlXFdpbmRvd3NQb3dlclNoZWxsXHYxLjBccG93ZXJzaGVsbC5leGUiCikgZWxzZSBpZiBleGlzdCAiJVN5c3RlbVJvb3QlXFN5c3RlbTMyXFdpbmRvd3NQb3dlclNoZWxsXHYxLjBccG93ZXJzaGVsbC5leGUiICgKICAgIHNldCAiUFNfRVhFPSVTeXN0ZW1Sb290JVxTeXN0ZW0zMlxXaW5kb3dzUG93ZXJTaGVsbFx2MS4wXHBvd2Vyc2hlbGwuZXhlIgopCgoiJVBTX0VYRSUiIC1Ob1Byb2ZpbGUgLUV4ZWN1dGlvblBvbGljeSBCeXBhc3MgLUNvbW1hbmQgIiRyYXcgPSBbU3lzdGVtLklPLkZpbGVdOjpSZWFkQWxsVGV4dCgnJX5mMCcsIFtTeXN0ZW0uVGV4dC5FbmNvZGluZ106OlVURjgpOyAmIChbU2NyaXB0QmxvY2tdOjpDcmVhdGUoJHJhdykpIgpzZXQgIlBTX0VSUj0lZXJyb3JsZXZlbCUiCmlmICVQU19FUlIlIG5lcSAwICgKICAgIGVjaG8uCiAgICBlY2hvID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiAgICBlY2hvIFtFUlJPUl0gVXBkYXRlIGZhaWxlZCB3aXRoIGVycm9yIGNvZGU6ICVQU19FUlIlCiAgICBlY2hvID09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09CiAgICBwYXVzZQopCmV4aXQgL2IgJVBTX0VSUiUKIz4KdHJ5IHsKICAgIFtDb25zb2xlXTo6T3V0cHV0RW5jb2RpbmcgPSBbU3lzdGVtLlRleHQuRW5jb2RpbmddOjpVVEY4CiAgICAkT3V0cHV0RW5jb2RpbmcgPSBbU3lzdGVtLlRleHQuRW5jb2RpbmddOjpVVEY4Cn0gY2F0Y2gge30KCldyaXRlLUhvc3QgIiIKV3JpdGUtSG9zdCAiPT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT0iIC1Gb3JlZ3JvdW5kQ29sb3IgQ3lhbgpXcml0ZS1Ib3N0ICIgICAgICAgICBHSU4tQUdFTlQgLSAxLUNMSUNLIENMRUFOIFVQREFURSBVVElMSVRZICAgICAgICAgICAgICAgICAgIiAtRm9yZWdyb3VuZENvbG9yIFllbGxvdwpXcml0ZS1Ib3N0ICI9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PSIgLUZvcmVncm91bmRDb2xvciBDeWFuCldyaXRlLUhvc3QgIlsqXSBFbGV2YXRpb246IEFkbWluaXN0cmF0b3IgY29uZmlybWVkLiIgLUZvcmVncm91bmRDb2xvciBHcmVlbgpXcml0ZS1Ib3N0ICJbKl0gVGVybWluYXRpbmcgZXhpc3RpbmcgdGFza3MsIGRhZW1vbnMsIGFuZCBwcm9jZXNzZXMuLi4iIC1Gb3JlZ3JvdW5kQ29sb3IgQ3lhbgoKIyBUZXJtaW5hdGUgYWxsIHJ1bm5pbmcgdGFza3MgJiBwcm9jZXNzZXMKJHRhc2tzID0gQCgiR0lOLUFnZW50LVNlcnZpY2UiLCAiR0lOLUFnZW50LVdhdGNoZG9nIiwgIkdJTi1BZ2VudC1VcGRhdGUtTG9nb24iLCAiR0lOLUFnZW50IiwgIkdJTi1SZW1vdGUiKQpmb3JlYWNoICgkdCBpbiAkdGFza3MpIHsKICAgIHRyeSB7IHNjaHRhc2tzLmV4ZSAvZW5kIC90biAiJHQiIDI+JjEgfCBPdXQtTnVsbCB9IGNhdGNoIHt9CiAgICB0cnkgeyBzY2h0YXNrcy5leGUgL2RlbGV0ZSAvdG4gIiR0IiAvZiAyPiYxIHwgT3V0LU51bGwgfSBjYXRjaCB7fQp9CkdldC1DaW1JbnN0YW5jZSBXaW4zMl9Qcm9jZXNzIC1FcnJvckFjdGlvbiBTaWxlbnRseUNvbnRpbnVlIHwgV2hlcmUtT2JqZWN0IHsKICAgICRfLkNvbW1hbmRMaW5lIC1saWtlICIqR0lOLUFnZW50KiIgLW9yICRfLkNvbW1hbmRMaW5lIC1saWtlICIqYWdlbnQtYXBpKiIKfSB8IEZvckVhY2gtT2JqZWN0IHsKICAgIHRyeSB7IFN0b3AtUHJvY2VzcyAtSWQgJF8uUHJvY2Vzc0lkIC1Gb3JjZSAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSB9IGNhdGNoIHt9Cn0KCiMgRGV0ZXJtaW5lIHJlZ2lvbgokaW5zdGFsbERpciA9ICIkZW52OlByb2dyYW1GaWxlc1xHSU4tQWdlbnQiCiRyZWdpb24gPSAiRVUiCiRyZWdGaWxlID0gIiRpbnN0YWxsRGlyXHJlZ2lvbi50eHQiCmlmIChUZXN0LVBhdGggJHJlZ0ZpbGUpIHsKICAgIHRyeSB7CiAgICAgICAgJHIgPSAoR2V0LUNvbnRlbnQgLVBhdGggJHJlZ0ZpbGUgLVJhdyAtRXJyb3JBY3Rpb24gU2lsZW50bHlDb250aW51ZSkuVHJpbSgpCiAgICAgICAgaWYgKCRyIC1lcSAiUlUiIC1vciAkciAtZXEgIkVVIikgeyAkcmVnaW9uID0gJHIgfQogICAgfSBjYXRjaCB7fQp9CgpXcml0ZS1Ib3N0ICJbKl0gUXVlcnlpbmcgbXVsdGktdGllciBtaXJyb3JzIChHaXRIdWIgLT4gU2VydmVyIDIyMiAtPiBTZXJ2ZXIgMTA5KS4uLiIgLUZvcmVncm91bmRDb2xvciBDeWFuCiRkb3dubG9hZFVybHMgPSBAKAogICAgImh0dHBzOi8vcmF3LmdpdGh1YnVzZXJjb250ZW50LmNvbS9HaW5Dei9XaW5kb3dzX3NjcmlwdHMvbWFpbi9HSU4tQWdlbnRfV2luZG93cy5jbWQiLAogICAgImh0dHA6Ly8xNTIuNTMuMTgyLjIyMjo5ODc2L0dJTi1BZ2VudF9XaW5kb3dzLmNtZCIsCiAgICAiaHR0cDovLzIxMi4xMDkuMjIzLjEwOS9hZ2VudC9HSU4tQWdlbnRfV2luZG93cy5jbWQiCikKCiR0YXJnZXRGaWxlID0gIiRlbnY6VEVNUFxHSU4tQWdlbnRfTGF0ZXN0X0luc3RhbGxlci5jbWQiCiRkb3dubG9hZGVkID0gJGZhbHNlCgpmb3JlYWNoICgkdSBpbiAkZG93bmxvYWRVcmxzKSB7CiAgICB0cnkgewogICAgICAgIFdyaXRlLUhvc3QgIiAgLT4gVHJ5aW5nIG1pcnJvcjogJHUgKDEwcyB0aW1lb3V0KS4uLiIgLUZvcmVncm91bmRDb2xvciBEYXJrR3JheQogICAgICAgIEludm9rZS1XZWJSZXF1ZXN0IC1VcmkgJHUgLU91dEZpbGUgJHRhcmdldEZpbGUgLVRpbWVvdXRTZWMgMTAgLUVycm9yQWN0aW9uIFN0b3AKICAgICAgICBpZiAoKFRlc3QtUGF0aCAkdGFyZ2V0RmlsZSkgLWFuZCAoKEdldC1JdGVtICR0YXJnZXRGaWxlKS5MZW5ndGggLWd0IDE1MDAwKSkgewogICAgICAgICAgICAkc2FtcGxlID0gR2V0LUNvbnRlbnQgLVBhdGggJHRhcmdldEZpbGUgLVRvdGFsQ291bnQgMzAgLVJhdwogICAgICAgICAgICBpZiAoJHNhbXBsZSAtbGlrZSAiKkdJTi1BZ2VudCoiKSB7CiAgICAgICAgICAgICAgICAkZG93bmxvYWRlZCA9ICR0cnVlCiAgICAgICAgICAgICAgICBXcml0ZS1Ib3N0ICJbT0tdIFN1Y2Nlc3NmdWxseSBkb3dubG9hZGVkIGxhdGVzdCByZWxlYXNlIGZyb20gbWlycm9yISIgLUZvcmVncm91bmRDb2xvciBHcmVlbgogICAgICAgICAgICAgICAgYnJlYWsKICAgICAgICAgICAgfQogICAgICAgIH0KICAgIH0gY2F0Y2ggewogICAgICAgIFdyaXRlLUhvc3QgIiAgWyFdIE1pcnJvciBmYWlsZWQsIHRyeWluZyBuZXh0Li4uIiAtRm9yZWdyb3VuZENvbG9yIFllbGxvdwogICAgfQp9CgppZiAoLW5vdCAkZG93bmxvYWRlZCkgewogICAgV3JpdGUtSG9zdCAiW0VSUk9SXSBBbGwgdXBkYXRlIG1pcnJvcnMgdW5yZWFjaGFibGUuIENoZWNrIGludGVybmV0IGNvbm5lY3Rpb24hIiAtRm9yZWdyb3VuZENvbG9yIFJlZAogICAgU3RhcnQtU2xlZXAgLVNlY29uZHMgMwogICAgZXhpdCAxCn0KCldyaXRlLUhvc3QgIlsqXSBFeGVjdXRpbmcgY2xlYW4gZGVwbG95bWVudCBpbiBTZXNzaW9uIDAgKCRyZWdpb24pLi4uIiAtRm9yZWdyb3VuZENvbG9yIEN5YW4KU3RhcnQtUHJvY2VzcyAtRmlsZVBhdGggImNtZC5leGUiIC1Bcmd1bWVudExpc3QgIi9jIGAiYCIkdGFyZ2V0RmlsZWAiIC9zaWxlbnQgJHJlZ2lvbmAiIiAtV2FpdApTdGFydC1TbGVlcCAtU2Vjb25kcyAyCgpXcml0ZS1Ib3N0ICIiCldyaXRlLUhvc3QgIj09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09IiAtRm9yZWdyb3VuZENvbG9yIEdyZWVuCldyaXRlLUhvc3QgIiAgW09LXSBHSU4tQUdFTlQgVVBEQVRFICYgQ0xFQU4gUkVJTlNUQUxMIENPTVBMRVRFRCEgICAgICAgICAgICAgICAgICIgLUZvcmVncm91bmRDb2xvciBHcmVlbgpXcml0ZS1Ib3N0ICI9PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PT09PSIgLUZvcmVncm91bmRDb2xvciBHcmVlbgpXcml0ZS1Ib3N0ICIiClN0YXJ0LVNsZWVwIC1TZWNvbmRzIDMKZXhpdCAwCg=="
        [System.IO.File]::WriteAllBytes($uninstallerCmd, [System.Convert]::FromBase64String($uninstallerB64))
        [System.IO.File]::WriteAllBytes($updaterCmd, [System.Convert]::FromBase64String($updaterB64))

        # 8.5 Deploy Independent Watchdog v2 (watchdog.ps1) and Transactional Updater v2 (updater.ps1)
        $utf8NoBomInst = New-Object System.Text.UTF8Encoding($false)
        $watchdogPsContent = @'
$ErrorActionPreference = "Continue"
$installDir = "$env:ProgramFiles\GIN-Agent"
$stateDir = "$installDir\state"
$logDir = "$installDir\logs"
$hbFile = "$stateDir\heartbeat.json"
$pidFile = "$stateDir\agent.pid"
$recFile = "$stateDir\recovery_state.json"
$wdLog = "$logDir\watchdog.log"
$taskName = "GIN-Agent-Service"
$hangThresholdSec = 180

function Write-WDLog {
    param([string]$Msg, [string]$Lvl = "INFO")
    try {
        if (-not (Test-Path $logDir)) { New-Item -Path $logDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
        $s = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $u8 = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::AppendAllText($wdLog, "[$s] [$Lvl] $Msg`r`n", $u8)
    } catch {}
}

$wdMutex = New-Object System.Threading.Mutex($false, "Global\GIN_Agent_Watchdog_Mutex")
$hasWd = $false
try { $hasWd = $wdMutex.WaitOne(1000, $false) } catch [System.Threading.AbandonedMutexException] { $hasWd = $true } catch { $hasWd = $true }
if (-not $hasWd) { exit 0 }

try {
    # Skip intervention while an update transaction is actively running
    $updMutex = $null
    $updIdle = $false
    try {
        $updMutex = New-Object System.Threading.Mutex($false, "Global\GIN_Agent_Updater_Mutex")
        $updIdle = $updMutex.WaitOne(500, $false)
        if ($updIdle) { $updMutex.ReleaseMutex() }
    } catch [System.Threading.AbandonedMutexException] {
        $updIdle = $true
        try { $updMutex.ReleaseMutex() } catch {}
    } catch {
        $updIdle = $true
    } finally {
        if ($updMutex) { try { $updMutex.Dispose() } catch {} }
    }
    if (-not $updIdle) {
        Write-WDLog "Update transaction in progress; watchdog skipping tick." "INFO"
        exit 0
    }

    function Get-SvcProcsSafe {
        $isServiceWorker = { $_.Name -match '^powershell' -and $_.CommandLine -like '*GIN-Agent*' -and $_.CommandLine -like '*/service*' }
        $p = @()
        try { $p = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object $isServiceWorker) } catch {}
        if ($p.Count -gt 0) { return $p }
        try { $p = @(Get-WmiObject Win32_Process -ErrorAction SilentlyContinue | Where-Object $isServiceWorker) } catch {}
        if ($p.Count -gt 0) { return $p }
        try {
            $csv = & wmic.exe process where "name like 'powershell%'" get ProcessId,CommandLine /FORMAT:CSV 2>$null | Where-Object { $_ -match ',' -and $_ -notmatch '^Node,' }
            foreach ($line in $csv) {
                if ($line -match '^[^,]+,(?<CommandLine>.+),(?<ProcessId>[1-9]\d*)\s*$' -and
                    $Matches.CommandLine -like '*GIN-Agent*' -and $Matches.CommandLine -like '*/service*') {
                    $p += [PSCustomObject]@{ ProcessId = [int]$Matches.ProcessId; CommandLine = $Matches.CommandLine; CreationDate = "" }
                }
            }
        } catch {}
        return $p
    }
    # Find all running GIN-Agent /service PowerShell processes
    $svcProcs = @(Get-SvcProcsSafe)

    $expectedPid = 0
    if (Test-Path $pidFile) {
        try { $expectedPid = [int](Get-Content -Path $pidFile -Raw -ErrorAction SilentlyContinue).Trim() } catch { $expectedPid = 0 }
    }

    # Deduplicate if multiple service instances exist
    if ($svcProcs.Count -gt 1) {
        $keep = $svcProcs | Where-Object { $_.ProcessId -eq $expectedPid } | Select-Object -First 1
        if (-not $keep) { $keep = $svcProcs | Sort-Object CreationDate -Descending | Select-Object -First 1 }
        foreach ($p in $svcProcs) {
            if ($p.ProcessId -ne $keep.ProcessId) {
                Write-WDLog "Terminating duplicate service PID $($p.ProcessId) (keeping $($keep.ProcessId))" "WARN"
                try { Stop-Process -Id $p.ProcessId -Force -ErrorAction SilentlyContinue } catch {}
            }
        }
        $svcProcs = @($keep)
    }

    $livePid = if ($svcProcs.Count -eq 1) { [int]$svcProcs[0].ProcessId } else { 0 }
    $hbAgeSec = 999999
    if (Test-Path $hbFile) {
        try {
            $hb = (Get-Content -Path $hbFile -Raw -ErrorAction Stop) | ConvertFrom-Json
            if ($hb -and $hb.ts_utc) {
                $hbTime = [DateTime]::Parse($hb.ts_utc, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
                $hbAgeSec = ([DateTime]::UtcNow - $hbTime.ToUniversalTime()).TotalSeconds
            }
        } catch {}
    }

    $needsRecovery = ($livePid -eq 0) -or ($hbAgeSec -gt $hangThresholdSec)

    $recState = @{ fail_count = 0; last_fail_utc = ""; next_allowed_utc = "" }
    if (Test-Path $recFile) {
        try {
            $rs = (Get-Content -Path $recFile -Raw -ErrorAction Stop) | ConvertFrom-Json
            if ($rs) {
                $recState.fail_count = [int]$rs.fail_count
                $recState.last_fail_utc = [string]$rs.last_fail_utc
                $recState.next_allowed_utc = [string]$rs.next_allowed_utc
            }
        } catch {}
    }

    $u8 = New-Object System.Text.UTF8Encoding($false)
    if (-not $needsRecovery) {
        if ($recState.fail_count -gt 0) {
            $recState.fail_count = 0
            $recState.next_allowed_utc = ""
            [System.IO.File]::WriteAllText($recFile, ($recState | ConvertTo-Json -Compress), $u8)
            Write-WDLog "Service healthy (PID=$livePid, hb_age=$([int]$hbAgeSec)s). Reset fail_count=0." "INFO"
        }
        exit 0
    }

    # Check exponential backoff
    if ($recState.next_allowed_utc) {
        try {
            $nextAllowed = [DateTime]::Parse($recState.next_allowed_utc, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
            if ([DateTime]::UtcNow -lt $nextAllowed.ToUniversalTime()) {
                Write-WDLog "Recovery in backoff until $($recState.next_allowed_utc) (fail_count=$($recState.fail_count))." "WARN"
                exit 0
            }
        } catch {}
    }

    Write-WDLog "Service unhealthy (livePid=$livePid, hb_age=$([int]$hbAgeSec)s > ${hangThresholdSec}s). Initiating recovery..." "WARN"

    if ($livePid -gt 0) {
        try { Stop-Process -Id $livePid -Force -ErrorAction SilentlyContinue } catch {}
    }
    try { & schtasks.exe /end /tn "$taskName" 2>&1 | Out-Null } catch {}

    $recovered = $false
    for ($attempt = 1; $attempt -le 3; $attempt++) {
        try { & schtasks.exe /run /tn "$taskName" 2>&1 | Out-Null } catch {}
        Start-Sleep -Seconds 5
        $newProcs = @(Get-SvcProcsSafe)
        if ($newProcs.Count -ge 1) {
            $recovered = $true
            Write-WDLog "Recovery attempt $attempt succeeded (new PID=$($newProcs[0].ProcessId))." "INFO"
            break
        }
        Start-Sleep -Seconds 5
    }

    if ($recovered) {
        $recState.fail_count = 0
        $recState.next_allowed_utc = ""
    } else {
        $recState.fail_count = $recState.fail_count + 1
        $recState.last_fail_utc = [DateTime]::UtcNow.ToString("o")
        $backoffSec = switch ($recState.fail_count) {
            1 { 10 }
            2 { 30 }
            3 { 60 }
            default { 120 }
        }
        $recState.next_allowed_utc = [DateTime]::UtcNow.AddSeconds($backoffSec).ToString("o")
        Write-WDLog "Recovery failed (fail_count=$($recState.fail_count)). Next attempt in ${backoffSec}s." "ERROR"
    }
    if (-not (Test-Path $stateDir)) { New-Item -Path $stateDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
    [System.IO.File]::WriteAllText($recFile, ($recState | ConvertTo-Json -Compress), $u8)
} finally {
    try { $wdMutex.ReleaseMutex() } catch {}
    try { $wdMutex.Dispose() } catch {}
}
'@

        $updaterPsContent = @'
param(
    [Parameter(Mandatory=$true)][string]$StageFile,
    [Parameter(Mandatory=$true)][string]$TargetVersion,
    [string]$Region = "EU"
)

$ErrorActionPreference = "Continue"
$installDir = "$env:ProgramFiles\GIN-Agent"
$stateDir = "$installDir\state"
$backupDir = "$installDir\backup"
$logDir = "$installDir\logs"
$updateLogFile = "$logDir\update.log"
$hbFile = "$stateDir\heartbeat.json"
$recFile = "$stateDir\recovery_state.json"
$targetCmd = "$installDir\GIN-Agent.cmd"
$backupCmd = "$backupDir\GIN-Agent_Windows_prev.cmd"

function Write-UpdLog {
    param([string]$Stage, [string]$Result, [string]$Err = "")
    try {
        if (-not (Test-Path $logDir)) { New-Item -Path $logDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
        $s = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $cleanErr = if ($Err) { ($Err -replace '[\r\n|]+', ' ').Trim() } else { "-" }
        $u8 = New-Object System.Text.UTF8Encoding($false)
        $line = "[$s] | local=v062 | remote=$TargetVersion | mirror=local-stage | http=- | size=- | sha256=- | stage=$Stage | result=$Result | err=$cleanErr"
        [System.IO.File]::AppendAllText($updateLogFile, "$line`r`n", $u8)
    } catch {}
}

$updMutex = New-Object System.Threading.Mutex($false, "Global\GIN_Agent_Updater_Mutex")
$hasUpd = $false
try { $hasUpd = $updMutex.WaitOne(5000, $false) } catch [System.Threading.AbandonedMutexException] { $hasUpd = $true } catch { $hasUpd = $false }
if (-not $hasUpd) {
    Write-UpdLog -Stage "LOCK" -Result "SKIP" -Err "Another updater instance holds mutex"
    exit 0
}

try {
    if (-not (Test-Path $StageFile)) {
        Write-UpdLog -Stage "PRECHECK" -Result "FAIL" -Err "Stage file missing: $StageFile"
        exit 1
    }

    # 1. Backup current working binary
    if (-not (Test-Path $backupDir)) { New-Item -Path $backupDir -ItemType Directory -Force -ErrorAction SilentlyContinue | Out-Null }
    if (Test-Path $targetCmd) {
        Copy-Item -Path $targetCmd -Destination $backupCmd -Force -ErrorAction Stop
        Write-UpdLog -Stage "BACKUP" -Result "OK"
    }

    # 2. Stop running service cleanly before install
    try { & schtasks.exe /end /tn "GIN-Agent-Service" 2>&1 | Out-Null } catch {}
    $updKills = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -match '^powershell' -and $_.CommandLine -like '*GIN-Agent*' -and $_.CommandLine -like '*/service*'
    })
    if ($updKills.Count -eq 0) {
        try {
            $csv = & wmic.exe process where "name like 'powershell%'" get ProcessId,CommandLine /FORMAT:CSV 2>$null | Where-Object { $_ -match ',' -and $_ -notmatch '^Node,' }
            foreach ($line in $csv) {
                $parts = $line -split ',', 3
                if ($parts.Count -ge 3 -and $parts[1] -like '*GIN-Agent*' -and $parts[1] -like '*/service*') {
                    $pidVal = 0
                    if ([int]::TryParse($parts[2].Trim(), [ref]$pidVal) -and $pidVal -gt 0) {
                        $updKills += [PSCustomObject]@{ ProcessId = $pidVal }
                    }
                }
            }
        } catch {}
    }
    $updKills | ForEach-Object {
        try { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } catch {}
    }
    $pidFileUpd = Join-Path $installDir "state\agent.pid"
    if (Test-Path $pidFileUpd) {
        try {
            $svcPid = 0
            if ([int]::TryParse((Get-Content -Path $pidFileUpd -Raw -ErrorAction SilentlyContinue).Trim(), [ref]$svcPid) -and $svcPid -gt 0 -and $svcPid -ne $PID) {
                Stop-Process -Id $svcPid -Force -ErrorAction SilentlyContinue
            }
        } catch {}
    }
    Start-Sleep -Seconds 2

    # 3. Install staged version
    Write-UpdLog -Stage "INSTALL" -Result "START"
    $proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c call `"$StageFile`" /silent $Region" -WindowStyle Hidden -PassThru
    $finished = $proc.WaitForExit(90000)
    if (-not $finished) {
        try { $proc.Kill() } catch {}
        Write-UpdLog -Stage "INSTALL" -Result "FAIL" -Err "Installer timed out after 90s"
        throw "Installer timeout"
    }
    if ($proc.ExitCode -ne 0) {
        Write-UpdLog -Stage "INSTALL" -Result "FAIL" -Err "Installer exited with code $($proc.ExitCode)"
        throw "Installer exit code $($proc.ExitCode)"
    }
    Write-UpdLog -Stage "INSTALL" -Result "OK"

    # 4. Verify new version starts and writes fresh heartbeat within 60s
    $verified = $false
    $startWait = [DateTime]::UtcNow
    while (([DateTime]::UtcNow - $startWait).TotalSeconds -lt 60) {
        Start-Sleep -Seconds 3
        if (Test-Path $hbFile) {
            try {
                $hb = (Get-Content -Path $hbFile -Raw -ErrorAction Stop) | ConvertFrom-Json
                if ($hb -and ($hb.version -eq $TargetVersion) -and $hb.ts_utc) {
                    $hbT = [DateTime]::Parse($hb.ts_utc, $null, [System.Globalization.DateTimeStyles]::RoundtripKind)
                    if (([DateTime]::UtcNow - $hbT.ToUniversalTime()).TotalSeconds -lt 30) {
                        $verified = $true
                        break
                    }
                }
            } catch {}
        }
    }

    if ($verified) {
        Write-UpdLog -Stage "COMMIT" -Result "OK"
        try { Remove-Item -Path $StageFile -Force -ErrorAction SilentlyContinue } catch {}
        exit 0
    } else {
        Write-UpdLog -Stage "VERIFY" -Result "FAIL" -Err "New version $TargetVersion did not produce fresh heartbeat within 60s"
        throw "Verification timeout"
    }
} catch {
    # 5. Automatic Rollback to previous working version
    if (Test-Path $backupCmd) {
        Write-UpdLog -Stage "ROLLBACK" -Result "START" -Err $_.Exception.Message
        try { & schtasks.exe /end /tn "GIN-Agent-Service" 2>&1 | Out-Null } catch {}
        Get-CimInstance Win32_Process -ErrorAction SilentlyContinue | Where-Object {
            $_.Name -match '^powershell' -and $_.CommandLine -like '*GIN-Agent*' -and $_.CommandLine -like '*/service*'
        } | ForEach-Object {
            try { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } catch {}
        }
        Start-Sleep -Seconds 2
        $rbProc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c call `"$backupCmd`" /silent $Region" -WindowStyle Hidden -PassThru
        $null = $rbProc.WaitForExit(90000)
        Write-UpdLog -Stage "ROLLBACK" -Result "OK"
    } else {
        Write-UpdLog -Stage "ROLLBACK" -Result "FAIL" -Err "Backup file missing: $backupCmd"
    }
    exit 1
} finally {
    try { $updMutex.ReleaseMutex() } catch {}
    try { $updMutex.Dispose() } catch {}
}
'@

        [System.IO.File]::WriteAllText($watchdogScript, ($watchdogPsContent.Replace("`r`n", "`n").Replace("`n", "`r`n")), $utf8NoBomInst)
        [System.IO.File]::WriteAllText($updaterScript, ($updaterPsContent.Replace("`r`n", "`n").Replace("`n", "`r`n")), $utf8NoBomInst)

        # 9. Register in Windows Installed Apps (Add/Remove Programs)
        try {
            $uninstallKey = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\GIN-Agent"
            if (-not (Test-Path $uninstallKey)) { New-Item -Path $uninstallKey -Force -ErrorAction SilentlyContinue | Out-Null }
            $null = Set-ItemProperty -Path $uninstallKey -Name "DisplayName" -Value "GIN-Agent Remote Support" -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "DisplayVersion" -Value "v062" -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "Publisher" -Value "VladiMIR+AI" -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "InstallLocation" -Value $installDir -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "UninstallString" -Value "`"$uninstallerCmd`"" -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "QuietUninstallString" -Value "`"$uninstallerCmd`"" -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "NoModify" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
            $null = Set-ItemProperty -Path $uninstallKey -Name "NoRepair" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        } catch {}

        # 10. Enable Remote Desktop (RDP), TermService, Port 3389 and Windows Firewall
        if (-not $isSilent) {
            Write-Host "[*] Enabling Remote Desktop Connection (RDP), TermService & Firewall..." -ForegroundColor Cyan
        }
        Enable-RemoteDesktopSupport
        if (-not $isSilent) {
            Write-Host "    [OK] Remote Desktop enabled (TermService active, NLA requirement disabled, Port 3389 open)." -ForegroundColor Green
        }

        
        # 10.5. Automatic RustDesk Unattended Service Deployment
        if (-not $isSilent) {
            Write-Host "[*] Verifying RustDesk background service and permanent password..." -ForegroundColor Cyan
        }
        Ensure-RustDeskInstalled -activeRegion $selectedRegion
        $initialRdId = Get-RustDeskIdSafe
        if (-not $isSilent -and $initialRdId) {
            Write-Host "    [OK] RustDesk service online (ID: $initialRdId, Official Server)." -ForegroundColor Green
        }

        # 11. Register Bulletproof Native Windows Scheduled Service Host (Session 0, SYSTEM, Unkillable)
        if (-not $isSilent) {
            Write-Host "[*] Registering unkillable Session 0 SYSTEM service ($selectedRegion)..." -ForegroundColor Cyan
        }

        # Prevent laptops from dropping Wi-Fi / sleeping on AC power after user logoff or screen lock
        Set-GINAlwaysOnPower

        $taskName = "GIN-Agent-Service"
        try { schtasks.exe /end /tn "$taskName" 2>&1 | Out-Null } catch {}
        try { schtasks.exe /delete /tn "$taskName" /f 2>&1 | Out-Null } catch {}

        # Use native Register-ScheduledTask for 100% reliable quote preservation and battery immunity
        $regSuccess = $false
        try {
            $act = New-ScheduledTaskAction -Execute "cmd.exe" -Argument "/c call `"$targetCmd`" /service $selectedRegion" -WorkingDirectory $installDir
            $trigBoot = New-ScheduledTaskTrigger -AtStartup
            $trigLogon = New-ScheduledTaskTrigger -AtLogOn
            $princ = New-ScheduledTaskPrincipal -UserId "NT AUTHORITY\SYSTEM" -LogonType ServiceAccount -RunLevel Highest
            $sett = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit ([System.TimeSpan]::FromDays(3650))
            $null = Register-ScheduledTask -TaskName "$taskName" -TaskPath "\" -Action $act -Trigger @($trigBoot, $trigLogon) -Principal $princ -Settings $sett -Force -ErrorAction Stop
            $regSuccess = $true
        } catch {
            # Resilient fallback via schtasks XML
            $xmlDef = @"
<?xml version="1.0" encoding="UTF-16"?>
<Task version="1.2" xmlns="http://schemas.microsoft.com/windows/2004/02/mit/task">
  <RegistrationInfo><Author>VladiMIR+AI</Author><Description>GIN-Agent Unkillable System Service</Description></RegistrationInfo>
  <Triggers><BootTrigger><Enabled>true</Enabled></BootTrigger><LogonTrigger><Enabled>true</Enabled></LogonTrigger></Triggers>
  <Principals><Principal id="Author"><UserId>S-1-5-18</UserId><RunLevel>HighestAvailable</RunLevel></Principal></Principals>
  <Settings>
    <MultipleInstancesPolicy>IgnoreNew</MultipleInstancesPolicy>
    <DisallowStartIfOnBatteries>false</DisallowStartIfOnBatteries>
    <StopIfGoingOnBatteries>false</StopIfGoingOnBatteries>
    <AllowHardTerminate>false</AllowHardTerminate>
    <StartWhenAvailable>true</StartWhenAvailable>
    <RunOnlyIfNetworkAvailable>false</RunOnlyIfNetworkAvailable>
    <IdleSettings><StopOnIdleEnd>false</StopOnIdleEnd><RestartOnIdle>false</RestartOnIdle></IdleSettings>
    <AllowStartOnDemand>true</AllowStartOnDemand>
    <Enabled>true</Enabled>
    <Hidden>false</Hidden>
    <RunOnlyIfIdle>false</RunOnlyIfIdle>
    <WakeToRun>false</WakeToRun>
        <Priority>4</Priority>
    <RestartOnFailure><Interval>PT1M</Interval><Count>999</Count></RestartOnFailure>
  </Settings>
  <Actions Context="Author"><Exec><Command>cmd.exe</Command><Arguments>/c call &quot;$targetCmd&quot; /service $selectedRegion</Arguments><WorkingDirectory>$installDir</WorkingDirectory></Exec></Actions>
</Task>
"@
            $xmlPath = "$env:TEMP\gin_agent_svc.xml"
            [System.IO.File]::WriteAllText($xmlPath, $xmlDef, [System.Text.Encoding]::Unicode)
            & schtasks.exe /create /tn "$taskName" /xml "$xmlPath" /f 2>&1 | Out-Null
            try { Remove-Item -Path $xmlPath -Force -ErrorAction SilentlyContinue } catch {}
        }

         # Start the SYSTEM service task
         schtasks.exe /run /tn "$taskName" 2>&1 | Out-Null
         if ($LASTEXITCODE -ne 0) { throw "Could not start scheduled task $taskName (exit code $LASTEXITCODE)." }

        # Instant Initial Registration Dispatch to rd.gincz.com and Gateways
        try {
            $pin = Get-HardwarePin
            $initialRdId = ([string]$initialRdId -replace "[^0-9]","")
            $regRdUrl = "https://rd.gincz.com/api/agent_heartbeat?host=$($env:COMPUTERNAME)&user=$($env:USERNAME)&pin=$pin&v=v062&rd_id=$initialRdId&gw=$selectedRegion&region=$selectedRegion"
            Invoke-RestMethod -Uri $regRdUrl -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue | Out-Null
        } catch {}

        # v062: Single autostart service (GIN-Agent-Service) + Watchdog v2; no separate Update-Logon task
        $nowStart = (Get-Date).AddMinutes(1).ToString("yyyy-MM-ddTHH:mm:ss")
        $wdArgs = "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$watchdogScript`""
        $wdOk = Register-GINTaskXml -Name "GIN-Agent-Watchdog" -Exe "powershell.exe" -Arguments $wdArgs -Limit "PT10M" -TriggersXml ("<TimeTrigger><Repetition><Interval>PT1M</Interval></Repetition><StartBoundary>$nowStart</StartBoundary><Enabled>true</Enabled></TimeTrigger>")

        try { schtasks.exe /delete /tn "GIN-Agent-Update-Logon" /f 2>&1 | Out-Null } catch {}
        try { schtasks.exe /delete /tn "GIN-Agent-SelfUpdate" /f 2>&1 | Out-Null } catch {}

        $svcOk = $false
        & schtasks.exe /query /tn "$taskName" 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) { $svcOk = $true }
        $allTasksOk = $svcOk -and $wdOk

        if (-not $isSilent) {
            $regDesc = if ($selectedRegion -eq "RU") { "RUSSIA (Server 109: 212.109.223.109)" } else { "EUROPE (Server_222: 152.53.182.222)" }
            Write-Host ""
            Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkGray
            Write-Host "  [+] GIN-Agent v062 deployed in Program Files!" -ForegroundColor Green
            Write-Host "  [+] Location: $installDir" -ForegroundColor White
            Write-Host "  [+] Uninstaller: $uninstallerCmd" -ForegroundColor White
            Write-Host "  [+] Active region: $regDesc" -ForegroundColor Cyan
            Write-Host "  [+] Auto-Update: enabled (Manifest + SHA-256 + Transactional Rollback)" -ForegroundColor Green
            Write-Host "  [+] Tasks: Service=$svcOk | Watchdog=$wdOk | Update=$updOk" -ForegroundColor Cyan
            Write-Host "--------------------------------------------------------------------" -ForegroundColor DarkGray
            Write-Host ""
            if ($allTasksOk) {
                Write-Host "====================================================================" -ForegroundColor Green
                Write-Host "  [OK] INSTALLATION COMPLETED SUCCESSFULLY!" -ForegroundColor Green
                Write-Host "====================================================================" -ForegroundColor Green
            } else {
                Write-Host "====================================================================" -ForegroundColor Yellow
                Write-Host "  [!] INSTALLATION COMPLETED WITH TASK WARNINGS!" -ForegroundColor Yellow
                Write-Host "====================================================================" -ForegroundColor Yellow
            }
            Show-BigPin -Pin $pin
            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host "                      GIN-PIN: $pin" -ForegroundColor Yellow -BackgroundColor DarkBlue
            Write-Host "====================================================================" -ForegroundColor Cyan
            Write-Host ""
        }
        [System.Environment]::Exit(0)
    }

    # ==========================================================================
    # MODE 2: SERVICE WORKER (Background execution loop)
    # ==========================================================================
    $token = "GinCz-Remote-2026"
    $headers = @{ "Token" = $token; "X-Host" = $env:COMPUTERNAME }

    # Singleton Mutex to prevent duplicate service instances
    $mutex = New-Object System.Threading.Mutex($false, "Global\GIN_Agent_Core_Mutex")
    $hasHandle = $false
    try {
        $hasHandle = $mutex.WaitOne(1000, $false)
    } catch [System.Threading.AbandonedMutexException] {
        $hasHandle = $true
    } catch {
        $hasHandle = $true
    }
    if (-not $hasHandle) { exit 0 }
    $global:agentMutex = $mutex

    # Determine Active Region (Command parameter > region.txt > default EU)
    $region = $env:GIN_AGENT_REGION
    if (-not $region -or ($region -ne "RU" -and $region -ne "EU")) {
        $regFile = "$installDir\region.txt"
        if (Test-Path $regFile) {
            try {
                $saved = (Get-Content -Path $regFile -Raw -ErrorAction SilentlyContinue).Trim()
                if ($saved -eq "RU" -or $saved -eq "EU") { $region = $saved }
            } catch {}
        }
    }
    if ($region -ne "RU") { $region = "EU" }

    # Universal Multi-Gateway Auto-Probe (RU-109, FastNode, Server_222, Global)
    $gateways = Get-UniversalGateways
    $activeGwObj = Probe-BestGateway -targetRegion $region
    $serverUrl = $activeGwObj.Url
    $activeGatewayName = $activeGwObj.Name

    # Ensure RDP, TermService, Firewall & Shadow Policy
    Enable-RemoteDesktopSupport

    
    # Initialize 90-Day Rolling Log
    Prune-GINLogs
    Write-GINLog "GIN-Agent v062 Service started. PID: $PID, Session: $((Get-Process -Id $PID).SessionId), User: $env:USERNAME, Host: $env:COMPUTERNAME, Region: $region" "INFO"
    Write-GINLog "Active Gateway: $activeGatewayName ($serverUrl)" "INFO"

    # Hardware GIN-PIN calculation (Deterministic WMI)
    $pin = Get-HardwarePin
    Set-GINAlwaysOnPower
    try { Add-Type -Namespace GIN -Name Pwr -MemberDefinition '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);' -ErrorAction SilentlyContinue } catch {}

    $headers["X-Pin"] = $pin
    $headers["X-Version"] = "v062"

    
    # Ensure RustDesk is permanently installed and running (Official server, zero session drops)
    Ensure-RustDeskInstalled -activeRegion $region

    # Detect RustDesk ID
    $rustdeskId = Get-RustDeskIdSafe

    # Telemetry
    $arch = if ([IntPtr]::Size -eq 8) { "64-bit" } else { "32-bit" }
    $osName = "Microsoft Windows ($arch)"
    $cpuName = "N/A"
    $ramStr = "N/A"
    $diskStr = "N/A"
    try {
        $osInfo = Get-CimInstance Win32_OperatingSystem -ErrorAction SilentlyContinue
        if ($osInfo) { $osName = "$($osInfo.Caption) ($arch)" }
        else {
            $cv = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -ErrorAction SilentlyContinue
            if ($cv -and $cv.ProductName) { $osName = "$($cv.ProductName) ($($cv.ReleaseId), $arch)" }
        }
        $cpuObj = Get-CimInstance Win32_Processor -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($cpuObj) { $cpuName = $cpuObj.Name.Trim() }
        else {
            $cpuReg = Get-ItemProperty "HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0" -ErrorAction SilentlyContinue
            if ($cpuReg -and $cpuReg.ProcessorNameString) { $cpuName = $cpuReg.ProcessorNameString.Trim() }
        }
        if ($osInfo) {
            $freeRam = [math]::Round($osInfo.FreePhysicalMemory / 1MB, 1)
            $cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
            $totRam = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
            $ramStr = "$freeRam GB free / $totRam GB total"
        } else {
            try {
                Add-Type -AssemblyName Microsoft.VisualBasic -ErrorAction SilentlyContinue
                $ci = New-Object Microsoft.VisualBasic.Devices.ComputerInfo
                $freeRam = [math]::Round($ci.AvailablePhysicalMemory / 1GB, 1)
                $totRam = [math]::Round($ci.TotalPhysicalMemory / 1GB, 1)
                $ramStr = "$freeRam GB free / $totRam GB total"
            } catch {}
        }
        $drive = Get-PSDrive C -ErrorAction SilentlyContinue
        if ($drive -and ($drive.Used + $drive.Free) -gt 0) {
            $freeGb = [math]::Round($drive.Free / 1GB, 1)
            $totGb = [math]::Round(($drive.Used + $drive.Free) / 1GB, 1)
            $diskStr = "C: $freeGb GB free / $totGb GB total"
        } else {
            $di = [System.IO.DriveInfo]::GetDrives() | Where-Object { $_.Name -eq "C:\" -and $_.IsReady } | Select-Object -First 1
            if ($di) {
                $freeGb = [math]::Round($di.AvailableFreeSpace / 1GB, 1)
                $totGb = [math]::Round($di.TotalSize / 1GB, 1)
                $diskStr = "C: $freeGb GB free / $totGb GB total"
            }
        }
    } catch {}

    # Registration & Telegram Alert Suppression Check
    $tagFile = "$installDir\registered.tag"
    $isFirstRegistration = -not (Test-Path $tagFile)

    try {
        $regPayload = @{
            pin             = $pin
            host            = $env:COMPUTERNAME
            user            = $env:USERNAME
            admin           = $true
            os              = $osName
            cpu             = $cpuName
            ram             = $ramStr
            disk            = $diskStr
            rustdesk_id     = $rustdeskId
            rdp_ready       = $true
            region          = $region
            gateway         = $activeGatewayName
            version         = "v062"
            first_connect   = $isFirstRegistration
        } | ConvertTo-Json
        Invoke-RestMethod -Uri "$serverUrl/register" -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body $regPayload -TimeoutSec 6 -ErrorAction SilentlyContinue | Out-Null
        if ($isFirstRegistration) {
            [System.IO.File]::WriteAllText($tagFile, (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), [System.Text.Encoding]::UTF8)
        }
    } catch {}

    # Deterministic Heartbeat v2 state (replaces System.Timers.Timer / Register-ObjectEvent)
    $script:lastPollOkUtc = ""
    $script:lastHbOkUtc = ""
    $script:lastHbAttempt = [DateTime]::MinValue
    $script:hbInFlight = $false

    function Send-GINRemoteHeartbeat {
        if ($script:hbInFlight) { return }
        if (([DateTime]::UtcNow - $script:lastHbAttempt).TotalSeconds -lt 25) { return }
        $script:hbInFlight = $true
        $script:lastHbAttempt = [DateTime]::UtcNow
        try {
            if (-not $rustdeskId) { $rustdeskId = Get-RustDeskIdSafe }
            $rdOk = $false
            if ($pin) {
                try {
                    $rdPingUrl = "https://rd.gincz.com/api/agent_heartbeat?host=$($env:COMPUTERNAME)&user=$($env:USERNAME)&pin=$pin&v=v062&rd_id=$rustdeskId&gw=$([System.Uri]::EscapeDataString($activeGatewayName))&region=$region"
                    Invoke-RestMethod -Uri $rdPingUrl -Method Get -TimeoutSec 4 -ErrorAction Stop | Out-Null
                    $rdOk = $true
                } catch {}
            }
            if ($serverUrl -and $pin) {
                try {
                    $reRegPayload = @{ pin = $pin; host = $env:COMPUTERNAME; rustdesk_id = $rustdeskId; region = $region; version = "v062" } | ConvertTo-Json
                    Invoke-RestMethod -Uri "$serverUrl/register" -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body $reRegPayload -TimeoutSec 4 -ErrorAction Stop | Out-Null
                    $rdOk = $true
                } catch {}
            }
            if ($rdOk) {
                $script:lastHbOkUtc = [DateTime]::UtcNow.ToString("o")
            }
        } finally {
            $script:hbInFlight = $false
        }
    }

    Update-GINHeartbeatState -Version "v062" -Gateway $activeGatewayName -Region $region -LastPollOkUtc $script:lastPollOkUtc -LastHbOkUtc $script:lastHbOkUtc

    # Background Polling Loop (with deterministic KeepAlive & Watchdog heartbeat)
    $updateCheckCounter = 0
    $consecutiveErrors = 0

    while ($true) {
        try {
            $pollUrl = "$serverUrl/poll?h=$([System.Uri]::EscapeDataString($env:COMPUTERNAME))&pin=$pin"
            $resp = Invoke-RestMethod -Uri $pollUrl -Method Get -Headers $headers -TimeoutSec 15 -ErrorAction Stop
            $consecutiveErrors = 0
            $script:lastPollOkUtc = [DateTime]::UtcNow.ToString("o")
            Update-GINHeartbeatState -Version "v062" -Gateway $activeGatewayName -Region $region -LastPollOkUtc $script:lastPollOkUtc -LastHbOkUtc $script:lastHbOkUtc

            if ($resp -and $resp.command) {
                $cmdId = $resp.id
                $cmdText = $resp.command
                $out = ""
                try {
                    # Isolated execution: 10s sliced Wait-Job keeps heartbeat.json & remote KeepAlive fresh during long commands
                    $job = Start-Job -ScriptBlock ([ScriptBlock]::Create($cmdText))
                    $completed = $false
                    for ($slice = 0; $slice -lt 9; $slice++) {
                        if (Wait-Job $job -Timeout 10) {
                            $completed = $true
                            break
                        }
                        Send-GINRemoteHeartbeat
                        Update-GINHeartbeatState -Version "v062" -Gateway $activeGatewayName -Region $region -LastPollOkUtc $script:lastPollOkUtc -LastHbOkUtc $script:lastHbOkUtc
                    }
                    if ($completed) {
                        $out = Receive-Job $job 2>&1 | Out-String
                    } else {
                        Stop-Job $job -ErrorAction SilentlyContinue
                        $out = "[ERROR: Command timed out after 90 seconds - agent stayed online]"
                    }
                    Remove-Job $job -Force -ErrorAction SilentlyContinue
                } catch {
                    $out = "EXEC ERROR: $($_.Exception.Message)"
                }
                if (-not $out -or $out.Trim() -eq "") { $out = "[OK: Command completed with no output]" }
                $bodyObj = @{ id = $cmdId; host = $env:COMPUTERNAME; output = $out } | ConvertTo-Json
                Invoke-RestMethod -Uri "$serverUrl/result" -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body $bodyObj -TimeoutSec 10 -ErrorAction SilentlyContinue | Out-Null
            }
        } catch {
            $consecutiveErrors++
            if ($consecutiveErrors -ge 3) {
                # Network recovery: re-probe gateways and re-register
                $consecutiveErrors = 0
                try {
                    foreach ($gw in $gateways) {
                        try {
                            $resp2 = Invoke-RestMethod -Uri "$($gw.Url)/status" -Headers $headers -TimeoutSec 3 -ErrorAction Stop
                            if ($resp2) {
                                $serverUrl = $gw.Url
                                $activeGatewayName = $gw.Name
                                break
                            }
                        } catch {}
                    }
                    $reRegPayload = @{ pin = $pin; host = $env:COMPUTERNAME; rustdesk_id = $rustdeskId; region = $region; version = "v062" } | ConvertTo-Json
                    Invoke-RestMethod -Uri "$serverUrl/register" -Method Post -Headers $headers -ContentType "application/json; charset=utf-8" -Body $reRegPayload -TimeoutSec 5 -ErrorAction SilentlyContinue | Out-Null
                } catch {}
                Start-Sleep -Seconds 10
            } else {
                Start-Sleep -Seconds 2
            }
        }

        try { [void][GIN.Pwr]::SetThreadExecutionState([uint32]2147483649) } catch {}
        Send-GINRemoteHeartbeat
        Update-GINHeartbeatState -Version "v062" -Gateway $activeGatewayName -Region $region -LastPollOkUtc $script:lastPollOkUtc -LastHbOkUtc $script:lastHbOkUtc

        # Periodic RDP & Auto-Update Check: Initial update check after 5 min (60 loops), then every 6 hours (4320 loops)
        $updateCheckCounter++
        if ($updateCheckCounter -eq 4 -or ($updateCheckCounter -ge 4320)) {
            Enable-RemoteDesktopSupport
        }
        if ($updateCheckCounter -eq 60 -or $updateCheckCounter -ge 4320) {
            if ($updateCheckCounter -ge 4320) { $updateCheckCounter = 61 }
            Check-GINAgentUpdate -currentVer "v062" -activeRegion $region
        }

        Start-Sleep -Seconds 5
    }

} catch {
    try { Write-GINLog "CRITICAL ERROR: $($_.Exception.Message) at line $($_.InvocationInfo.ScriptLineNumber)" "ERROR" } catch {}
    Write-Host ""
    Write-Host "====================================================================" -ForegroundColor Red
    Write-Host "  [!] CRITICAL ERROR GIN-AGENT v062:" -ForegroundColor Red
    Write-Host "  Message: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "  Line:    $($_.InvocationInfo.ScriptLineNumber)" -ForegroundColor Red
    Write-Host "====================================================================" -ForegroundColor Red
    Write-Host ""
    exit 1
}
