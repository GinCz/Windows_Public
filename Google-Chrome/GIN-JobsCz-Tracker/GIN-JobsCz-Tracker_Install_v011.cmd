@echo off
chcp 65001 >nul
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell.exe -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b 0
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { $raw = Get-Content -LiteralPath '%~f0' -Raw -Encoding UTF8; if ($raw -match '(?ms)^#PS_BEGIN\r?\n(.*)^#PS_STOP') { Invoke-Expression $Matches[1] } else { throw 'Embedded script block not found.' } } catch { Write-Host $_ -ForegroundColor Red; Read-Host 'Press Enter to exit' }"
exit /b 0

#PS_BEGIN
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor [Net.SecurityProtocolType]::Tls13
$Host.UI.RawUI.WindowTitle = "GIN Job Tracker - Installer v011 (Administrator)"
Clear-Host

Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host "  GIN Job Tracker - 1-Click Installer + Auto-Update Protocol (Admin)" -ForegroundColor White
Write-Host "  GitHub: https://github.com/GinCz/Windows_Public" -ForegroundColor Gray
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

$InstallDir = Join-Path $env:LOCALAPPDATA "GIN-JobsCz-Tracker"
$RawRoot = "https://raw.githubusercontent.com/GinCz/Windows_Public/main/Google-Chrome/GIN-JobsCz-Tracker"
$ManifestUrl = "$RawRoot/manifest.json"
$Ver = "v007"

Write-Host "[1/6] Проверка последней версии на GitHub..." -ForegroundColor Yellow
try {
    $TmpMan = Join-Path $env:TEMP "gin_jt_manifest.json"
    & curl.exe -fsSL --retry 2 "$ManifestUrl`?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" -o $TmpMan
    if ($LASTEXITCODE -eq 0 -and (Test-Path $TmpMan)) {
        $RemoteManifest = Get-Content $TmpMan -Raw -Encoding UTF8 | ConvertFrom-Json
        Remove-Item $TmpMan -Force -ErrorAction SilentlyContinue
        if ($RemoteManifest.version_name) { $Ver = $RemoteManifest.version_name }
        Write-Host "      Найдена версия: $Ver ($($RemoteManifest.version))" -ForegroundColor Green
    } else {
        throw "curl exit $LASTEXITCODE"
    }
} catch {
    Write-Host "      [WARN] Не удалось получить manifest.json, используем $Ver" -ForegroundColor DarkYellow
}

$ZipUrl = "$RawRoot/GIN-JobsCz-Tracker_$Ver.zip"
$TmpZip = Join-Path $env:TEMP "GIN-JobsCz-Tracker_$Ver.zip"

Write-Host "[2/6] Скачивание архива $Ver с GitHub..." -ForegroundColor Yellow
try {
    & curl.exe -fsSL --retry 3 --retry-delay 1 "$ZipUrl`?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" -o $TmpZip
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $TmpZip)) {
        Invoke-WebRequest -Uri $ZipUrl -OutFile $TmpZip -UseBasicParsing -TimeoutSec 30
    }
    Write-Host "      Архив скачан: $TmpZip" -ForegroundColor Green
} catch {
    Write-Host "      [ERROR] Ошибка скачивания: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`nНажмите любую клавишу для закрытия окна..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host "[3/6] Распаковка в $InstallDir..." -ForegroundColor Yellow
try {
    if (-not (Test-Path $InstallDir)) { New-Item -ItemType Directory -Path $InstallDir -Force | Out-Null }
    Expand-Archive -Path $TmpZip -DestinationPath $InstallDir -Force
    Remove-Item -Path $TmpZip -Force -ErrorAction SilentlyContinue
    Write-Host "      Файлы успешно распакованы." -ForegroundColor Green
} catch {
    Write-Host "      [ERROR] Ошибка распаковки: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`nНажмите любую клавишу для закрытия окна..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}

Write-Host "[4/6] Проверка целостности файлов расширения..." -ForegroundColor Yellow
$Required = @("manifest.json", "background.js", "content.js", "portals.js", "Update-Silent.cmd", "icons\green_16.png", "icons\grey_16.png")
$Missing = @()
foreach ($f in $Required) {
    if (-not (Test-Path (Join-Path $InstallDir $f))) { $Missing += $f }
}
if ($Missing.Count -gt 0) {
    Write-Host "      [ERROR] Отсутствуют файлы: $($Missing -join ', ')" -ForegroundColor Red
    Write-Host "`nНажмите любую клавишу для закрытия окна..."
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    exit 1
}
$LocalManifest = Get-Content (Join-Path $InstallDir "manifest.json") -Raw -Encoding UTF8 | ConvertFrom-Json
Write-Host "      OK: $($LocalManifest.name) ($($LocalManifest.version_name))" -ForegroundColor Green

Write-Host "[5/6] Регистрация протокола gin-jobtracker-update:// в Windows..." -ForegroundColor Yellow
$UpdaterCmd = Join-Path $InstallDir "Update-Silent.cmd"
$RegRoot = "HKCU:\Software\Classes\gin-jobtracker-update"
New-Item -Path $RegRoot -Force | Out-Null
Set-ItemProperty -Path $RegRoot -Name "(Default)" -Value "URL:GIN Job Tracker Updater"
New-ItemProperty -Path $RegRoot -Name "URL Protocol" -Value "" -PropertyType String -Force | Out-Null
$CmdKey = "$RegRoot\shell\open\command"
New-Item -Path $CmdKey -Force | Out-Null
Set-ItemProperty -Path $CmdKey -Name "(Default)" -Value "`"$UpdaterCmd`""
Write-Host "      Протокол зарегистрирован -> $UpdaterCmd" -ForegroundColor Green

Write-Host "[6/6] Подготовка браузера и буфера обмена..." -ForegroundColor Yellow
Set-Clipboard -Value $InstallDir
Write-Host "      Путь скопирован в буфер обмена: $InstallDir" -ForegroundColor Green

$CentPaths = @(
    (Join-Path $env:LOCALAPPDATA "CentBrowser\Application\chrome.exe"),
    (Join-Path $env:ProgramFiles "CentBrowser\Application\chrome.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "CentBrowser\Application\chrome.exe")
)
$CentExe = $CentPaths | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

$UserDataDir = Join-Path $env:LOCALAPPDATA "CentBrowser\User Data"
$ActiveProfile = "Default"
if (Test-Path $UserDataDir) {
    $LatestPref = Get-ChildItem -Path $UserDataDir -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq "Default" -or $_.Name -like "Profile *" } |
        ForEach-Object { Get-Item (Join-Path $_.FullName "Preferences") -ErrorAction SilentlyContinue } |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
    if ($LatestPref) { $ActiveProfile = $LatestPref.Directory.Name }
}

function Test-CentInstalled {
    $PrefFiles = @(
        (Join-Path $UserDataDir "$ActiveProfile\Preferences"),
        (Join-Path $UserDataDir "$ActiveProfile\Secure Preferences")
    )
    foreach ($pf in $PrefFiles) {
        if (Test-Path $pf) {
            $raw = Get-Content $pf -Raw -ErrorAction SilentlyContinue
            if ($raw -and ($raw -match "GIN-JobsCz-Tracker" -or $raw -match "GIN Job Tracker")) {
                return $true
            }
        }
    }
    return $false
}

$AlreadyLoaded = Test-CentInstalled
Write-Host ""
Write-Host "============================================================================" -ForegroundColor Cyan
if ($AlreadyLoaded) {
    Write-Host "  [OK] Расширение уже подключено в профиле '$ActiveProfile'!" -ForegroundColor Green
    Write-Host "  В дальнейшем обновляйте прямо из браузера: ПКМ по иконке -> Update from GitHub." -ForegroundColor White
} else {
    Write-Host "  Пошаговая инструкция (профиль: $ActiveProfile):" -ForegroundColor White
    Write-Host "  1. Сейчас откроется страница chrome://extensions/" -ForegroundColor Gray
    Write-Host "  2. Включите 'Режим разработчика' (переключатель справа сверху)" -ForegroundColor Gray
    Write-Host "  3. Нажмите 'Загрузить распакованное' -> Ctrl+V -> Enter" -ForegroundColor Gray
    Write-Host "  4. Закрепите иконку. Дальше обновление в 1 клик: ПКМ -> Update from GitHub" -ForegroundColor Gray
}
Write-Host "============================================================================" -ForegroundColor Cyan
Write-Host ""

if ($CentExe) {
    Start-Process -FilePath $CentExe -ArgumentList "--profile-directory=`"$ActiveProfile`"","chrome://extensions/"
}

if (-not $AlreadyLoaded) {
    Write-Host "После загрузки расширения в браузере нажмите любую клавишу для проверки..." -ForegroundColor Yellow
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    if (Test-CentInstalled) {
        Write-Host "`n[OK] Проверка пройдена: расширение установлено в профиле '$ActiveProfile'!" -ForegroundColor Green
    } else {
        Write-Host "`n[INFO] Файлы на месте ($InstallDir). Протокол автообновления готов." -ForegroundColor Cyan
    }
}

Write-Host "`nНажмите любую клавишу для закрытия окна..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
#PS_STOP
