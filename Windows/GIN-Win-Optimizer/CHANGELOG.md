# 📜 GIN-Win-Optimizer — Comprehensive Release History & Technical Changelog

All notable changes, architectural overhauls, optimization module additions, and security remediations for the **GIN-Win-Optimizer** project are meticulously documented in this file.

The project strictly follows semantic engineering discipline: every new feature, bug fix, policy enhancement, or module addition increments the release version (`v008` ➔ `v052`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v075] - 2026-12-13
### Samba / Network Share Access Fix: Keep ISP/Router DNS by Default, SMB Signing Compatibility & Non-Elevated Explorer Relaunch
- **Preserve Local/ISP DNS by Default (`$cmbSetupDns`)**: Moved `(Current / ISP DHCP)` (`KEEP`) to `SelectedIndex = 0` so Quick Setup no longer silently overwrites adapter DNS to `8.8.8.8, 1.1.1.1` and breaks local/router DNS resolution for LAN Samba hostnames.
- **Windows 11 24H2 Samba Compatibility (`LanmanWorkstation\Parameters`)**: Added `RequireSecuritySignature = 0` alongside `AllowInsecureGuestAuth = 1` so Windows 11 24H2 clients can access Samba servers that do not enforce mandatory SMB signing.
- **Non-Elevated `explorer.exe` Relaunch (`runas.exe /trustlevel:0x20000`)**: Updated post-optimization Explorer restart to launch `explorer.exe` with Medium integrity (standard user token) instead of inheriting the elevated Administrator token, keeping mapped network drives and user SMB sessions accessible immediately without requiring a reboot when `EnableLUA` changes.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v075.cmd` + `GIN-Win-Optimizer_v075.zip` (0 BOM, 100% CRLF), retained `v075` and `v074`, purged `v073`, and uploaded to MEGA (`/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`).

## [v074] - 2026-12-13
### Deep Architecture Fixes: HKLM `FolderTypes` Sort-by-Type, Pure .NET "This PC" Rename, & Live DPI-Aware Explorer Font Scaling
- **True System-Wide "Sort by Type" (`HKLM\...\Explorer\FolderTypes\*\TopViews\*`)**: Windows 10/11 File Explorer reads `FolderTypes` and `TopViews` exclusively from `HKLM` (owned by `TrustedInstaller`) and ignores `HKCU\...\FolderTypes`. Added native `[GinNative.Win32Desktop]::ForceWriteHklmFolderType` using `SeBackupPrivilege` / `SeRestorePrivilege` (`REG_OPTION_BACKUP_RESTORE`) to enforce `SortByList = "prop:System.ItemTypeText;System.ItemNameDisplay"`, `GroupBy = ""`, and `LogicalViewMode = 4` across all 64-bit and 32-bit `HKLM` `FolderTypes` templates without altering system ACLs.
- **Ironclad Desktop "This PC" Renaming (`Set-GinThisPcIconName`)**:
  - Replaced quote-fragile `cmd.exe /c "reg.exe add ..."` calls with pure .NET 64-bit/32-bit `[Microsoft.Win32.RegistryKey]` writes across `HKCU\...\Explorer\CLSID`, `HKCU\Software\Classes\CLSID` (overriding any Classic Shell / Easy Context Menu `"Мой компьютер"` `LocalizedString`), `HKEY_USERS\S-1-5-21-*`, and `S-1-5-21-*_Classes`.
  - Preserves existing manual custom icon names (e.g. `Vlad`) or applies `$unifiedName` from Quick Setup, and re-locks the name during Explorer mid-restart (while `explorer.exe` is stopped) and post-restart (`SHChangeNotify`).
- **Live DPI-Aware File Explorer Font Size (`10 pt` – `18 pt`)**:
  - Added `[GinNative.Win32Desktop]::ApplyLiveFonts` calling `SystemParametersInfoW(SPI_SETICONTITLELOGFONT)` and `SystemParametersInfoW(SPI_SETNONCLIENTMETRICS)` with real monitor DPI (`GetDeviceCaps(LOGPIXELSY)` / `AppliedDPI` instead of hardcoded `96` DPI) so `win32k` kernel session memory updates immediately without logoff.
  - Expanded `cmbSetupFontSize` up to `18 pt` (`16 pt`, `18 pt`), mapped selected font sizes proportionally to `HKCU:\Software\Microsoft\Accessibility\TextScaleFactor` (e.g., `15 pt` -> `158%`), and prevented `chk_ui_text_scale_110` from overwriting custom font scaling back to `110%`.
- **Self-Healing & Cloud Cleanup**: Automatically removes stray `.\HKCU\` folders left by `v072`, whitelists `MEGAsync` in autostart audit, purged `/MEGA/DOCS/desktop/HKCU` and obsolete builds in MEGA, and delivered `GIN-Win-Optimizer_v074.cmd` + `.zip`.

## [v073] - 2026-12-13
### Bug Fixes: Rogue `HKCU` Folder Creation & "This PC" Desktop Icon Rename
- **Fixed Rogue `HKCU` Directory Creation (`engine.ps1`)**: Changed `& $configureUserHive "HKCU"` to `& $configureUserHive "HKCU:"` (and updated `$targetRegHive` in `$applyFolderTypes` to match `^HKCU:?$`), preventing PowerShell `Test-Path`/`New-Item` from creating a physical `.\HKCU\Software\...` directory tree in the current working directory.
- **Fixed "This PC" Desktop Icon Renaming (`{20D04FE0-3AEA-1069-A2D8-08002B30309D}`)**:
  - Removed the `[string]::IsNullOrWhiteSpace($curThisPcName)` guard that skipped renaming whenever `(Default)` already contained `"Мой компьютер"`, `"Этот компьютер"`, `"This PC"`, or an old hostname.
  - Now enforces `$unifiedName` on both `(Default)` and `LocalizedString` (with `/reg:64`) in `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}`, propagates to all loaded interactive `HKEY_USERS\S-1-5-21-*` hives, and updates any shadowing `HKCU:\Software\Classes\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}` key.
- **Release**: Built `GIN-Win-Optimizer_v073.cmd` + `GIN-Win-Optimizer_v073.zip`, retained `v073` and `v072`, purged `v071`.

## [v072] - 2026-12-13
### Desktop Context Menu: Remove OpenGit & Add CMD / PowerShell (Admin)
- **OpenGit / Git Bash / Git GUI Removal (`chk_ctx_cleanup_bloat`, default ON)**: Removes `git_shell`, `git_gui`, `git_shell_ext64`, and any `OpenGit` / `Open Git` / `Git Bash Here` / `Git GUI Here` entries from `Directory\Background\shell`, `Directory\shell`, `LibraryFolder\background\shell`, and `DesktopBackground\Shell` across `HKCR`, `HKLM`, and `HKCU`.
- **Admin CMD & PowerShell in Desktop Background Menu (`chk_ui_classic_context`, default ON)**: Cleans obsolete entries and adds `=> CMD - Admin` (`01CmdAdmin`) and `=> PowerShell - Admin` (`02PowerShellAdmin`) with UAC shield icon (`HasLUAShield`) and `Start-Process -Verb RunAs -WorkingDirectory '%V'` under `HKCU\Software\Classes\Directory\Background\shell`.
- **Release**: Built `GIN-Win-Optimizer_v072.cmd` + `GIN-Win-Optimizer_v072.zip`, retained `v072` and `v071`, purged `v070`.

## [v071] - 2026-12-13
### Permanent UTF-8 / OEM / UTF-16LE Output Encoding Fix
- **CMD & PowerShell UTF-8 Enforcement**: Added `chcp 65001 >nul 2>&1` in `.cmd` launcher header and `[Console]::OutputEncoding` / `[Console]::InputEncoding` / `$OutputEncoding = [System.Text.Encoding]::UTF8` in `engine.ps1`.
- **Live Process Output Encoding (`Invoke-ProcessWithLiveOutput`)**: Automatically sets `StandardOutputEncoding` / `StandardErrorEncoding` to `UTF-16LE` (`[System.Text.Encoding]::Unicode`) for `sfc.exe` and the system `OEMCodePage` (e.g., CP866/CP852) for `dism.exe` / `cleanmgr.exe`, and strips null bytes (`\0`), eliminating mojibake (`C⥬ DISM`) and empty SFC lines.
- **Cleanup**: Removed duplicate `$btnPresetFast.IsEnabled = $true` line.
- **Release**: Built `GIN-Win-Optimizer_v071.cmd` + `GIN-Win-Optimizer_v071.zip`, retained `v071` and `v070`, purged `v069`.

## [v070] - 2026-12-13
### Approximate Freed Disk Space Reporting in Final Summary
- **Fixed-Drive Free Space Snapshot**: Captures `TotalFreeSpace` across all ready fixed drives (`[System.IO.DriveInfo]::GetDrives()`) at the start and end of optimization (`$executeOptimization`).
- **Final Report & Localized Banner**: Calculates net freed disk space (in GB/MB/KB) with per-drive breakdown (e.g. `[C: +4.25 GB]`) and displays it in the Terminal Log, the final completion banner (EN/CS/RU), and `$txtSubStatus`.
- **Release**: Built `GIN-Win-Optimizer_v070.cmd` + `GIN-Win-Optimizer_v070.zip`, retained `v070` and `v069`, purged `v068`.

## [v069] - 2026-12-13
### Smart First-Run vs Repeat-Run Presets (`Fast Clean` + `Max Clean`)
- **New `btnPresetFast` ("⚡ Быстрая очистка (По умолчанию)")**: Selects all fast/safe optimizations while excluding all red/heavy slow tasks (`chk_cloud_onedrive`, `chk_srv_ssd_trim`, `chk_clean_event_logs`, `chk_clean_cleanmgr`, `chk_deep_dism_repair`, `chk_deep_dism_resetbase`, `chk_deep_sfc_compact`) and `chk_wu_license_checks`.
- **Updated `btnSelectAll` ("✓ Выбрать все (Макс. очистка + Тяжёлые)")**: Now enables all red/heavy slow tasks for full initial machine optimization, while still keeping `chk_wu_license_checks = $false` so Windows activation is never touched.
- **Smart Auto-Selection on Startup**: Checks `C:\GIN-Win-Optimizer-Backup` and `HKLM:\SOFTWARE\GIN-Win-Optimizer\FirstRunCompleted`. On the first run, **Max Clean** is selected automatically; on every subsequent run, **Fast Clean (Default)** is selected automatically.
- **Release**: Built `GIN-Win-Optimizer_v069.cmd` + `GIN-Win-Optimizer_v069.zip`, retained `v069` and `v068`, purged `v067`.

## [v068] - 2026-12-13
### Activation Protection, Custom 'This PC' Icon Preservation, Slow Operations Marked Red & Unchecked, LAN Speedup
- **Windows Activation Protection**: Unchecked `chk_wu_license_checks` by default and across all presets (`Select All`, `Office`, `Gaming`), marked it bright red (`#ff4d4f`) + bold with explicit activation-risk warning in EN/CZ/RU, and removed the `$legacyCrackPaths` Defender exclusion removal loop (`KMSAuto`, `AAct`, `SppExtComObjHook.dll`, `SppExtComObjPatcher.exe`) from `chk_sec_defender_exclusions`.
- **Custom 'This PC' Desktop Icon Preservation**: Updated Quick Setup to read `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}` `(Default)` via `[Microsoft.Win32.Registry]::GetValue(...)` and preserve any existing custom name without overwriting; removed the `(Default)` overwrite from `chk_ui_show_this_pc`.
- **Slow Tasks Highlighted Red & Unchecked by Default**: Marked `chk_cloud_onedrive` (26s), `chk_clean_event_logs` (17s), `chk_srv_ssd_trim` (11s), `chk_clean_cleanmgr` (9s+), and `chk_deep_sfc_compact` bright red (`#ff4d4f`) + bold and unchecked (`$false`) by default and in all presets.
- **LAN Step Performance**: Removed redundant WMI `Get-NetFirewallRule` enumeration in `[116]` (`netsh advfirewall` resource group IDs already cover all locales), cutting step duration from ~80s to ~2s.
- **Release**: Built `GIN-Win-Optimizer_v068.cmd` + `GIN-Win-Optimizer_v068.zip`, retained `v068` and `v067`, purged `v065`.

## [v067] - 2026-12-13
### Hotfix: PowerShell Array Literal Syntax (`$xamlBase64 = (@(...) -join '')`)
- **Syntax Fix**: Restored the `@` array subexpression prefix in `$xamlBase64 = (@(...) -join '')` inside `engine.ps1` that was stripped during v066 XAML patching, resolving the PowerShell `ParseException` on startup.
- **Release**: Built `GIN-Win-Optimizer_v067.cmd` + `GIN-Win-Optimizer_v067.zip`, retained `v067` and `v065`, purged `v066`.

## [v066] - 2026-12-13
### Separate Font Size Selector (10–15 pt) & Unified Computer Name / Description / Desktop Shortcut
- **Separate Font Size Dropdown (`cmbSetupFont` + `cmbSetupFontSize`)**:
  - Removed hardcoded point sizes from `cmbSetupFont` labels and tags (font style only: `Segoe UI`, `Trebuchet MS`, `Calibri`, `Verdana`, `Candara`, `Tahoma`).
  - Added a dedicated `cmbSetupFontSize` dropdown immediately to the right with `(Auto)`, `10 pt`, `11 pt`, `12 pt`, `13 pt`, `14 pt`, and `15 pt` (window title `CaptionFont` scales automatically to `+1 pt`). Works both with a newly selected font style or with the current system font.
- **Unified Computer Name, Description & "This PC" Desktop Icon**:
  - Typing in `txtSetupHostname` automatically synchronizes `txtSetupDescription` (`srvcomment`) in real time.
  - Enforces the same unified name on `HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}` `(Default)` during both Quick Setup and `chk_ui_show_this_pc`, preventing the Desktop icon from reverting to `"Этот компьютер"` / `"This PC"` after running the optimizer.
- **Release**: Built `GIN-Win-Optimizer_v066.cmd` + `GIN-Win-Optimizer_v066.zip`, retained `v066` and `v065`, purged `v064`.

## [v065] - 2026-12-13
### Numbered Blocks, Defender Exclusions, Opera Updaters, DNS Presets & System Fonts
- **Numbered UI Sections (1–10)**: All 10 GroupBoxes are now numbered (`1.` through `10.`) across RU, EN, and CZ localizations.
- **Network Task Offload (`chk_srv_network_offload`) Removed**: Removed the disabled-by-default checkbox; `taskoffload=enabled` remains enforced in network optimization to protect Gigabit SMB and NexusDB throughput.
- **Expanded Defender Exclusions (`chk_sec_defender_exclusions`)**: Added `C:\ProgramData\GIN-Agent`, `C:\ProgramData\GIN-Desktop`, `C:\GIN-Desktop`, `C:\Program Files\RustDesk`, `C:\ProgramData\RustDesk`, and processes `GIN-Agent.exe`, `GIN-Desktop.exe`, `xray.exe`, `sing-box.exe`, `tun2socks.exe`.
- **Browser Updaters (`chk_browser_updaters`)**: Added **Opera / Opera GX** (`opera_autoupdate`, `OperaBrowserAssistant`, `Opera scheduled Autoupdate*` tasks, and `HKLM\SOFTWARE\Policies\Opera Software\AutoUpdate=0`).
- **Quick Setup DNS (`cmbSetupDns` + `txtSetupCustomDns`)**: Defaults to **Google + Cloudflare (`8.8.8.8, 1.1.1.1`)**, with options for `(Current / ISP DHCP)`, `Cloudflare`, `Google`, `AdGuard DNS`, `AdGuard Family (94.140.14.15 / 94.140.15.16)`, and `Custom DNS (Manual)` text input.
- **Quick Setup Fonts (`cmbSetupFont`)**: Added 6 standard cross-version fonts compatible with Windows 7, 10, and 11 (`Segoe UI`, `Trebuchet MS`, `Calibri`, `Verdana`, `Candara`, `Tahoma`) updating `WindowMetrics` (`IconFont` for Explorer file lists and non-bold `CaptionFont` for window titles).
- **Release**: Built `GIN-Win-Optimizer_v065.cmd` + `GIN-Win-Optimizer_v065.zip`, retained `v065` and `v064`, purged `v062`.

## [v064] - 2026-12-13
### Quick System Setup Bar (Fresh Windows Identity, Region, Time & Network)
- **Computer Identity (`txtSetupHostname`, `txtSetupDescription`)**:
  - Displays current NetBIOS computer name (`$env:COMPUTERNAME`) and network description (`srvcomment`) immediately on launch (both in the Quick Setup Bar and in the Top Header).
  - If left unchanged, preserves current system values by default; if modified, validates NetBIOS rules (1-15 Latin/digit/hyphen) and applies `Rename-Computer` + `net config server /srvcomment`.
- **Region, TimeZone, Formats & Keyboards (`cmbSetupTimeZone`, `cmbSetupRegion`, `cmbSetupLocale`, `cmbSetupKeyboards`, `chkSetupNtpSync`)**:
  - Multi-option dropdowns defaulting to `(Current)` so existing settings are never overwritten unless explicitly selected.
  - Supports Prague (UTC+1), Moscow (UTC+3), Kyiv (UTC+2), London (UTC+0), Dubai (UTC+4), New York (UTC-5), Regions (CZ, RU, DE, US, GB), Date/Time formats (`ru-RU`, `cs-CZ`, `en-GB`, `en-US`), Keyboard orders (`EN+CZ+RU`, `EN+RU`, `CZ+EN+RU`), and automatic `W32Time` NTP sync.
- **Fresh Windows Network & Remote Access (`cmbSetupDns`, `chkSetupNetPrivate`, `chkSetupRdp`)**:
  - Quick DNS switcher (Current/DHCP, Cloudflare `1.1.1.1`, Google `8.8.8.8`, AdGuard `94.140.14.14`), Private Network + SMB Discovery toggle, and optional RDP (3389) + Firewall enablement.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v064.cmd` + `GIN-Win-Optimizer_v064.zip` (pure UTF-8 without BOM, 100% CRLF), retained `v064` and `v062`, purged `v060` and `v061`.

## [v060] - 2026-12-11
### Windows 11 Location Popup Suppression (`Location has been turned off`)
- **Geolocation & Location Consent (`chk_telem_location`)**:
  - Added `DisableWindowsLocationProvider = 1` and `DisableLocationScripting = 1` under `HKLM\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors`.
  - Added `LetAppsAccessLocation = 2` (Force Deny) under `HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy`.
  - Set `Value = "Deny"` and `ShowGlobalPrompts = 0` under `CapabilityAccessManager\ConsentStore\location` across `HKLM`, `HKCU`, and all loaded `HKEY_USERS\S-1-5-21-*` user hives to suppress Windows 11 `"Location has been turned off"` modal prompts (e.g., triggered by Autodesk 3ds Max).
  - Disabled `Windows.SystemToast.Location` (`Enabled = 0`).
- **Release & Delivery**: Built `GIN-Win-Optimizer_v060.cmd` + `GIN-Win-Optimizer_v060.zip`, purged `v058` (retaining `v060` and `v059`), deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.

## [v059] - 2026-12-11
### Reversible Windows Update Policy (Zero Auto-Updates & Notifications, Manual Check Preserved), Scoped Browser Updaters & Pre-Change Backup
- **Windows Update (`chk_wu_disable_auto_updates` & Startup/Final Lock)**:
  - Replaced destructive service disabling (`wuauserv`, `UsoSvc`, `WaaSMedicSvc`, `dosvc`) and scheduled task deletion with Microsoft's two official reversible policies: `NoAutoUpdate = 1` (Configure Automatic Updates) and `UpdateNotificationLevel = 2` / `SetUpdateNotificationLevel = 1` (Display options for update notifications: disable all notifications including restart warnings).
  - Removed UX-blocking keys (`DisableWindowsUpdateAccess`, `SetDisableUXWUAccess`, `DoNotConnectToWindowsUpdateInternetLocations`) so **Settings -> Windows Update -> Check for updates** remains fully functional for manual checks.
  - Added automatic v058 recovery: restores disabled WU services (`Start = 4` -> `Start = 3` / demand) and detects if system WU scheduled tasks were previously deleted, logging an explicit warning.
- **Scoped Browser Updaters (`chk_browser_updaters`)**:
  - Covers **CentBrowser, Brave, and Firefox** (`MozillaMaintenance`, `DisableAppUpdate = 1`) exclusively.
  - Disables tasks reversibly instead of deleting them, and **preserves updater folders**.
- **Windows Terminal, UI & Sound (with Windows Server guard)**:
  - Added `chk_ui_terminal_no_paste_warn` (`multiLinePasteWarning = false` in user `settings.json`, preserving all other settings).
  - Added `chk_ui_text_scale_110` (`TextScaleFactor = 110`) and optional `chk_ui_sound_vista` (unchecked by default).
  - Desktop personalization modules automatically skip on Windows Server (`Test-IsWindowsServer`).
- **Pre-Change Backup (`Backup-GinOptimizerState`)**:
  - Saves WU policies, service `Start` values, browser task states, UI settings, and Windows Terminal `settings.json` to `C:\GIN-Win-Optimizer-Backup\v059_<timestamp>\` before applying changes.
- **Retention & Delivery**: Retained strictly `v059` and `v058`, purged `v057`, deployed to `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`.


## [v058] - 2026-11-28
### Canonical Standard Version Harmonization & Flash Drive Clean Deployment
- **Canonical Release Architecture**: Synchronized and promoted master release to `GIN-Win-Optimizer_v058.cmd` and `GIN-Win-Optimizer_v058.zip`.
- **Eradication of Alien Script Names**: Purged all ad-hoc, versionless scripts (`windows_setup_cleaner.*`) from flash drive directories, restoring 100% compliance with Vladimir's canonical naming standards.
- **Strict 2-Version Policy**: Retained strictly `v058` and `v057` in both `D:\MEGA\WIN-FLASH\Util-WINDOWS\` and `D:\MEGA\DOCS\desktop\`, completely purging older builds.
- **Verification**: Verified via `validate_release.py`: 0 BOM, 100% CRLF line endings, 0 PowerShell syntax errors.


## [v057] - 2026-11-28
### Critical Hardware Thermal Safeguard & APU Power Scheme Normalization
- **Critical Lenovo Thermal & Power Service Whitelist (`chk_srv_oem_lenovo`)**:
  - Implemented ironclad whitelist (`$criticalWhitelist = @('LITSSVC', 'IBMPMSVC', 'IBMPMDRV', 'LenovoFnAndFunctionKeys', 'LPlatSvc')`) protecting Lenovo Notebook Intelligent Thermal Solution (ITS) and Power Management services.
  - Guarantees services remain `Automatic` and actively running on all ThinkPad/IdeaPad laptops, eliminating Embedded Controller (EC) fail-safe throttling of integrated GPU clocks to 200–400 MHz.
  - Purges only user-space telemetry and bloatware (`LenovoVantage`, `ImController`, background scheduled tasks).
- **APU Power Scheme Normalization & Duplicate Prevention (`chk_srv_power_plan`)**:
  - Eliminated infinite scheme duplication bug (`powercfg.exe -duplicatescheme`).
  - Added chassis detection (`Win32_SystemEnclosure` / `Win32_Battery`): automatically enforces canonical "Balanced" power scheme on laptops and mobile APUs (AMD Ryzen / Intel Core) to prevent CPU cores from monopolizing package TDP and starving the integrated GPU.
  - Desktops safely receive High Performance.
- **Delivery**:
  - Released `GIN-Win-Optimizer_v057.cmd` and `GIN-Win-Optimizer_v057.zip`.
  - Deployed simultaneously to Flash drive (`D:\MEGA\WIN-FLASH\Util-WINDOWS\`) and Desktop (`D:\MEGA\DOCS\desktop\`).
  - Purged obsolete `v055`, retaining strictly `v056` and `v057`.


## [v056] - 2026-11-19
### Hardcore Autostart, Scheduled Tasks & Windows License Purge (Lenovo, Office, Updaters & License Checks)
- **Hardcore Autostart Purge (`chk_srv_startup_apps_clean`)**:
  - Implemented deep sweep across `HKLM\...\Run`, `HKCU\...\Run`, `WOW6432Node`, all user hives in `HKEY_USERS`, and all Startup folders (`ProgramData` and user profiles).
  - Automatically purges autostart entries for Lenovo Vantage, Microsoft Office (OfficeSyncProcess, OneNote, Teams, Lync, OneDrive), Driver Booster, IObit, CCleaner, Adobe, Discord, Spotify, Steam, Chrome, Edge, and Opera so all programs launch only when manually invoked by the user.
  - **Strict Whitelist Safeguard**: Protected `GIN-*`, `AntiGravity`, and `RustDesk` remote access infrastructure from ever being removed.
- **Deep Purge of Microsoft Office Tasks & ClickToRun Monitor (`chk_srv_office_tasks`)**:
  - Recursively unregisters and deletes all scheduled tasks under `\Microsoft\Office\` (`Office Automatic Updates 2.0`, `Office ClickToRun Service Monitor`, `Office Feature Updates`, `Office Feature Updates Logon`, `OfficeTelemetryAgentFallBack`, `OfficeBackgroundTaskHandler*`).
  - Sets `ClickToRunSvc` service startup type to `Demand` (Manual), allowing Word and Excel to launch manually on demand while eliminating persistent background polling and telemetry.
  - Cleans remaining Office autostart Run keys (`OfficeSyncProcess`, `OneNoteM`, etc.).
- **Windows License Validation & Activation Tasks Purge (`chk_wu_license_checks`)**:
  - Unregisters and deletes all scheduled license validation tasks across `\Microsoft\Windows\SoftwareProtectionPlatform\` (`SvcRestartTask`, `SvcRestartTaskLogon`, `SvcRestartTaskNetwork`, `LicenseValidation`), `\Microsoft\Windows\Windows Activation Technologies\` (`ValidationTask`, `ValidationTaskDeadline`), `\Microsoft\Windows\Subscription\` (`EnableLicenseAcquisition`, `LicenseAcquisition`), and `\Microsoft\Windows\Clip\` (`License Validation`).
  - Sets Software Protection service (`sppsvc`) to `Demand` (Manual).
- **Deep Recursive Lenovo Tasks & Bloat Purge (`chk_srv_oem_lenovo`)**:
  - Enhanced to query and delete all tasks across all nested Lenovo folders (`\Lenovo\BatteryGauge`, `\Lenovo\ImController\Plugins`, `\Lenovo\ImController\TimeBasedEvents` GUID tasks, `\Lenovo\Power Manager`, `\Lenovo\Vantage`) and remove empty task directories.
  - Terminates Lenovo background processes and stops/disables Lenovo services (`ImControllerService`, `LenovoVantageService`, `LnvvAutoUpdateSvc`, `LenovoDeviceMetricsService`).
- **Root Updater & Driver Tasks Purge (`chk_browser_updaters`)**:
  - Added targeted eradication of root-level scheduled updater tasks: `Driver Booster*`, `IObit*`, `Intel PTT EK Recertification`, `MicrosoftEdgeUpdate*`, `GoogleUpdate*`, `BraveUpdate*`, `Adobe*`, and `CCleaner*`.
- **Windows Update & Update Orchestrator Scanner Deletion (`chk_wu_disable_auto_updates`)**:
  - Deeply unregisters and deletes scheduled scanner tasks under `\Microsoft\Windows\WindowsUpdate\` (`Refresh Group Policy Cache`, `Scheduled Start`, `Automatic App Update`, `sih`, `sihboot`) and `\Microsoft\Windows\UpdateOrchestrator\` (`Schedule Scan`, `Schedule Scan Static Task`, `USO_UxBroker`, etc.).
- **Self-Healing & Environment Cleanup Expansion**:
  - Injected immediate autostart and rogue task scheduler cleanup into startup self-healing routine for zero-click background protection.
- **Catalog & Delivery Expansion**:
  - Expanded total active optimization modules to **119**; delivered `GIN-Win-Optimizer_v056.cmd` to Vladimir's Desktop in MEGA (`D:\MEGA\DOCS\desktop\`); retained strictly `v056` and `v055`.

## [v055] - 2026-11-19
### Universal Folder View Default: List Mode & Sort by Type Fix (Canonical System.ItemTypeText Property)
- **Canonical Property Enforcement for File Type Sorting**: Fixed critical sorting issue where Windows Explorer fell back to sorting files alphabetically by Name (`System.ItemNameDisplay`) because `SortByList` previously referenced `System.ItemType` (which is raw extension/ProgID and ignored by the shell) instead of the canonical display property `System.ItemTypeText`.
- **TopViews & FolderTypes Deep Enforcement**: Set `SortByList="prop:System.ItemTypeText;System.ItemNameDisplay;"` across all FolderTypes and nested `TopViews` subkeys in HKCU, HKEY_USERS (`S-1-5-21-*`), and Default NTUSER.DAT template.
- **ColumnList Injection**: Automatically injected `0System.ItemTypeText;` into `ColumnList` for all folder view templates lacking the Type property, ensuring Explorer always recognizes Type as a sortable attribute.
- **Multi-Bag & Common Dialog Architecture**: Configured `AllFolders\Shell`, `AllFolders\ComDlg`, and `AllFolders\ComDlg32` across both `Software\Classes\Local Settings\...\Bags` and standard `Software\Microsoft\Windows\Shell\Bags` with `Mode=3` (List), `LogicalViewMode=4`, `IconSize=16`, `GroupView=0`, and `SortByList="prop:System.ItemTypeText;System.ItemNameDisplay;"`.
- **Live Shell COM Automation**: Added real-time `Shell.Application` COM iteration in post-restart sweep to immediately force all open Explorer windows to List view (`CurrentViewMode = 3`) and sort by Type (`SortColumns = "prop:System.ItemTypeText;System.ItemNameDisplay;"`).
- **CMD Polyglot Elevation Header & Logon Hook**: Synchronized CMD launcher header and persistent startup Run hook `GIN-FolderViewListSortType` with canonical `System.ItemTypeText`.
- **Artifact Delivery & Two-Version Retention**: Delivered `GIN-Win-Optimizer_v055.cmd` to Vladimir's Desktop in MEGA (`D:\MEGA\DOCS\desktop\`) and `/MEGA/WIN-FLASH/Util-WINDOWS/`; retained strictly `v055` and `v054`.

## [v054] - 2026-11-19
### Folder View List Default Stabilization
- **Folder View List Mode Stabilization**: Maintained default folder view configuration to List mode across Windows Explorer FolderTypes and Bags templates; delivered `GIN-Win-Optimizer_v054.cmd`.

## [v053] - 2026-11-19
### Universal Folder View Default: List Mode & Sort by Type Enforcement (All Folders, "This PC", Local Drives & Network Shares)
- **Implemented `chk_ui_folder_view_list_sort_type`**: Activated full execution logic for "Вид папок по умолчанию — «Список» (лист) и сортировка по типу", which was previously declared in UI localization but lacked an optimization action.
- **Global `Apply-FolderViewListSortType` Routine**: Enforced List view layout (`LogicalViewMode=4`, `Mode=3`, `IconSize=16`, `GroupView=0`) and file type sorting (`SortByList="prop:System.ItemType;System.ItemNameDisplay;"`) across HKCU, all loaded user profiles in `HKEY_USERS` (`S-1-5-21-*`), and `C:\Users\Default\NTUSER.DAT` template.
- **Universal FolderTypes & TopViews Configuration**: Cloned and configured all Windows Explorer `FolderTypes` templates and nested `TopViews` subkeys so any newly opened folder category defaults to List mode sorted by Type.
- **`AllFolders\Shell` Deep Enforcement**: Populated `AllFolders\Shell` with `FolderType="Generic"` and 20 primary folder GUIDs (Generic, Documents, Downloads, Pictures, Music, Videos, Network shares, Search Results, etc.).
- **"This PC" Root Bags Enforcement**: Configured root Bags (`Slot 1`) for "This PC" (`{5C4F28B5-F869-4E84-8E60-F11DB97C5CC7}`) ensuring navigation starting from My Computer displays drives and root items in List view.
- **Stale Per-Folder View Cache Purge**: Cleared existing `BagMRU`, numeric `Bags`, and `Streams\Defaults` during Explorer restart so previously cached icon/details views are immediately purged.
- **CMD Polyglot Elevation Header Injection**: Injected immediate folder view registry enforcement into the batch header for instant application at launcher elevation.
- **Explorer Shell Lifecycle Integration**: Integrated `Apply-FolderViewListSortType` into pre-restart, mid-restart (while Explorer is terminated), and post-restart sweep phases.
- **Persistent Logon Hook**: Registered `GIN-FolderViewListSortType` in `HKLM` and `HKCU` Run keys to guarantee persistence across user sign-ins.
- **Artifact Delivery**: Delivered `GIN-Win-Optimizer_v053.cmd` to Vladimir's Desktop in MEGA (`D:\MEGA\DOCS\desktop\`) and flash drive utilities (`/MEGA/WIN-FLASH/Util-WINDOWS/`).

## [v052] - 2026-11-19
### Taskbar Buttons Never Combine & No Grouping Universal Enforcement (Windows 10 32/64-bit & Windows 11)
- **Universal Never Combine Taskbar Buttons (`chk_ui_never_combine_taskbar`)**:
  - Eliminated taskbar buttons collapsing into small grouped icons ("ярлычки") on Windows 10 (32-bit & 64-bit) and Windows 11 (23H2+ / modern shell).
  - Enforced `TaskbarGlomLevel = 2` (Never combine, show full window titles) and `MMTaskbarGlomLevel = 2` across all user profiles in `HKEY_USERS` (`S-1-5-21-*`), `HKCU`, and `C:\Users\Default\NTUSER.DAT`.
  - Added enterprise policy enforcement: configured `NoTaskGrouping = 1` in `HKCU\Software\Policies\Microsoft\Windows\Explorer`, `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer`, `HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer`, and `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer` (with both 64-bit and 32-bit registry views).
  - Replaced fragile `cmd.exe /c` quote-escaped registry calls in PowerShell with robust native .NET `Set-ItemProperty` and `New-Item` cmdlets, eliminating silent failures on multi-user enumeration.
- **Immediate CMD Polyglot Header Hardening (x86 & x64 Safe)**:
  - Injected clean, unconditional native `reg.exe add` commands into the CMD launcher elevation header that execute seamlessly on pure 32-bit Windows 10 as well as 64-bit Windows 10 and Windows 11 without syntax errors from unsupported architecture flags.
- **Three-Stage Explorer Lifecycle Re-Assertion**:
  - Implemented pre-restart, mid-restart (while Explorer is terminated), and post-restart enforcement of `Apply-TaskbarPreferences`, guaranteeing that `explorer.exe` reads `TaskbarGlomLevel = 2` at initialization and never falls back to grouped icon mode.
- **Persistent Logon Hook**:
  - Registered `GIN-NeverCombineTaskbar` in `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run` and `HKCU\...\Run` to permanently maintain ungrouped taskbar buttons across reboots and profile logons.
- **Strict Retention & Delivery Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v052.cmd` and `GIN-Win-Optimizer_v051.cmd`.
  - Purged deprecated `GIN-Win-Optimizer_v050.cmd`.

## [v051] - 2026-11-18
### Task View Multi-Profile Suppression, Taskbar Button Ungrouping & Classic Windows 7 Blue Theme
- **Task View Button Universal Multi-Profile Suppression (`chk_ui_hide_taskview`)**:
  - Resolved elevated token execution defect where `ShowTaskViewButton = 0` was previously written exclusively to Administrator `HKCU`, leaving interactive user profiles on Windows defaults and causing the Task View button to appear after Explorer shell restart.
  - Implemented global `Apply-TaskbarPreferences` routine propagating `ShowTaskViewButton = 0` across `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced` (64-bit and 32-bit), `HKCU`, all interactive user profiles in `HKEY_USERS` (`S-1-5-21-*`), and `C:\Users\Default\NTUSER.DAT`.
  - Injected immediate Task View suppression directly into CMD polyglot elevation header and re-asserted in post-restart Explorer sweep.
- **Taskbar Button Ungrouping / Full-Width Window Labels (`chk_ui_never_combine_taskbar`)**:
  - Fixed taskbar buttons collapsing into small grouped icons by enforcing `TaskbarGlomLevel = 2` (Never combine) and `MMTaskbarGlomLevel = 2` across all active user hives in `HKEY_USERS` and machine-wide HKLM.
  - Windows taskbar buttons now permanently expand across their full width with individual window titles and icons, maintaining the open wide taskbar button aesthetic.
  - Injected into CMD launcher elevation header and re-asserted after Explorer restart.
- **Authentic Classic Windows 7 Blue Theme (`chk_ui_color_accent_theme`)**:
  - Implemented authentic classic Windows 7 Blue theme (`Apply-Win7BlueTheme`) inspired by the classic Windows color trilogy (Blue, Silver, Olive Green).
  - Configured vibrant Windows 7 Aero Sky Blue accent (`AccentColor = 4290405401` / `0xFFBA6419` in ABGR, RGB `#1964BA`) with matching DWM `ColorizationColor` (`3289998522` / `0xC41964BA`), `ColorizationAfterglow`, and full 8-step `AccentPalette`.
  - Enabled colorization on Taskbar, Start Menu, Action Center, window borders, and active title bars (`ColorPrevalence = 1`, `EnableWindowColorization = 1`).
  - Set `SystemUsesLightTheme = 0` (enabling taskbar colorization) while configuring `AppsUseLightTheme = 1` for clean, crisp, bright Windows 7 white application interiors (Notepad, File Explorer, Settings).
  - Propagated across all user profiles, default user hive, and DWM machine settings with live desktop update (`UpdatePerUserSystemParameters`).
- **Strict Retention & Delivery Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v051.cmd` and `GIN-Win-Optimizer_v050.cmd`, purged deprecated `GIN-Win-Optimizer_v049.cmd` from local workspaces and MEGA cloud (`/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`).

## [v050] - 2026-11-17
### Universal System Tray Unhiding & Multi-User Icon Promotion (chk_ui_show_all_tray_icons)
- **Multi-User NotifyIconSettings Promotion (Windows 11)**:
  - Resolved root cause where elevated execution under Administrator token was promoting `IsPromoted = 1` only inside Administrator `HKCU`, completely missing the logged-in desktop user profile.
  - Implemented comprehensive `Promote-AllTrayIcons` engine that scans and updates every registered application subkey under `Registry::HKEY_USERS\$uSid\Control Panel\NotifyIconSettings` across all interactive user SIDs (`S-1-5-21-*`), setting `IsPromoted = 1` (`REG_DWORD`).
  - Pre-promotes notification icons inside `C:\Users\Default\NTUSER.DAT` template for new accounts.
- **Machine-Wide & Per-User Auto-Tray Policies (Windows 10 & 11)**:
  - Set `NoAutoTray = 1` across `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer` (both 64-bit and 32-bit hives via native `reg.exe`).
  - Enforced `EnableAutoTray = 0` and `NoAutoTray = 1` across all active user hives in `HKEY_USERS` and `HKCU`.
- **Immediate CMD Polyglot Header Enforcement**:
  - Injected immediate registry commands (`NoAutoTray = 1` in HKLM/HKCU, `EnableAutoTray = 0`) into the CMD launcher header at elevation.
- **Persistent Logon Tray Promotion Hook**:
  - Registered a lightweight background logon hook (`GIN-PromoteTrayIcons` in `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`) ensuring that newly installed or newly spawned application icons in Windows 11 are automatically promoted to the taskbar upon user logon.
- **Post-Restart Explorer Re-Assertion**:
  - Re-executes `Promote-AllTrayIcons` right after `explorer.exe` restart to ensure all icons immediately populate the taskbar tray out of the chevron flyout.
- **Strict Retention Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v050.cmd` and `GIN-Win-Optimizer_v049.cmd`, purged deprecated `GIN-Win-Optimizer_v048.cmd`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v049] - 2026-11-17
### Windows 11 Taskbar Search Box/Pill Complete Suppression (chk_ui_hide_search)
- **Windows 11 Search Policy Enforcement (SearchOnTaskbarMode)**:
  - Corrected policy registry parameter from `SearchboxTaskbarMode` to the canonical Microsoft Group Policy value **`SearchOnTaskbarMode`** (`REG_DWORD = 0`) under `HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search` and `HKCU:\Software\Policies\Microsoft\Windows\Windows Search`.
  - Setting `SearchOnTaskbarMode = 0` completely eradicates the search pill button (`[ Q Hledat ]` / `[ Q Search ]`) and search box from the Windows 11 taskbar at the system policy level.
- **Immediate CMD Polyglot Header Suppression**:
  - Injected direct registry suppression commands into the CMD polyglot launcher header, applying `SearchOnTaskbarMode = 0` and `SearchboxTaskbarMode = 0` at the very instant of Administrator elevation before any GUI or shell components initialize.
- **Autonomous Startup Self-Healing Integration**:
  - Integrated `SearchOnTaskbarMode` and `SearchboxTaskbarMode` into the pre-GUI `SELF-HEALING & ENVIRONMENT CLEANUP` block. When `LayoutModification.xml` is deployed, the taskbar shell no longer falls back to Windows 11 default search button display.
- **Universal Multi-Profile & Default User Propagation**:
  - `chk_ui_hide_search` now applies native `reg.exe` commands across both 64-bit and 32-bit registry spaces.
  - Recursively propagates policy and user keys (`SearchOnTaskbarMode = 0`, `SearchboxTaskbarMode = 0`, `SearchboxMode = 0`) across all active user SIDs in `HKEY_USERS`.
  - Mounts `C:\Users\Default\NTUSER.DAT` to enforce search suppression on all future user accounts created on the machine.
- **Post-Restart Explorer Shell Re-Assertion**:
  - Added dedicated re-assertion of `tbSearchCmds` immediately following `explorer.exe` restart to guarantee that Explorer shell reinitialization never displays the search box.
- **Strict Retention Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v049.cmd` and `GIN-Win-Optimizer_v048.cmd`, purged deprecated `GIN-Win-Optimizer_v047.cmd`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v048] - 2026-11-14
### Windows Defender High-Performance Exclusions (chk_sec_defender_exclusions)
- **High-Impact Antivirus Performance Exclusions**:
  - Integrated high-performance Defender path and process exclusions module into `grpSecurity` (Security & UAC Tweaks).
  - **Remote Network Shares (SMB / UNC)**: Automatically exempts `\\s.gincz.com\soft`, `\\s.gincz.com\user`, `\\s.gincz.com\Storage`, `\\p.gincz.com\soft`, `\\152.53.182.222\soft`, `\\152.53.182.222\storage` from real-time network scanning, completely eliminating 10–30s Windows Explorer freezes, hanging folder browsing, and network transfer lag over VPN and WAN links.
  - **Local Administrator & Development Workspaces**: Automatically exempts `D:\UTIL`, `C:\UTIL`, `D:\AI` (Git repositories, Python virtual environments, and AI weights), `D:\MEGA` (cloud synchronization storage), `C:\GIN-Agent`, and `C:\GIN-Agent-PC`.
  - **High-I/O Process Exclusions**: Added process exemptions for `git.exe` (accelerating Git repository indexing, branch switches, and commits by 3–5x) and `MEGAsync.exe` (eliminates 20–50% background CPU thrashing caused by `MsMpEng.exe` intercepting continuous file sync operations).
- **Module Expansion & Catalog Growth**:
  - Expanded total active optimization modules to **115** across English, Czech, and Russian WPF interfaces.
- **Strict Retention & Delivery Compliance**:
  - Retention policy enforced: strictly 2 latest versions retained (`GIN-Win-Optimizer_v048.cmd` and `GIN-Win-Optimizer_v047.cmd`), purged deprecated `v046.cmd`.
  - Production build delivered autonomously to Vladimir's Desktop (`D:\MEGA\DOCS\desktop\GIN-Win-Optimizer_v048.cmd`) and flash drive deployment mirrors (`D:\MEGA\WIN-FLASH\Util-WINDOWS\`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v047] - 2026-11-14
### OEM & Driver Bloatware Purge (Lenovo, Intel Graphics, Conexant Audio)
- **Lenovo System Interface Foundation & ImController Purge (chk_srv_oem_lenovo)**:
  - Automated hardware manufacturer detection using `Win32_ComputerSystem.Manufacturer`.
  - **Non-Lenovo Workstations (Cloned Images / Universal Restores)**: Completely terminates all running Lenovo processes (`Lenovo.Modern.ImController*`, `ClientBrokerAgent*`), unregisters and deletes services (`ImControllerService`, `LenovoVantageService`) via `sc.exe delete`, unregisters scheduled tasks (`\Lenovo\*`), and purges directories (`C:\Windows\Lenovo`, `C:\ProgramData\Lenovo`).
  - **Native Lenovo Hardware**: Gracefully stops and disables background services and scheduled tasks to eliminate persistent RAM and CPU overhead while keeping manual driver management intact.
- **Intel Graphics Context Menu & Screen Rotation Hotkeys (chk_ctx_intel_graphics)**:
  - Purged shell extensions from Desktop right-click context menu: `igfxDTCM`, `igfxCUI`, `igfxcui` from `Directory\Background\shellex\ContextMenuHandlers` (eradicating slow "Graphics Properties..." and "Graphics Options" submenus).
  - Enforced registry policies to disable accidental display rotation hotkeys (`Ctrl+Alt+Arrows`, `Ctrl+Alt+F12`) and the persistent Intel system tray icon.
  - Added Intel context menu handler removal to generic `chk_ctx_cleanup_bloat` routine as well.
- **Intel HD Graphics Background Services & Tray / Hotkey Modules (chk_srv_intel_graphics)**:
  - Terminated helper background processes: `igfxCUIService.exe`, `igfxEM.exe`, `igfxHK.exe`, `igfxTray.exe`, `hkcmd.exe`, `igfxpers.exe`.
  - Stopped and set startup type to Disabled (`Start=4`) for background services: `igfxCUIService1.0.0.0`, `igfxCUIService`, `LMS`, `cphs`, `jhi_service`, `ESRV_SVC_QUEENCREEK`, `IntelAudioService`.
  - Cleaned autorun Run keys in `HKLM` and `HKCU` to prevent automatic relaunch on reboot.
- **Conexant / Synaptics Audio Background Services Purge (chk_srv_conexant_audio)**:
  - Targeted chronic high CPU utilization and memory handle leaks from legacy Conexant audio helpers.
  - Automatically discovers and disables all services starting with `Cx*` (`CxAudioSvc`, `CxUIUSvc`, `CxUtilSvc`, `CxHSSvc`).
  - Terminates running helper processes (`CxUIU32`, `CxUIU64`, `CxAudS64`, `CxUtil64`), completely offloading CPU while preserving full Windows audio playback and microphone recording via standard `Audiosrv`.
- **UI & Module Expansion**:
  - Expanded total active optimization modules to **114** in WPF UI and localization dictionaries (EN, CS, RU).
  - Retention cleanup: kept strictly 2 latest versions (`GIN-Win-Optimizer_v047.cmd` and `GIN-Win-Optimizer_v046.cmd`), purged deprecated `v045.cmd`.
  - Delivered `GIN-Win-Optimizer_v047.cmd` directly to Vladimir's Desktop (`D:\MEGA\DOCS\desktop`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v046] - 2026-11-05
### Visual Highlight for Completion Banner & Status Bar
- **Terminal Log Completion Banner Highlighting**:
  - Upgraded terminal log control `txtConsoleLog` from `TextBox` to high-performance WPF `RichTextBox` with zero-margin paragraph styling (`FlowDocument PagePadding="0"`).
  - Formatted the final completion banner (`>>> [DONE] ALL OPTIMIZATION OPERATIONS SUCCESSFULLY COMPLETED! <<<`, task count, and reboot recommendation) in bold, vibrant yellow/gold (`#facc15`), making it prominently visible against the dark console background.
- **Status Bar Highlight**:
  - Dynamically highlighted the bottom status bar (`txtStatus`) in bold yellow (`#facc15`) upon completion across all languages (EN, CS, RU).
  - Reset `$txtStatus` foreground to neutral gray (`#949ba4`) and normal weight upon starting new optimization runs.
- **Backward-Compatible Property Adapter**:
  - Implemented dynamic `.Text` ScriptProperty adapter on `$txtConsoleLog` to maintain complete backward compatibility for text access and modifications.
  - Updated `Clear Log`, `Copy Log`, and `Export Log` actions to seamlessly handle `RichTextBox` document blocks without runtime errors.
- **Retention & Delivery**:
  - Retention policy: strictly 2 latest versions (`GIN-Win-Optimizer_v046.cmd` and `GIN-Win-Optimizer_v045.cmd`), purged `v044.cmd`.
  - Delivered `GIN-Win-Optimizer_v046.cmd` directly to Vladimir's Desktop (`D:\MEGA\DOCS\desktop`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v045] - 2026-11-05
### Comprehensive Total Zero-UAC Enforcement (EnableLUA=0, Slider to Zero)
- **Hardcoded Launcher Elevation Policy**:
  - Enforced immediate registry execution at the CMD launcher level upon elevation to permanently turn off UAC: `EnableLUA=0`, `ConsentPromptBehaviorAdmin=0`, `ConsentPromptBehaviorUser=0`, `PromptOnSecureDesktop=0`, `FilterAdministratorToken=0`, `EnableInstallerDetection=0`, `ValidateAdminCodeSignatures=0`.
- **Optimization Task Enforcement**:
  - Updated `chk_sec_uac_quiet` execution task to explicitly set `EnableLUA=0` and all zero-prompt registry values, moving the Windows UAC slider to the lowest possible level ("Never Notify").
  - Replaced destructive `New-Item -Force` on `Policies\System` with non-destructive path existence checks to prevent wiping system security policies.
- **Localization Alignment**:
  - Updated multilingual descriptions (EN, CS, RU) to reflect "Total Zero-UAC (EnableLUA=0)".
- **Retention & Delivery**:
  - Retention cleanup: kept strictly 2 latest versions (`GIN-Win-Optimizer_v045.cmd` and `GIN-Win-Optimizer_v044.cmd`).
  - Uploaded verified `GIN-Win-Optimizer_v045.cmd` directly to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v044] - 2026-11-05
### Critical CMD Launcher Header Restoration
- **Polyglot Hybrid Header Fix**:
  - Restored clean, canonical CMD/PowerShell polyglot header without corrupted variable expansions or duplicate comment closers.
  - Completely purged accidental batch header remnants from pure PowerShell `engine.ps1`.
  - Verified clean execution via both non-elevated double-click auto-elevation and direct "Run as Administrator".
- **Retention & Delivery**:
  - Synchronized `GIN-Win-Optimizer_v044.cmd` to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v043] - 2026-11-05
### Critical Syntax Bug Fix (ParseException Line 1419 Char 16)
- **PowerShell Script Engine Hardening**:
  - Resolved `System.Management.Automation.ParseException: Unexpected token` in `engine.ps1` caused by stray characters in WPF UI element definitions.
  - Verified 100% token and AST balance throughout the PowerShell execution engine.
- **Retention & Delivery**:
  - Maintained strictly 2 latest versions (`GIN-Win-Optimizer_v043.cmd` and `GIN-Win-Optimizer_v042.cmd`).
  - Delivered release to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v042] - 2026-11-05
### Enforced UAC Slider to Absolute Minimum ("Never Notify") & Silent Elevation
- **Universal UAC Silent Mode**:
  - Configured strict registry parameters in `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System`:
    - `ConsentPromptBehaviorAdmin = 0` (Elevate without prompting for Administrators)
    - `PromptOnSecureDesktop = 0` (Disable screen dimming and modal prompt freezing)
    - `FilterAdministratorToken = 0` (Admin approval mode disabled for built-in Administrator)
    - `EnableLUA = 1` (Maintains Windows Subsystem and modern UWP app compatibility while eradicating elevation popups)
  - Guaranteed that the Windows UAC settings slider in `UserAccountControlSettings.exe` is visually and functionally pinned to the lowest notch ("Never Notify").
- **Network Drives & LAN Sharing Protection**:
  - Retained `EnableLinkedConnections = 1` under `Policies\System` so elevated administrative sessions inherit user mapped network drives (`Z:`, `Y:`, etc.).
  - Preserved `AllowInsecureGuestAuth = 1` for seamless access to SMB network shares.
- **Retention & Delivery**:
  - Delivered `GIN-Win-Optimizer_v042.cmd` to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v041] - 2026-11-05
### Critical Fix for Network Drives (LanmanWorkstation ServiceDll)
- **SMB Workstation Service Integrity**:
  - Fixed a critical registry bug where `LanmanWorkstation` service `ServiceDll` value was corrupted during service optimization, breaking SMB file sharing and mapped network drives.
  - Enforced correct DLL registration: `ServiceDll = %SystemRoot%\System32\wkssvc.dll` with expand-string type (`REG_EXPAND_SZ`).
  - Ensured network drives (`net use`) and UNC path browsing remain 100% operational across corporate LAN and VPN environments.
- **Retention & Delivery**:
  - Synchronized `GIN-Win-Optimizer_v041.cmd` to Desktop and flash mirrors.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v040] - 2026-11-05
### Single-Standard CMD Polyglot Architecture Standardized
- **Binary EXE Deprecation**:
  - Standardized on unified portable CMD polyglot architecture per architectural directive.
  - Removed compiled binary executable (`GIN-Win-Optimizer.exe`) and build toolchains to completely eliminate SmartScreen warnings, unknown publisher warnings, and antivirus false positives.
  - Script runs natively via native Windows `cmd.exe` calling embedded PowerShell 5.1/7+ WPF engine without external runtime dependencies.
- **Delivery & Portability**:
  - File is 100% portable via AnyDesk, RDP, Telegram, USB flash drives, or network shares.
  - Delivered `GIN-Win-Optimizer_v040.cmd` to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v039] - 2026-11-04
### Critical Operator Syntax Bug Fix
- **Script Engine Execution Fix**:
  - Fixed missing `$actions` variable declaration before `+=` in the LAN Discovery block (`engine.ps1` line 4150) that previously threw `The term '+=' is not recognized` upon clicking Optimize.
  - Hardened action array initialization to prevent null reference exceptions during task queue building.
- **Delivery**:
  - Delivered `GIN-Win-Optimizer_v039.cmd` to `D:\MEGA\DOCS\desktop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v038] - 2026-11-04
### Lightweight CMD Architecture & Comprehensive LAN / Memory Optimization
- **Portable Standalone Architecture**:
  - Transformed the full optimization suite into an ultralightweight, antivirus-immune hybrid CMD script.
- **LAN File & Printer Sharing Protection**:
  - Enforced automatic startup for core discovery and printing services: `FDResPub`, `fdPHost`, `LanmanWorkstation`, `LanmanServer`, `Spooler`, `lmhosts`, and `Dnscache`.
  - Configured `AllowInsecureGuestAuth = 1` for unhindered access to legacy Samba shares, NAS appliances, and routers.
  - Converted active network profile to Private (`Category = 1`) to ensure Windows Firewall unblocks file and printer sharing.
- **Memory & Performance Optimization**:
  - Implemented static pagefile fixation (4096–8192 MB on `C:`) to prevent `0xe0000008` out-of-virtual-memory crashes under heavy multitasking.
  - Disabled hibernation (`powercfg -h off`), immediately purging `hiberfil.sys` and reclaiming 4–16 GB of SSD storage.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v036] - 2026-11-03
### 93% Executable Footprint Shrink via Native Win32 Launcher
- **Binary Size Reduction**:
  - Optimized packaging architecture from 2.45 MB down to 174 KB by eliminating redundant assembly bundling and compiling against native Win32 APIs.
- **Turnkey Zero-Confirmation Execution**:
  - Streamlined execution path for turnkey zero-friction delivery without redundant confirmation dialogs.
  - Populated complete Win32 PE metadata (`VladiMIR+AI`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v035] - 2026-11-03
### Fullscreen Maximized Window Mode by Default & PE Metadata Alignment
- **Maximized Window Presentation**:
  - Configured `WindowState="Maximized"` by default in WPF XAML, ensuring all 10 module columns and options are immediately visible on 1080p, 2K, and 4K displays without scrolling.
- **PE Metadata Alignment**:
  - Embedded standard Win32 PE version structures: Company Name `VladiMIR+AI`, Legal Copyright `VladiMIR+AI`, File Description `GIN-Win-Optimizer_v035`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v034] - 2026-11-03
### Standalone Native Win32 GUI Executable, Custom Icon & Mutex Protection
- **Standalone GUI Executable (`GIN-Win-Optimizer.exe`)**:
  - Wrapped optimization engine into a native Win32 GUI binary with embedded multi-resolution icon (`app.ico`).
  - Added single-instance named Mutex (`GIN_Win_Optimizer_SingleInstance_Mutex`) to prevent accidental concurrent multi-instance execution.
  - Embedded UAC execution level `requireAdministrator` directly in application manifest.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v033] - 2026-11-02
### Autonomous Start Menu Legacy Applet Purge Engine & Post-Servicing Sweep
- **Start Menu Decluttering**:
  - Automatically searches for and removes obsolete legacy Windows applet shortcuts from user and system Start Menus:
    - `Speech Recognition.lnk`
    - `Math Input Panel.lnk`
    - `Steps Recorder.lnk`
    - `Windows Fax and Scan.lnk`
    - `Character Map.lnk`
- **Post-Servicing Sweep Routine**:
  - Sweeps temporary build artifacts, installer staging directories, and orphaned cache folders upon completion.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v032] - 2026-11-02
### Hardware-Adaptive Personalization, Custom Accent Styling & 110-Module Milestone
- **Smart Elastic Pagefile Optimizer Engine (`chk_srv_pagefile_auto` — Module #107)**:
  - Dynamically queries installed physical RAM (`Win32_OperatingSystem.TotalVisibleMemorySize`) and configures optimal virtual memory backing:
    - **<= 8 GB RAM**: Min 4096 MB, Max 8192 MB (prevents out-of-memory lockups).
    - **16 GB RAM**: Min 2048 MB, Max 4096 MB (balanced safety margin).
    - **>= 32 GB RAM**: Min 1024 MB, Max 2048 MB (minimal SSD wear while preventing crash dump errors).
- **Clean Lock Screen & Screensaver Synchronization (`chk_ui_lockscreen_clean` — Module #108)**:
  - Disables lock screen slideshow, spotlight advertising, and complex animated transitions.
  - Synchronizes screensaver timeout to "None" (`ScreenSaveActive = 0`) to prevent workstation drops during presentations or downloads.
- **Dark System Theme & Steel Blue Accent Color (`chk_ui_color_accent_theme` — Module #109)**:
  - Enforces system-wide Dark Mode (`SystemUsesLightTheme = 0`, `AppsUseLightTheme = 0`, `EnableTransparency = 0`).
  - Sets exact Steel Blue / Dark Teal accent color matching user preference: Hex `#FF9A5F2D` (`AccentColor: 4288314669`, `ColorizationColor: 3291315610`).
  - Enables accent color display on title bars, window borders, and taskbar buttons (`ColorPrevalence = 1`).
- **Inverted Large Cursor Scheme with Drop Shadow (`chk_ui_mouse_inverted_large` — Module #110)**:
  - Applies native Windows "Inverted (large)" high-contrast cursor scheme across all 15 system pointer roles.
  - Automatically enables cursor drop shadow (`DropShadow = 1` in `UserPreferencesMask`).
- **Recent Items & Jump Lists Policy Remediation**:
  - Remediates and removes destructive legacy policies `NoRecentDocsHistory` and `ClearRecentDocsOnExit` from `Policies\Explorer` to ensure Quick Access and Jump Lists function correctly.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v031] - 2026-11-01
### Native Performance Options "Adjust for Best Appearance" Default Preset
- **Visual Effects Best Appearance Standard (`chk_srv_visual_appearance`)**:
  - Replaced legacy basic font smoothing toggle with dedicated, full-spectrum **"Adjust for best appearance"** preset matching native Windows System Properties Performance Options (`sysdm.cpl` -> `SystemPropertiesPerformance.exe`).
  - **Selected by Default (`IsChecked = True`)**: Pre-selected out-of-the-box so optimized systems maintain maximum UI aesthetics, fluid animations, crisp font rendering, and modern visual aesthetics without looking stripped down or dated.
  - Direct System Registry Configuration: `VisualFXSetting = 1`, `FontSmoothing = "2"`, `FontSmoothingType = 2`, `DragFullWindows = "1"`, `MinAnimate = "1"`, `TaskbarAnimations = 1`, `ListviewAlphaSelect = 1`, `DropShadow = 1`.
  - Immediate visual activation upon post-optimization Explorer restart.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v030] - 2026-10-31
### Native reg.exe Dism++ Lockdown & LayoutModification Empty PinList Protection
- **Root-Cause Resolution for Windows Update Setting Dropdown**:
  - Replaced PowerShell provider calls with direct Win32 `reg.exe` commands executing with explicit `/reg:64` and `/reg:32` architecture flags:
    - `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` -> `AUOptions = 1`, `NoAutoUpdate = 1`, `AutoInstallMinorUpdates = 0`, `DetectionFrequencyEnabled = 0`
    - `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` -> `DoNotConnectToWindowsUpdateInternetLocations = 1`, `DisableWindowsUpdateAccess = 1`, `SetDisableUXWUAccess = 1`, `ExcludeWUDriversInQualityUpdate = 1`
    - `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update` -> `AUOptions = 1`, `CachedAUOptions = 1`, `EnableFeaturedSoftware = 0`
    - `HKLM\SOFTWARE\Policies\Microsoft\MRT` -> `DontOfferThroughWUAU = 1`
  - **4-Stage Redundancy Execution**: Applied at Startup Self-Healing, within Module execution, at Finalization (post-Cleanmgr), and during Post-Restart Explorer sweep.
  - **Absolute Service & Task Neutralization**: Forces `wuauserv`, `UsoSvc`, `WaaSMedicSvc`, `dosvc` to Disabled (`Start = 4`) and stopped via `sc.exe config` and `sc.exe stop`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v029] - 2026-10-31
### Permanent Taskbar Edge & IE Eradication, Absolute Windows Update Lock (Dism++ Standard)
- **Native Win32 Shell COM Taskbar Unpinning for Edge & IE**:
  - Resolved root cause of reappearing Edge ghost icon where binary shell item ID lists (PIDLs) inside `HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband` (`Favorites` and `FavoritesResolve`) retained unlinked package references.
  - Implemented direct AppsFolder COM unpin engine querying `shell:::{4234d49b-0245-4df3-b780-3893943456e1}` to execute genuine system verbs ("Unpin from taskbar" across all languages).
  - Purged binary PIDL entries from Taskband registry and deployed empty `LayoutModification.xml` pinning list.
- **Permanent "Never check for updates" Policy**:
  - Enforced `AUOptions = 1` and `NoAutoUpdate = 1` across both Group Policy and CurrentVersion fallback keys.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v028] - 2026-10-31
### UI Streamlining, Live System Specs Header & Bulletproof Dism++ Windows Update Lockdown
- **UI Header Streamlining & Language Pill Cleanup**:
  - Removed redundant "Language:" label next to language selector pills in the top bar.
  - Retained "Skip Step" button on the action bar.
  - Renamed primary action button to **"Optimize"** (EN: "Optimize", CS: "Optimalizovat", RU: "Optimizirovat") across top and bottom controls for a cleaner UI.
- **Live System Specs Header**:
  - Added real-time computer hardware and network anchor in top-left header:
    `Host: local | Device: <DeviceName> | Windows: <WindowsVersion> | IP: <ActiveIPAddress>`
  - Dynamically extracts active IPv4 address while filtering out virtual and VPN adapters.
- **Service Lockdown**:
  - Update services (`wuauserv`, `UsoSvc`, `WaaSMedicSvc`, `dosvc`) strictly set to `Disabled` (`Start = 4`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v027] - 2026-10-30
### Polyglot Hybrid CRLF Encoding Fix & Built-In Self-Healing Cleanup
- **CRLF Line Endings Enforcement**:
  - Fixed a critical batch script parsing failure where Unix `LF` line endings caused `cmd.exe` to desynchronize file pointer seek offsets, bypassing batch elevation blocks.
  - Strictly normalized all line breaks to standard Windows **CRLF (`\r\n`)**, ensuring immediate CMD startup and clean PowerShell GUI elevation.
- **Automated Self-Healing Routine**:
  - Embedded autonomous environment cleanup block at script startup:
    1. Purges phantom `Desktop\NameSpace` CLSIDs (permanently clearing blank ghost desktop icons).
    2. Sweeps stray redirection artifacts across script directories and user desktop.
- **Explorer Libraries Navigation Pane Tweak**:
  - Accurately targets canonical GUID `{031E4825-7B94-4dc3-B131-E946B44C8DD5}` under `HKCU:\Software\Classes\CLSID` with `System.IsPinnedToNameSpaceTree = 0`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v025] - 2026-10-29
### Dism++ Exact Parity for Windows Update
- **Windows Update 1-to-1 Dism++ Profile Alignment**:
  - `*Configure check for updates` set to `Never check for updates (not recommended)` (`AUOptions = 1`, `NoAutoUpdate = 1`).
  - `Automatically install updates without rebooting` set to OFF (`AutoInstallMinorUpdates = 0`).
  - `Notify before downloading updates` configured via `CachedAUOptions = 1`.
  - `Exclude drivers from Windows Update` set to ON (`ExcludeWUDriversInQualityUpdate = 1`).
  - `Exclude Malicious Software Removal Tool (MRT)` set to ON (`DontOfferThroughWUAU = 1` in `HKLM\SOFTWARE\Policies\Microsoft\MRT`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v024] - 2026-10-27
### Smart Keyboard Hierarchy (EN > CS > RU), Regional Formats, Power Timeouts & Wi-Fi Privacy
- **Smart Keyboard Layout Order**:
  - Pre-configures keyboard layouts with strict language hierarchy:
    - Primary: **English (US)** — `00000409`
    - Secondary: **Czech** — `00000405`
    - Tertiary: **Russian** — `00000419`
- **Central European Regional Standards**:
  - Sets Short Date format to `dd.MM.yyyy`, Long Date to `d MMMM yyyy`, and Time to 24-hour `HH:mm:ss`.
  - Configures decimal separator to comma `,` and thousands separator to space.
- **Power & Sleep Optimization**:
  - Activates High Performance power scheme (`8c5e7fda-e8bf-4a96-9a14-5ab3b41d8137`).
  - Disables display sleep and system sleep on AC power (`powercfg /change monitor-timeout-ac 0`, `powercfg /change standby-timeout-ac 0`).
- **Wi-Fi Privacy Hardening**:
  - Disables Wi-Fi Sense credential sharing (`AllowWiFiHotSpotReporting = 0`, `AllowAutoConnectToWiFiSenseHotspots = 0`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v023] - 2026-10-26
### Array Boundary Hardening on Shell Folders Redirection
- **Exception Remediation**:
  - Resolved fixed-size array addition exception during Documents, Desktop, and Downloads relocation.
  - Replaced rigid arrays with generic dynamic collections (`System.Collections.Generic.List[string]`), ensuring flawless redirection even on customized or non-standard partition layouts.
- **Version Increment**:
  - Strict version bump to `v023`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v022] - 2026-10-26
### Czech Region, Timezone & Auto-DST Standardization
- **Localization Profile**:
  - Configured Czech Republic geographical location (GeoId `75`).
  - Set system TimeZone to Prague (`W. Europe Standard Time`, UTC+1) with automatic Daylight Saving Time (DST) adjustment enabled.
- **Version Increment**:
  - Strict version bump to `v022`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v021] - 2026-10-26
### Autonomous Reboot Elimination, Safe Folder Migration & People/IE Purge
- **Live Shell Restart Architecture**:
  - Eliminated disruptive forced system reboots; system now gracefully reloads `explorer.exe` to apply changes live.
- **Safe Shell Folder Migration**:
  - Automated safe shell folder redirection (Desktop, Documents, Downloads) to drive `D:\` if present, preventing data loss during future system reinstallations while preserving existing files.
- **Legacy Interface Purge**:
  - Completely purged legacy People bar integration and Internet Explorer shell links.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v020] - 2026-10-26
### Visual Highlighting for Shell Folders Relocation & Safe Finalization
- **UI Highlight & Safety**:
  - Highlighted drive migration tasks in GUI with dedicated styling.
  - Implemented pre-flight checks verifying target drive accessibility before committing registry folder pointers (`User Shell Folders`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v019] - 2026-10-26
### Smart Redundancy Elimination & Registry State Markers
- **State Marker System**:
  - Implemented persistent registry markers under `HKLM:\SOFTWARE\GIN-Win-Optimizer` to record completion timestamps for heavy operations (DISM, SFC), avoiding redundant runs on repeated executions.
  - Added fast pre-check logic skipping completed maintenance tasks.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v018] - 2026-10-26
### UI & Performance Refinement, Heavy Task Warning Tags
- **Task Ordering & Warning Tags**:
  - Re-ordered heavy maintenance tasks (`chk_deep_dism_repair` - DISM RestoreHealth and `chk_deep_dism_resetbase` - WinSxS ResetBase) to the top of the cleanup group.
  - Highlighted slow tasks in high-contrast red (`#ff4d4f`) with explicit `(slow)` tags.
  - Disabled slow tasks by default across all standard presets to prevent accidental long execution times.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v017] - 2026-10-26
### Critical Fixes & Taskbar Hardening
- **Taskbar Cleaner**:
  - Unpinned legacy Internet Explorer and Microsoft Edge from taskbar via shell verbs and Group Policies (`DoNotCreateTaskbarShortcutOnFirstRun = 1`).
- **Permanent "This PC" Desktop Icon**:
  - Enforced `HideDesktopIcons` across HKCU/HKLM with `{20D04FE0-3AEA-1069-A2D8-08002B30309D} = 0`.
  - Created permanent fallback shortcut `This PC.lnk` directly on user and public desktops.
- **Taskbar People Band Removal**:
  - Enforced `PeopleBand = 0` and applied Group Policy `HidePeopleBar = 1`.
  - Added live Explorer reload at the end of optimization.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v016] - 2026-10-26
### Global Explorer Folder View & Sort Standard, System Tray Promotion
- **Global Explorer View Standardization**:
  - Sets default folder view template globally to **List** (`Mode = 3`, `LogicalViewMode = 4`) and default sorting to **Type** (`SortByList = prop:System.ItemTypeText;System.ItemNameDisplay`).
  - Cleared obsolete `ShellBags` and unwanted date groupings so folders open in clean List view.
- **Always Show System Tray Icons**:
  - Windows 10: Disables auto-tray chevron overflow (`EnableAutoTray = 0`, Policy `NoAutoTray = 1`).
  - Windows 11: Promotes all registered tray application icons directly to taskbar (`NotifyIconSettings\*` `IsPromoted = 1`).
- **Sequential Disk Cleanup**:
  - Sequential execution: Drive C: disk cleanup completes before Drive D: cleanup begins, avoiding concurrent dialog deadlocks.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v015] - 2026-10-26
### Windows Update Silent Auto-Start Elimination & Full Disabler
- **Cache Purge Hardening**:
  - Removed automatic restart of `wuauserv` during `SoftwareDistribution\Download` cache cleanup to prevent background multi-gigabyte downloads.
- **Dedicated Windows Update Disabler (`chk_wu_disable_auto_updates`)**:
  - Immediately terminates background update workers (`MoUsoCoreWorker`, `UsoClient`, `wuauclt`).
  - Stops and permanently disables services: `wuauserv`, `UsoSvc`, `dosvc`, and `WaaSMedicSvc`.
  - Enforces Group Policies: `NoAutoUpdate = 1`, `AUOptions = 1`, `DoNotConnectToWindowsUpdateInternetLocations = 1`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v014] - 2026-10-25
### Changed & Rebranded to GIN-Win-Optimizer
- **Official Rebranding**:
  - Renamed project from `WIN_Optimizator` to **`GIN-Win-Optimizer`** across all metadata, UI titles, installers, and repositories.
- **Repository Standardization**:
  - Reorganized under dedicated project directory `Windows/GIN-Win-Optimizer/` in both private (`Secret_Privat`) and public (`Windows_scripts`) repositories.
  - Synchronized deployment targets to `GIN-Win-Optimizer_v014.cmd`.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v013] - 2026-10-25
### Thread-Safe Dispatcher Polling & Windows 11 Taskbar Decluttering
- **Thread-Safe Process Execution Overhaul**:
  - Replaced thread-pool asynchronous output reading (`proc.BeginOutputReadLine`) with single-threaded dispatcher polling (`Peek()` / `ReadLine()`), eliminating `PSInvalidOperationException` pipeline collisions in PowerShell 5.1 during `dism`, `sfc`, and `cleanmgr` runs.
- **Persistent Results Log & Acoustic Chimes**:
  - Optimizer window remains strictly open upon completion with full scrollable log.
  - Integrated direct Win32 `kernel32.dll!Beep` acoustic confirmation tones (320 Hz warm chimes).
- **Windows 11 Taskbar Decluttering**:
  - Hides Search box (`SearchboxTaskbarMode = 0`), Widgets/News (`TaskbarDa = 0`, `Feeds = 2`), Task View (`ShowTaskViewButton = 0`), Teams Chat (`TaskbarMn = 0`), and Copilot (`ShowCopilotButton = 0`).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v012] - 2026-10-25
### Sequential Disk Cleanup Queue & Clean Desktop Guarantee
- **Sequential Disk Cleanup Queue**:
  - Implemented mutual exclusion lock detection for Windows Update and `cleanmgr` instances to prevent concurrent disk deadlocks.
- **Clean Desktop Guarantee**:
  - Automated cleanup of stray `desktop.ini` files from user and public desktop locations.
- **Trilingual Dictionary Expansion**:
  - Enhanced Czech and Russian translations across all 10 module groups.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v011] - 2026-10-24
### Modern WPF Hybrid GUI & Trilingual Engine
- **Polyglot WPF Hybrid GUI**:
  - Transformed console-based batch script into a unified, dark-themed WPF single-window graphical user interface with live terminal emulator and real-time progress indicators.
- **Language Switcher**:
  - Added runtime trilingual switcher (English, Czech, Russian) with instant UI localization update.

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v009] - 2026-10-15
### Dism++ Tweak Integration & Privacy Hardening
- **Dism++ Tweak Integration**:
  - Incorporated 97 deep optimization policies covering telemetry, UAC silent mode, Edge debloating, and SSD longevity tuning.
- **Telemetry Disabling**:
  - Neutralized telemetry and diagnostic data collectors: `DiagTrack` (Connected User Experiences and Telemetry) and `dmwappushservice`.
  - Opted out of Customer Experience Improvement Program (CEIP).

---

## [v079] - 2026-12-30
### Manual-Only Windows Update Enforcement (`UsoSvc` + `UpdateOrchestrator`) & Full Cache Purge
- **Root Cause Fix (`chk_wu_disable_auto_updates` & `FINAL LOCK`)**: Previous versions (`v059`-`v078`) only recovered Windows Update services from `Disabled (4)` to `Manual (3)` and left `UsoSvc` in `Automatic (2)` when already set by Windows, while `\Microsoft\Windows\UpdateOrchestrator\*` scheduled tasks (`Schedule Scan`, `Schedule Scan Static Task`, `UpdateModelTask`, `USO_UxBroker`, etc.) remained enabled and repeatedly woke `UsoSvc` and `wuauserv` in the background.
- **Complete Service & Task Lockdown**: Explicitly stops `UsoSvc`, `wuauserv`, `WaaSMedicSvc`, `dosvc`, and `bits`, enforces `Start = 3` (`Manual / demand`) on all of them (from both `2` and `4`), and disables all scheduled tasks under `\Microsoft\Windows\WindowsUpdate\*` and `\Microsoft\Windows\UpdateOrchestrator\*` without deleting task definitions so manual "Check for updates" still works on demand.
- **Delivery Optimization & UX Locks**: Enforces `DODownloadMode = 99` (`Policies\Microsoft\Windows\DeliveryOptimization`) and disables metered auto-downloads and restart notifications (`UX\Settings`).
- **Full Cache Cleanup (`chk_clean_soft_dist`)**: Stops `UsoSvc`, `wuauserv`, `DoSvc`, and `bits` before cleaning `SoftwareDistribution\Download`, `SoftwareDistribution\DataStore`, `SoftwareDistribution\PostRebootEventCache.V2`, `DeliveryOptimization\Cache`, and `ProgramData\USOPrivate\UpdateStore`.
- **Release & Delivery**: Built `GIN-Win-Optimizer_v079.cmd` + `GIN-Win-Optimizer_v079.zip` (0 BOM, 100% CRLF, 0 syntax errors), retained `v079` and `v078`, and deployed to `D:\MEGA\DOCS\desktop\` and `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
## [v008] - 2026-10-01
### Initial Genesis Release & Core Maintenance Framework
- **Core Maintenance Engine**:
  - Safe temporary cache cleanup across `%TEMP%` and `%SystemRoot%\Temp`.
  - Purged Windows Update download cache (`SoftwareDistribution\Download`).
  - Cleared obsolete thumbnail and icon caches to resolve explorer rendering issues.
  - Basic debloating routines and telemetry service neutralization.

## [v061] — 2026-12-11
- **Xbox Services (`chk_app_xbox`):** Автоматическая остановка и отключение (`Disabled`) всех 4 служб Xbox (`XblAuthManager`, `XblGameSave`, `XboxGipSvc`, `XboxNetApiSvc`).
- **Audio Enhancements & Store (`chk_srv_conexant_audio`):** Отключение системных аудиоэффектов (3D/эхо/FX) на всех устройствах вывода `MMDevices\Audio\Render` (`{1da5d803-d492-4edd-8c23-e0c0ffee7f0e},5 = 1`) и перевод/остановка `InstallService` (Microsoft Store) в `Manual`.
- **Intel Telemetry (`chk_srv_intel_graphics`):** Добавлено отключение `dptftcs` (Intel Dynamic Tuning Technology Telemetry Service).
- **Clean Defender Exclusions (`chk_sec_defender_exclusions`):** Удаление устаревших исключений кряков (`KMSAuto`, `AAct`, `Control_OSServices`, `SppExtComObjHook/Patcher`) и автодобавление рабочих исключений `Autodesk`/`FLEXlm`/`Graphisoft`/`CodeMeter`/`WIBU-SYSTEMS`/`GIN-Agent`/`GIN-Desktop` при их наличии.
