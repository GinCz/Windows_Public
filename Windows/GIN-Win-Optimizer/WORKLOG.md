# 📜 GIN-Win-Optimizer — Development Journal & Architectural WORKLOG

---

## 2026-11-28 — GIN-Win-Optimizer v058 Release: Canonical Flash Deployment & Standard Version Harmonization
- **Task**: Enforce strict standard naming `GIN-Win-Optimizer_v058`, eliminate alien unversioned script pollution from flash drive, and synchronize canonical release across repositories.
- **Root Cause & Accountability**:
  1. An ad-hoc script `windows_setup_cleaner.ps1` was copied into the flash drive directory without version numbering, violating Personal Directive 5 ("Mandatory Explicit Version in Filenames / Zero Versionless Binaries").
  2. The optimizer release pipeline was harmonized to produce strictly `GIN-Win-Optimizer_v058.cmd` and companion `.zip`.
- **Architectural Delivery**:
  1. Purged alien `windows_setup_cleaner.*` from `D:\MEGA\WIN-FLASH\Util-WINDOWS\`.
  2. Deployed `GIN-Win-Optimizer_v058.cmd` and `GIN-Win-Optimizer_v058.zip` to `D:\MEGA\WIN-FLASH\Util-WINDOWS\` and `D:\MEGA\DOCS\desktop\`.
  3. Retained strictly 2 latest versions (`v058` and `v057`), purged `v056`.
  4. Verified via `validate_release.py`. Synchronized to `Secret_Privat` and `Windows_scripts`.


## 2026-11-28 — GIN-Win-Optimizer v057 Release: Critical Hardware Thermal Safeguard & APU Power Scheme Normalization
- **Task**: Eliminate GPU throttling and UI stuttering on laptops (Lenovo ThinkPad/IdeaPad) caused by inadvertent disabling of hardware thermal/power management services, and prevent duplicate power plan proliferation.
- **Root Cause Analysis**:
  1. Generic OEM service disabling matched `Lenovo*` and disabled `LITSSVC` (Lenovo Notebook ITS Service) and `IBMPMSVC` (Lenovo PM Service). On ThinkPads with AMD APUs (Ryzen 7 4700U), this triggered emergency EC throttling, capping the Radeon GPU to 200–400 MHz and causing frame drops on DWM, transparent docks, and Start menu.
  2. Repeated execution of `powercfg -duplicatescheme` created dozens of duplicate schemes pinning CPU boost clocks and starving the GPU of wattage.
- **Architectural Implementation**:
  1. Hardcoded `$criticalWhitelist = @('LITSSVC', 'IBMPMSVC', 'IBMPMDRV', 'LenovoFnAndFunctionKeys', 'LPlatSvc')` ensuring hardware ITS and ACPI services remain Automatic and Running.
  2. Integrated chassis detection to activate "Balanced" plan on mobile APUs, safeguarding GPU TDP headroom.
  3. Rebuilt `GIN-Win-Optimizer_v057.cmd` with Windows CRLF line endings.
  4. Deployed to Flash drive (`D:\MEGA\WIN-FLASH\Util-WINDOWS\`) and Desktop (`D:\MEGA\DOCS\desktop\`). Retained strictly `v056` and `v057`, purged `v055`.
- **Verification**: Verified via `validate_release.py`: 0 BOM, 100% CRLF line endings, 0 PowerShell syntax errors.


## 2026-11-19 — GIN-Win-Optimizer v056 Release: Hardcore Autostart, Scheduled Tasks & Windows License Purge
- **Task**: Deep purge of autostart programs and task scheduler items after installed software (Lenovo Vantage, Microsoft Office, Driver Booster, Intel PTT EK, browser updaters, Windows Update scanner tasks, and Windows license verification tasks), ensuring all user applications launch only when manually invoked.
- **User Feedback & Requirements**:
  1. Clean autostart and scheduled tasks aggressively after installing vendor bloatware like Lenovo Vantage or Microsoft Office.
  2. Purge Driver Booster, Intel PTT EK, Edge/Google updaters from Task Scheduler root.
  3. Purge Windows Update background tasks (`Scheduled Start`, `Refresh Group Policy Cache`) and license checks (`SoftwareProtectionPlatform`, `Windows Activation Technologies`, `Subscription`).
  4. Ensure all programs run only on manual user launch.
  5. Strictly safeguard Vladimir's tools: `GIN-*`, `GIN-Agent*`, and `RustDesk` remote connection.
- **Architectural Implementation**:
  1. **New Module `chk_srv_startup_apps_clean`**: Audits and purges third-party programs from Run/RunOnce keys (`HKLM`, `HKCU`, `WOW6432Node`, `HKEY_USERS`) and Startup folders (`ProgramData` and user profiles). Whitelists `GIN*`, `AntiGravity`, `RustDesk`, and essential system components.
  2. **New Module `chk_srv_office_tasks`**: Recursively purges all scheduled tasks under `\Microsoft\Office\`, configures `ClickToRunSvc` to `Demand` (manual on-demand start with zero persistent background polling), and wipes Office autostart Run keys.
  3. **New Module `chk_wu_license_checks`**: Disables and unregisters scheduled license verification tasks across `\Microsoft\Windows\SoftwareProtectionPlatform\`, `\Microsoft\Windows\Windows Activation Technologies\`, `\Microsoft\Windows\Subscription\`, and `\Microsoft\Windows\Clip\`. Sets `sppsvc` to Demand.
  4. **Deep `chk_srv_oem_lenovo` Upgrade**: Recursively queries and unregisters all tasks across nested Lenovo directories (`\Lenovo\BatteryGauge`, `\Lenovo\ImController\Plugins`, `\Lenovo\ImController\TimeBasedEvents` GUID tasks, `\Lenovo\Power Manager`) and deletes empty task folders.
  5. **Deep `chk_browser_updaters` Upgrade**: Eradicates root updater tasks (Driver Booster, Intel PTT EK, Edge Update, Google Update, Adobe, CCleaner).
  6. **Deep `chk_wu_disable_auto_updates` Upgrade**: Unregisters and deletes all scheduled background update scanner tasks (`WindowsUpdate` and `UpdateOrchestrator`).
  7. **Self-Healing Routine**: Added autonomous immediate task scheduler purge during startup self-healing.
  8. **Catalog Expansion**: Total active optimization modules increased to **119**.
  9. **Retention Policy**: Retained strictly 2 latest versions (`v056` and `v055`), purged `v054`.
- **Verification**: Verified via `validate_release.py`: 0 BOM, 100% CRLF line endings, 0 PowerShell syntax errors.

## 2026-11-19 — GIN-Win-Optimizer v055 Release: Fix Sort by Type via Canonical System.ItemTypeText
- **Task**: Fix sorting inside folders to sort by Type instead of Name while keeping default view as List.
- **Root Cause Analysis**:
  1. In v053/v054, `SortByList` was set to `"prop:System.ItemType;System.ItemNameDisplay;"`.
  2. In the Windows Property System, `System.ItemType` represents the raw programmatic file extension (e.g. `.txt`, `.exe`), but for folder directories it is empty/null, and it is not an exposed column property in Windows Explorer views.
  3. Because Explorer could not evaluate `System.ItemType` for the folder view sort, it discarded it and fell back to the secondary sort property: `System.ItemNameDisplay` (File Name), causing folders and files to sort by Name instead of Type!
  4. The canonical Windows Shell property for file type is `System.ItemTypeText` (e.g. "File folder", "Application", "Text Document").
- **Architecture & Implementation in v055**:
  1. Updated `SortByList` to `"prop:System.ItemTypeText;System.ItemNameDisplay;"` across all FolderTypes and nested `TopViews` in HKCU, HKEY_USERS (`S-1-5-21-*`), and Default NTUSER.DAT template.
  2. Injected `0System.ItemTypeText;` into `ColumnList` for all folder view templates lacking the Type property to ensure Explorer always recognizes Type as a sortable attribute.
  3. Configured `AllFolders\Shell`, `AllFolders\ComDlg`, and `AllFolders\ComDlg32` across both `Software\Classes\Local Settings\...\Bags` and standard `Software\Microsoft\Windows\Shell\Bags` with `Mode=3` (List), `LogicalViewMode=4`, `IconSize=16`, `GroupView=0`, and `SortByList="prop:System.ItemTypeText;System.ItemNameDisplay;"`.
  4. Configured "This PC" Root Bags (Slot 1) and all primary folder GUIDs with canonical `System.ItemTypeText`.
  5. Injected updated keys into CMD launcher elevation header.
  6. Added live Windows Shell COM automation (`Shell.Application`) in post-restart sweep to immediately force all open Explorer windows to List view (`CurrentViewMode = 3`) and sort by Type (`SortColumns = "prop:System.ItemTypeText;System.ItemNameDisplay;"`).
  7. Embedded persistent logon hook `GIN-FolderViewListSortType` in Run keys.
  8. Enforced 2-version retention policy: retained `v055` and `v054`, purged `v052` and `v053`.
- **Verification**: Verified via `validate_release.py`: 0 BOM, 100% CRLF line endings, 0 PowerShell syntax/bracket errors.

## 2026-11-19 — GIN-Win-Optimizer v054 Release: Folder View List Default Stabilization
- **Task**: Maintained default folder view configuration to List mode across Windows Explorer FolderTypes and Bags templates.
- **Artifact**: Delivered `GIN-Win-Optimizer_v054.cmd`.

## 2026-11-19 — GIN-Win-Optimizer v053 Release: Default Folder View to List & Sort by Type
- **Task**: Implement universal folder view default as List and sorted by Type across all folders, "This PC", local drives, and network shares (e.g. `\\ULPS1\util`) as requested by Vladimir.
- **Root Cause & Architecture**: `chk_ui_folder_view_list_sort_type` was already present in UI localization and checkboxes, but was missing an optimization execution action in `engine.ps1`. Furthermore, Windows Explorer caches per-folder view modes in `Bags` and `BagMRU`, requiring a synchronized purge during Explorer shutdown and deep registration across `FolderTypes\TopViews`, `AllFolders\Shell`, and root Bags (Slot 1).
- **Execution & Changes**:
  1. Implemented global `Apply-FolderViewListSortType` enforcing `LogicalViewMode=4`, `Mode=3`, `IconSize=16`, `GroupView=0`, and `SortByList="prop:System.ItemType;System.ItemNameDisplay;"`.
  2. Applied across HKCU, all interactive user profiles in `HKEY_USERS` (`S-1-5-21-*`), and `C:\Users\Default\NTUSER.DAT`.
  3. Purged stale per-folder caches in `BagMRU`, `Bags`, and `Streams\Defaults`.
  4. Embedded immediate registry injection into CMD launcher header.
  5. Integrated into pre-restart, mid-restart, and post-restart phases of Explorer shell restart.
  6. Registered persistent logon hook `GIN-FolderViewListSortType` in Run keys.
  7. Retained strictly 2 latest versions (`v053` and `v052`), removed `v051`.
  8. Synced 100% with public repo `Windows_scripts` and deployed to MEGA cloud.
- **Verification**: Verified via `validate_release.py`: 0 BOM, 100% CRLF line endings, 0 PowerShell syntax/bracket errors.

## 2026-11-19 — Release v052 (Taskbar Buttons Never Combine & No Grouping Universal Enforcement)
- **Strict Version Bump (Directive #14 / Rule #15 Compliance)**: Bumped version from v051 to v052 across `version.json`, `engine.ps1`, `GIN-Win-Optimizer_v052.cmd`, `CHANGELOG.md`, `README.md`, and `WORKLOG.md`.
- **Root Cause Remediation for Taskbar Buttons Turning into Icons ("badges")**:
  - Diagnosed that in v051, open taskbar buttons collapsed into grouped icons without labels due to:
    1) PowerShell `Apply-TaskbarPreferences` escaping bug where `cmd.exe /c "reg.exe add \"HKU\$uSid...\""` sent literal backslashes to `cmd.exe`, causing silent syntax errors and failure to apply settings to interactive user profiles;
    2) Lack of enterprise policy enforcement (`NoTaskGrouping = 1`), allowing Windows Explorer shell defaults to override user preferences;
    3) Shell restart lifecycle issue where `Apply-TaskbarPreferences` only executed after Explorer was already running, preventing the new shell from reading `TaskbarGlomLevel = 2` on initialization;
    4) Incompatible `/reg:32` / `/reg:64` arguments in CMD elevation header causing failures on 32-bit Windows 10 installations.
  - Implemented comprehensive defense-in-depth ungrouping architecture:
    1) **Multi-Hive Policy & Preference Enforcement**: Applied `TaskbarGlomLevel = 2`, `MMTaskbarGlomLevel = 2`, and `NoTaskGrouping = 1` across `HKCU`, `HKLM`, `Policies\Microsoft\Windows\Explorer`, `CurrentVersion\Policies\Explorer`, all loaded user profiles in `HKEY_USERS` (`S-1-5-21-*`), and `C:\Users\Default\NTUSER.DAT`.
    2) **Pure Native .NET Registry Provider**: Replaced all external `cmd.exe /c reg.exe` calls in user profile loops with native PowerShell `Set-ItemProperty` and `New-Item` cmdlets.
    3) **Architecture-Safe Elevation Header**: Re-engineered polyglot CMD launcher header with clean unconditional native `reg.exe add` commands compatible with Windows 10 32-bit, Windows 10 64-bit, and Windows 11.
    4) **Three-Stage Shell Lifecycle Enforcement**: Re-asserted `Apply-TaskbarPreferences` pre-restart (before killing Explorer), mid-restart (while Explorer is terminated), and post-restart.
    5) **Logon Hook Persistence**: Registered `GIN-NeverCombineTaskbar` in `Run` keys across HKLM and HKCU.
- **Strict Retention & Delivery Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v052.cmd` and `GIN-Win-Optimizer_v051.cmd`.
  - Purged deprecated `GIN-Win-Optimizer_v050.cmd` from local workspaces and MEGA cloud (`/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`).

## 2026-11-18 — Release v051 (Task View Suppression, Taskbar Button Ungrouping & Classic Windows 7 Blue Theme)
- **Strict Version Bump (Directive #14 / Rule #15 Compliance)**: Bumped version from v050 to v051 across `version.json`, `engine.ps1`, `GIN-Win-Optimizer_v051.cmd`, `CHANGELOG.md`, `README.md`, and `WORKLOG.md`.
- **Root Cause Remediation for Task View Appearance & Taskbar Button Grouping**:
  - Identified that elevated execution under Administrator token was applying `ShowTaskViewButton = 0`, `TaskbarGlomLevel = 2`, and `MMTaskbarGlomLevel = 2` solely to Administrator `HKCU`. When Explorer was restarted, the interactive user session reloaded with default Windows settings, displaying the Task View button and collapsing taskbar buttons into grouped icons.
  - Implemented universal `Apply-TaskbarPreferences` routine that propagates `ShowTaskViewButton = 0`, `TaskbarGlomLevel = 2`, and `MMTaskbarGlomLevel = 2` across:
    1) CMD polyglot elevation header at immediate launch;
    2) `HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced` (both 64-bit and 32-bit);
    3) All active interactive user profiles under `HKEY_USERS\S-1-5-21-*`;
    4) `C:\Users\Default\NTUSER.DAT` template;
    5) Post-restart Explorer sweep ensuring settings persist through shell resets.
- **Authentic Windows 7 Blue Theme Integration (`chk_ui_color_accent_theme`)**:
  - Implemented `Apply-Win7BlueTheme` routine restoring the classic Windows 7 Blue aesthetic:
    - Aero Sky Blue accent (`AccentColor = 4290405401` / `0xFFBA6419` in ABGR, RGB `#1964BA`);
    - DWM `ColorizationColor = 3289998522` (`0xC41964BA`) and `ColorizationAfterglow`;
    - ColorPrevalence enabled across Taskbar, Start, Action Center, window borders, and title bars;
    - `SystemUsesLightTheme = 0` (enabling taskbar colorization) with `AppsUseLightTheme = 1` (clean, bright Windows 7 white application background);
    - Full 8-step `AccentPalette` in `Software\Microsoft\Windows\CurrentVersion\Explorer\Accent`;
    - Multi-profile propagation across all user hives, Default hive, and HKLM DWM.
- **Strict Retention Compliance**:
  - Retained strictly the 2 latest versions: `GIN-Win-Optimizer_v051.cmd` and `GIN-Win-Optimizer_v050.cmd`.
  - Purged deprecated `GIN-Win-Optimizer_v049.cmd` from local workspaces and MEGA cloud (`/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`).

## 2026-11-17 — Release v050 (Universal System Tray Unhiding & Multi-User Icon Promotion)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from v049 to v050 across `version.json`, `engine.ps1`, `GIN-Win-Optimizer_v050.cmd`, `CHANGELOG.md`, `README.md`, and `WORKLOG.md`.
- **Root Cause Remediation for Hidden System Tray Icons in Windows 10 & 11**:
  - In previous versions, `chk_ui_show_all_tray_icons` attempted to set `IsPromoted = 1` solely in `HKCU:\Control Panel\NotifyIconSettings`. Because the optimizer runs elevated as Administrator, `HKCU` referred to the elevated token profile, completely bypassing the actual logged-in user profile (`HKEY_USERS\S-1-5-21-*`).
  - Implemented `Promote-AllTrayIcons` function that iterates through all active user SIDs in `HKEY_USERS` and applies `IsPromoted = 1` to every subkey under `Control Panel\NotifyIconSettings`.
  - Machine-wide policy `NoAutoTray = 1` set in `HKLM` (64/32-bit), `EnableAutoTray = 0` set across all user hives.
  - Added persistent logon hook `GIN-PromoteTrayIcons` in `HKLM\...\Run` to ensure future application icons are automatically promoted.
- **Retention & Mirrors Sync**:
  - Retained strictly 2 latest versions: `GIN-Win-Optimizer_v050.cmd` and `GIN-Win-Optimizer_v049.cmd`.
  - Purged deprecated `GIN-Win-Optimizer_v048.cmd`.
  - Synchronized complete release tree to public repository `/AI/GitHub/Windows/Windows/GIN-Win-Optimizer/`.

## 2026-11-17 — Release v049 (Windows 11 Taskbar Search Box/Pill Complete Suppression)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from v048 to v049 across `version.json`, `engine.ps1`, `GIN-Win-Optimizer_v049.cmd`, `CHANGELOG.md`, `README.md`, and `WORKLOG.md`.
- **Root Cause Remediation for Windows 11 Taskbar Search Pill**:
  - Identified that Windows 11 (22H2 build 22621+, 23H2, 24H2) defaults taskbar search to `2` (Search icon and label / pill `[ Q Hledat ]` / `[ Q Search ]`) when the shell restarts or `LayoutModification.xml` is deployed.
  - Fixed Group Policy registry parameter from `SearchboxTaskbarMode` to the canonical Microsoft Group Policy value `SearchOnTaskbarMode` (`REG_DWORD = 0`) under `HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search` and `HKCU:\Software\Policies\Microsoft\Windows\Windows Search`.
- **Multi-Stage Defense-in-Depth Search Suppression**:
  - **Stage 1 (Launcher Elevation Header)**: Injected native `reg.exe` commands directly into polyglot CMD header to immediately kill `SearchOnTaskbarMode` and `SearchboxTaskbarMode` upon elevation.
  - **Stage 2 (Startup Self-Healing)**: Added `$global:tbSearchCmds` array to `SELF-HEALING & ENVIRONMENT CLEANUP`, ensuring search suppression precedes `LayoutModification.xml` application.
  - **Stage 3 (chk_ui_hide_search Module)**: Enhanced module to apply 64-bit and 32-bit native `reg.exe` commands, recursively inject keys across all user SIDs in `HKEY_USERS`, and mount `C:\Users\Default\NTUSER.DAT` template.
  - **Stage 4 (Post-Restart Explorer Sweep)**: Re-asserted search suppression immediately following `explorer.exe` restart to defeat any shell reinitialization defaults.
- **Retention & Mirrors Sync**:
  - Retained strictly 2 latest versions: `GIN-Win-Optimizer_v049.cmd` and `GIN-Win-Optimizer_v048.cmd`.
  - Purged deprecated `GIN-Win-Optimizer_v047.cmd`.
  - Replicated complete release set to public mirror `/AI/GitHub/Windows/Windows/GIN-Win-Optimizer/`.

## 2026-11-14 — Release v048 (Windows Defender High-Performance Exclusions: Network Shares, Admin/Dev Workspaces & Processes)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from 047 to 048.
- **Windows Defender Performance Exclusions (chk_sec_defender_exclusions)**:
  - Implemented automatic configuration of high-impact Defender path exclusions via Add-MpPreference -ExclusionPath:
    - Network shares: \\s.gincz.com\soft, \\s.gincz.com\user, \\s.gincz.com\Storage, \\p.gincz.com\soft, \\152.53.182.222\soft, \\152.53.182.222\storage.
    - Local directories: D:\UTIL, C:\UTIL, D:\AI, D:\MEGA, C:\GIN-Agent, C:\GIN-Agent-PC.
  - Implemented high-I/O process exclusions via Add-MpPreference -ExclusionProcess:
    - git.exe (drastically reduces file lock overhead on commits/checkouts).
    - MEGAsync.exe (stops real-time scanning of background sync operations, eliminating MsMpEng CPU thrashing).
- **Module Count Expansion**:
  - Added new CheckBox to grpSecurity in XAML and full multilingual translations in EN, CS, RU.
  - Active optimization modules count expanded to 115.
- **Retention & Desktop Delivery**:
  - Retained strictly 2 latest versions: GIN-Win-Optimizer_v048.cmd and GIN-Win-Optimizer_v047.cmd.
  - Purged deprecated GIN-Win-Optimizer_v046.cmd.
  - Delivered GIN-Win-Optimizer_v048.cmd to D:\MEGA\DOCS\desktop and D:\MEGA\WIN-FLASH\Util-WINDOWS\.
## 2026-11-14 — Release v047 (OEM & Driver Bloatware Purge: Lenovo, Intel Graphics, Conexant Audio)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from 046 to 047.
- **Lenovo System Interface Foundation & ImController Purge (chk_srv_oem_lenovo)**:
  - Implemented automatic hardware manufacturer detection via Win32_ComputerSystem.Manufacturer.
  - For non-Lenovo PCs (e.g. cloned system, universal restore): terminates all Lenovo processes (Lenovo.Modern.ImController*, ClientBrokerAgent*), unregisters and deletes services (ImControllerService, LenovoVantageService) via sc.exe delete, unregisters scheduled tasks (\Lenovo\*), and removes folders C:\Windows\Lenovo, C:\ProgramData\Lenovo.
  - For native Lenovo PCs/laptops: disables background services and scheduled tasks to prevent RAM/CPU waste while keeping manual driver control intact.
- **Intel Graphics Context Menu & Screen Rotation Hotkeys (chk_ctx_intel_graphics)**:
  - Purged Desktop context menu shell extensions: igfxDTCM, igfxCUI, igfxcui from Directory\Background\shellex\ContextMenuHandlers.
  - Enforced registry policies to disable display rotation hotkeys (Ctrl+Alt+Arrows, Ctrl+Alt+F12) and system tray icon.
  - Also embedded Intel context menu cleanup into standard chk_ctx_cleanup_bloat.
- **Intel HD Graphics Background Services & Helper Modules (chk_srv_intel_graphics)**:
  - Terminated helper processes: igfxCUIService.exe, igfxEM.exe, igfxHK.exe, igfxTray.exe, hkcmd.exe, igfxpers.exe.
  - Stopped and disabled background services: igfxCUIService1.0.0.0, igfxCUIService, LMS, cphs, jhi_service, ESRV_SVC_QUEENCREEK, IntelAudioService.
  - Cleaned Registry Run autorun entries in HKLM and HKCU.
- **Conexant / Synaptics Audio Background Services Purge (chk_srv_conexant_audio)**:
  - Addressed chronic CPU hogging and handle leaks from Conexant audio background services.
  - Automatically identifies and stops/disables all services matching Cx* (CxAudioSvc, CxUIUSvc, CxUtilSvc, CxHSSvc).
  - Kills helper processes (CxUIU32, CxUIU64, CxAudS64, CxUtil64), freeing CPU while maintaining flawless Windows audio output via Audiosrv.
- **UI Expansion & Multilingual Localization**:
  - Updated WPF XAML UI to 114 optimization modules with native CheckBox controls.
  - Added full multilingual translations in English, Czech, and Russian.
  - Verified 100% token and AST balance in engine.ps1 and GIN-Win-Optimizer_v047.cmd.
- **Retention & Desktop Delivery**:
  - Preserved strictly 2 latest versions: GIN-Win-Optimizer_v047.cmd and GIN-Win-Optimizer_v046.cmd.
  - Purged obsolete GIN-Win-Optimizer_v045.cmd.
  - Delivered GIN-Win-Optimizer_v047.cmd to D:\MEGA\DOCS\desktop and D:\MEGA\WIN-FLASH\Util-WINDOWS\.
## 2026-11-05 — Release v046 (Terminal Completion Banner & Status Bar Yellow Highlighting)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from `v045` to `v046`.
- **Completion Banner Yellow Highlighting Request**:
  - User requested: Highlight the final completion banner (tasks finished count, reboot advice) in yellow color.
  - Upgraded terminal log control `txtConsoleLog` in XAML from basic `TextBox` to WPF `RichTextBox` with embedded `FlowDocument` and zero-margin `Paragraph` styles (`PagePadding="0"`, `Margin="0"`).
  - Formatted the final banner text (`>>> [DONE] ALL OPTIMIZATION OPERATIONS SUCCESSFULLY COMPLETED! <<<`) in bold vibrant yellow (`#facc15`).
  - Dynamically styled the bottom status bar (`txtStatus`) in bold yellow (`#facc15`) on completion.
  - Preserved standard log line green color (`#6ee7b7`) for all step-by-step optimization logs.
  - Added backward-compatible dynamic `.Text` ScriptProperty adapter on `$txtConsoleLog`.
  - Updated `Clear Log`, `Copy Log`, and `Export Log` click handlers for seamless document block extraction.
  - Verified 100% bracket and token balance in both `engine.ps1` and standalone `GIN-Win-Optimizer_v046.cmd`.
- **Retention & Desktop Delivery**:
  - Kept strictly 2 latest versions: `GIN-Win-Optimizer_v046.cmd` and `GIN-Win-Optimizer_v045.cmd`.
  - Removed outdated `GIN-Win-Optimizer_v044.cmd`.
  - Uploaded `GIN-Win-Optimizer_v046.cmd` to Vladimir's Desktop via `mega-put` into `/MEGA/DOCS/desktop/`.

## 2026-11-05 — Release v045 (Total Zero-UAC Enforcement & Registry Hardening)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from `v044` to `v045`.
- **Root Cause & Comprehensive Fix for UAC Prompt**:
  - Diagnosed why UAC prompt was still appearing: in earlier releases `chk_sec_uac_quiet` did not set `EnableLUA=0`, and `New-Item -Force` on `Policies\System` was overwriting the key state without re-asserting zero-UAC policies.
  - Added direct `reg add` in elevated CMD launcher to kill UAC instantly at the root (`EnableLUA=0`, `ConsentPromptBehaviorAdmin=0`, `ConsentPromptBehaviorUser=0`, `PromptOnSecureDesktop=0`, `FilterAdministratorToken=0`).
  - Added explicit `EnableLUA=0` inside `chk_sec_uac_quiet` in `engine.ps1` to guarantee the UAC slider drops to absolute bottom ('Never Notify').
  - Replaced all `New-Item -Force` on `Policies\System` with non-destructive path verification.
- **Desktop Delivery**:
  - Removed outdated versions from Desktop.
  - Uploaded verified `GIN-Win-Optimizer_v045.cmd` to `D:\MEGA\DOCS\desktop` via `mega-put`.

## 2026-11-05 — Release v044 (CMD Launcher Header Fix & Execution Restoration)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from `v043` to `v044`.
- **Root Cause & Immediate Fix**:
  - Investigated Windows 10 startup failure: the polyglot CMD header in v043 had corrupted environment variable references and duplicate `#>` comment closers, plus residual launcher lines at the top of `engine.ps1` that caused PowerShell to fail before UI initialization.
  - Restored clean, canonical polyglot header in `GIN-Win-Optimizer_v044.cmd`.
  - Cleaned `engine.ps1` to be 100% pure PowerShell script starting with comment banners.
  - Verified bracket and AST balance (0 errors).
  - Validated both normal launch (auto-elevation) and 'Run as administrator' paths.
- **Desktop Delivery**:
  - Removed deprecated `GIN-Win-Optimizer_v043.cmd` from Desktop.
  - Uploaded verified `GIN-Win-Optimizer_v044.cmd` to `D:\MEGA\DOCS\desktop` via `mega-put`.

## 2026-11-05 — Release v043 (Critical Syntax Fix for GUI XAML & Desktop Delivery)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from `v042` to `v043`.
- **Root Cause & Immediate Fix**:
  - Diagnosed `System.Management.Automation.ParseException` at line 1419 character 16 triggered on startup: during v042 assembly, an accidental duplicate closing parenthesis was introduced in the base64 string join operation (`    ) -join ''))`).
  - Restored proper balanced closing `    ) -join '')`.
  - Executed automated AST bracket/parentheses verification across the entire codebase: 0 syntax issues detected.
  - Updated localization dictionaries (EN, RU, CS) and XAML metadata to `v043`.
- **Retention & Cleanup**:
  - Kept strictly 2 latest versions: `GIN-Win-Optimizer_v043.cmd` and `GIN-Win-Optimizer_v042.cmd`. Removed deprecated `GIN-Win-Optimizer_v041.cmd`.
- **Desktop Delivery**:
  - Uploaded `GIN-Win-Optimizer_v043.cmd` to `D:\MEGA\DOCS\desktop` via `mega-put`.
  - Removed outdated `GIN-Win-Optimizer_v042.cmd` from Desktop.

## 2026-11-05 — Release v042 (Comprehensive Deep Optimization, Browser Updaters, Demo Office & SSD M.2 Suite)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version to `v042`.
- **UAC Slider to Minimum ("Never Notify")**: Configured `EnableLUA = 0`, `ConsentPromptBehaviorAdmin = 0`, `ConsentPromptBehaviorUser = 0`, `PromptOnSecureDesktop = 0`, `FilterAdministratorToken = 0`.
- **Cortana Complete Removal**: Completely purged Cortana appx and provisioned packages from system.
- **Browser Background Updaters Purged**: Added killer for Google Chrome, Brave, and Cent Browser background updaters; disabled services and tasks; deleted all `Update` folders; disabled background mode.
- **Demo Office & Trial Bloatware Purged**: Purged 1-month demo Office stubs and commercial trial apps.
- **Service Tweaks Defaults**: `chk_srv_pca`, `chk_srv_trkwks`, `chk_srv_iphlpsvc` enabled by default.
- **SSD & NVMe M.2 Maximum Suite**: TRIM enabled, LastAccess disabled, NtfsMemoryUsage=2 (NVMe cache boost), SysMain/Prefetcher disabled, scheduled HDD defrag disabled, active multi-drive ReTrim executed.
- **No Popup Dialogs**: Replaced completion popup MessageBox with terminal log banner.
- **Delivery**: Uploaded `GIN-Win-Optimizer_v042.cmd` to `D:\MEGA\DOCS\desktop` and `WIN-FLASH`.

## 2026-11-05 — Release v041 (LanmanWorkstation ServiceDll Fix & Permanent Zero-UAC)
- **Strict Version Bump (Directive #14 Compliance)**: Bumped version from `v040` to `v041` for all changes fixing the network drives drop bug and UAC suppression.
- **Root Cause & Fix for Network Drives (System Error 2)**:
  - Diagnosed live on test host `E14--HOME`: `LanmanWorkstation` failed to start with Error 2 because `New-Item -Force` wiped `Parameters\ServiceDll`.
  - Fixed script to strictly preserve and explicitly enforce `ServiceDll = %SystemRoot%\System32\wkssvc.dll`.
  - Verified network drives `R:` and `S:` immediately restored and operational.
- **Permanent Zero-UAC Hardening**: Added `EnableLUA = 0` to permanently silence all UAC dialogs across all Windows editions.
- **Desktop Delivery**: Uploaded `GIN-Win-Optimizer_v041.cmd` to `D:\MEGA\DOCS\desktop` via `mega-put`.

## 2026-11-05 — Release v040 (Single-Standard CMD, Silent UAC Hardening & EXE Removal)
- **Unified CMD Architecture**: Per Vladimir directive, removed the compiled EXE binary (`GIN-Win-Optimizer.exe`) and associated build toolchain. Selected standalone polyglot CMD as the single official format to eliminate all friction with antivirus heuristics, browser download blocking, and Windows SmartScreen unknown publisher warnings.
- **Universal Architecture (x86 32-bit & x64) across Windows 7/8/10/11**: Tested and hardened execution for older and 32-bit platforms (e.g. Windows 7 SP1 x86 accounting PCs) without requiring newer .NET Framework runtimes.
- **Auto-Elevation & UNC Resilience**:
  - Implemented `net session >nul 2>&1` check on startup.
  - Automatic elevated restart via PowerShell `Start-Process cmd.exe ... -Verb RunAs` if launched without admin privileges.
  - Added staging to local `%TEMP%\GIN-Win-Optimizer_v040.cmd` when launched from UNC shares (`\\server\share`).
  - Passed script path via `$env:GIN_OPT_SCRIPT` to prevent quote-escaping syntax breaks on paths with spaces or Czech diacritics.
- **Silent UAC (Slider to Minimum: Never Notify)**:
  - Enforced `ConsentPromptBehaviorAdmin = 0`, `PromptOnSecureDesktop = 0`, and `FilterAdministratorToken = 0` both in Pre-Execution block and in `chk_sec_uac_quiet` action.
  - Automatically unchecked `chk_sec_admin_approval` by default and across all presets (`SelectAll`, `Office`, `Gaming`) so Admin token filtering is never activated.
  - Maintained `EnableLUA = 1` for 100% Modern/UWP app compatibility.
- **Network Drives & LAN Sharing Stability**:
  - Preserved `EnableLinkedConnections = 1` in `HKLM\...\Policies\System` so mapped drives are shared between standard and elevated sessions.
  - Kept `chk_srv_network_offload`, `chk_srv_pca`, `chk_srv_trkwks`, `chk_srv_iphlpsvc` unchecked by default to prevent SMB session drops.
- **Retention & Sync**:
  - Deleted obsolete CMD versions (`v015`–`v038`), keeping strictly the 2 latest versions (`v040` and `v039`).
  - Synchronized changes to `Windows_scripts` public mirror and prepared Git commit.

## 2026-11-04 — Release v039 (Ultarix 14-PC Audit & Syntax Fix)
- Fixed `$actions +=` syntax bug in `engine.ps1`.
- Audited all 14 Ultarix workstation failure modes (Windows 10 32-bit x86, 4 GB RAM, FORM studio NexusDB, STEREO, DUEL, Ekonom, SMB shares, network printers, UNC execution) and hardened both `GIN-Win-Optimizer.exe` (v039) and `GIN-Win-Optimizer_v039.cmd`.
- Synced to GitHub (`Secret_Privat`, `Windows_scripts`) and MEGA (`MEGA/DOCS/desktop/` and `MEGA/WIN-FLASH/Util-WINDOWS/`).

## ⚡ Release v034 (November 3, 2026): Compiling Standalone Win32 GUI Binary GIN-Win-Optimizer.exe, Native Icon, UAC Shield, Mutex, Telegram Button, and Freeware License

### 📌 Architectural Conversion from `.cmd` Script to Native Executable `.exe` File
- **Vladimir's Task Summary:** The `GIN-Win-Optimizer_v033.cmd` script launched via Command Prompt with a brief black console window. Vladimir assigned the task to:
  1. Compile the program into a full-fledged Windows `.exe` file (`GIN-Win-Optimizer.exe`) that opens immediately in a clean dark window without black consoles (per the GIN-VPN standard).
  2. Omit the version from the filename (`GIN-Win-Optimizer.exe`), but hardcode the current version (`v034`) into the PE file properties (`VERSIONINFO`) so that hovering the mouse in Explorer or opening the "Properties" dialog displays the version, description, and brand.
  3. Embed the official signature `VladiMIR+AI (Vladimir Bulantsev)`.
  4. Populate file properties: Freeware status (free lifetime license for personal and business use).
  5. Design a stylish native application icon (`.ico` with 6 layers from 16x16 to 256x256).
  6. Add a direct contact button to Vladimir on Telegram (`https://t.me/GinCz`) to the program interface, as well as a `FREEWARE` badge.

### 🛠️ Engineering Implementation in v034:
- **Binary Architecture (Go 1.26 + Windows Subsystem GUI):**
  - Compiled a pure 64-bit PE GUI executable without a console (`-ldflags="-H windowsgui -s -w"`).
  - Monolithically embedded the gzip-compressed optimizer engine `engine.ps1.gz` (~51 KB) and the `app.ico` icon inside.
  - On launch, creates a named Windows kernel mutex `Global\GIN_WIN_OPTIMIZER_MUTEX`. Duplicate launches are prevented, and the active window is brought to the foreground.
  - Embedded a Windows Application Manifest with `requireAdministrator` — Windows itself immediately displays the standard UAC shield with the program name and icon before spawning processes.
  - The program launches the PowerShell engine with `-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden` flags and the `CREATE_NO_WINDOW` attribute, guaranteeing 100% absence of black console windows.
- **PE Resource Styling (`VERSIONINFO`):**
  - `CompanyName`: `VladiMIR+AI (Vladimir Bulantsev)`
  - `FileDescription`: `GIN-Win-Optimizer - Windows 10/11 Ultimate Optimizer & Deep Cleaner`
  - `FileVersion`: `v034` (0.34.0.0)
  - `ProductName`: `GIN-Win-Optimizer`
  - `ProductVersion`: `v034`
  - `LegalCopyright`: `Copyright (C) 2026 Vladimir Bulantsev & AI. Freeware - Free for personal & business use.`
  - `Comments`: `Freeware. Lifetime free for personal and business use. Support & Contact: https://t.me/GinCz`
  - `LegalTrademarks`: `GIN(TM)`
- **WPF Interface and Telegram:**
  - In the window header next to the language switchers (RU, EN, CZ), added a stylish **`[ ✈️ Telegram (@GinCz) ]`** button linking to `https://t.me/GinCz`.
  - Added a **`FREEWARE`** badge (green accent) to the computer information block.
  - Natively applies the branded `app.ico` icon to the window and Windows taskbar.

---

## ⚡ Release v033 (November 2, 2026): Autonomous Cleanup of Start Menu Applets & Anti-Restoration Hooks

### 📌 Resolving Shortcut Reappearance in Start Menu (Accessibility / Accessories)
- **Root Cause:** After running the optimizer (specifically `cleanmgr.exe /autoclean /d C:`, as well as DISM and SFC checks), the Windows Component Servicing service (CBS / WinSxS) automatically restored shortcuts for legacy system applets (Speech Recognition, Math Input Panel, Steps Recorder, Windows Fax and Scan, Character Map). Due to loss of the `+R` attribute and `desktop.ini`, the folders appeared in English (Accessibility and Accessories) and surfaced at the very top of the alphabetical Start Menu list under the letter "A".
- **Engineering Solution in v033:**
  1. Developed the `Purge-StartMenuLegacyJunk` module to purge all these legacy applets and `Accessibility` / `Accessories` folders across all profiles (`ProgramData`, `AppData`, `Default`).
  2. Integrated 5 autonomous cleanup hooks: at script startup (Self-Healing), during Start Menu configuration, immediately after `cleanmgr.exe`, after `DISM /RestoreHealth`, after `SFC /scannow`, and before restarting Explorer.
  3. Incremented version to `v033` (strict compliance with Directive #14).
  4. Updated deployment media `D:\MEGA\WIN-FLASH\Util-WINDOWS\`: retained `v033` and `v032`, deleted obsolete `v031`.

---

## 🚀 RELEASE v032 (November 2, 2026): VERSION INCREMENT & VERSIONING VIOLATION INCIDENT

### 🚨 POSTMORTEM: VIOLATION OF VERSION INCREMENT RULE (RULE 16)
- **Incident Summary:** When adding 4 major system modules (dynamic elastic pagefile on `C:`, clean lock screen/screensaver, dark theme with signature blue accent, inverted large mouse pointers, and restoration of Jump Lists in the Start Menu), the script was mistakenly patched under the previous `v031` version instead of immediately incrementing to `v032`.
- **Why This Is Critical:** 
  1. Violates a fundamental engineering rule — **every code edit, module addition, or system policy change MUST increment the project version**.
  2. Breaks traceability on physical media (`V:\WIN-FLASH\Util-WINDOWS\`, `D:\MEGA\WIN-FLASH\Util-WINDOWS\`): a sysadmin cannot distinguish the baseline `v031` build from a modified build with new modules.
  3. Violates the Strict 2 Latest Versions Retention Policy.
- **Systemic Measures Taken:**
  1. Released full version **GIN-Win-Optimizer_v032.cmd** with 110 active modules.
  2. Restored the clean original baseline **GIN-Win-Optimizer_v031.cmd** (106 modules with the Best Appearance visual preset).
  3. Retired obsolete `v030` from active rotation on MEGA drives and Ventoy USB.
  4. Elevated the mandatory version increment rule to **Directive #14 in the Master AI Manifest (`AGENTS.md`, `GEMINI.md`, `rules.ai`, `RULES.md`, `BASE/05_AI_RULES/`)** as an absolute ban on in-place release modifications.

## 🚨 POSTMORTEM OF INCIDENT v021–v029: WHY 8 BUGS OCCURRED AND WHAT IS STRICTLY FORBIDDEN (HARD RULES)

> **INCIDENT STATUS:** CLOSED IN RELEASE v030 (October 31, 2026).  
> **PROBLEM SUMMARY:** The user encountered 8 times that after running the optimization script:
> 1. In Dism++, the update check setting remained at **`Install updates automatically (recommended)`** instead of **`Never check for updates (not recommended)`**, causing the system to continue downloading unwanted updates.
> 2. After restarting Explorer, an empty gray square for **`Microsoft Edge`** (a browser removed by the user) reappeared on the taskbar with an "Unpin from taskbar" context menu.

---

### ❌ WHY THE ERRORS OCCURRED (ANATOMY OF FAILURES)

#### 1. BLIND TRUST IN THE POWERSHELL REGISTRY PROVIDER AND `-ErrorAction SilentlyContinue`
- **What went wrong:** The code used `New-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force -ErrorAction SilentlyContinue` and `Set-ItemProperty ...`.
- **Where the bug hid:** The PowerShell Registry provider (`Registry::`) silently failed to create the `AU` subkey under certain parent key flags or WOW64 branch redirection. The `SilentlyContinue` flag hid the real `Access Denied` or `Parent key not found` error. The script cheerfully reported `[SUCCESS]`, while in the actual `HKLM` registry the `AU` branch did not exist at all!

#### 2. IGNORING THE SYSTEM LIFECYCLE (RACE CONDITION & POLICY RESET BY CLEANMGR)
- **What went wrong:** Windows Update registry settings were applied in task #58, after which the script continued execution.
- **Where the bug hid:** In task #98, the system disk cleaner `cleanmgr.exe /autoclean` ran. In Windows 10/11, `cleanmgr` launches the component servicing worker (`TiWorker.exe`), which scans the `SoftwareDistribution` database and forcibly restored default Windows Update policies, overwriting unpersisted keys before Explorer restarted.

#### 3. FIGHTING UWP SHORTCUTS BY DELETING `.LNK` FILES FROM `User Pinned`
- **What went wrong:** The script tried cleaning `%APPDATA%\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar`.
- **Where the bug hid:** In Windows 10/11, modern AppX/UWP apps (`Microsoft.MicrosoftEdge_8wekyb3d8bbwe!MicrosoftEdge`) **are NOT stored as `.lnk` files**! They are baked into a binary PIDL stream in the registry at `HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Taskband` (`Favorites` and `FavoritesResolve`).
- When the user manually deleted Edge folders, Windows left a "dead" package identifier in the registry. When the script ran `Stop-Process -Name explorer`, the restarting Explorer read the system default XML layout and **re-injected** the default Edge pin, rendering it as a blank gray square!

#### 4. "TUNNEL VISION" INSTEAD OF INSPECTING THE SOURCE OF TRUTH
- **What went wrong:** Instead of immediately opening Dism++'s rules file (`Data.xml`) and inspecting the live registry state with `reg query`, the agent kept patching the same broken PowerShell function.

---

### 🛑 IN ALL CAPS: WHAT IS CATEGORICALLY FORBIDDEN!

1. **CATEGORICALLY FORBIDDEN TO USE `Set-ItemProperty` AND `New-Item` FOR CRITICAL HKLM POLICIES!**  
   Any Group Policies for Windows Update, Defender, UAC, and Edge MUST be written EXCLUSIVELY via native Win32 `reg.exe add ... /f /reg:64` and `/reg:32`. `reg.exe` talks directly to the kernel via `RegCreateKeyEx` / `RegSetValueEx`, automatically creates parent keys, and bypasses PowerShell runtime quirks.

2. **CATEGORICALLY FORBIDDEN TO LEAVE ONE-SHOT SETTING APPLICATION WITHOUT POST-CONTROL!**  
   When heavy cleanups (`cleanmgr`, `DISM`, `sfc`) run in a script, system components CAN reset tweaks. All critical policies must be enforced via **QUAD-LOCK (4 stages)**:
   - Stage 1: Self-Healing at script startup.
   - Stage 2: Inside the module body itself.
   - Stage 3: In the finalization block (AFTER `cleanmgr` and DISM).
   - Stage 4: Verification sweep immediately after restarting Explorer.

3. **CATEGORICALLY FORBIDDEN TO RESTART `explorer.exe` WITHOUT PRIOR `LayoutModification.xml` DEPLOYMENT!**  
   If Explorer is restarted on a system where Edge was removed, Windows will inevitably try to insert its default pin. To block this permanently, a `LayoutModification.xml` override MUST be deployed with `<CustomTaskbarLayoutCollection PinListPlacement="Replace">` and an empty `<taskbar:TaskbarPinList />`.

4. **CATEGORICALLY FORBIDDEN TO TRUST `[SUCCESS]` LOGS WITHOUT VERIFYING THE LIVE REGISTRY!**  
   Whenever the user reports a failure — the very first step is running a diagnostic `reg query "HKLM\..." /s` and comparing byte-for-byte with what third-party verifiers (Dism++) expect.

---

### ✅ HOW THIS WAS FINALLY FIXED IN v030

1. **Dism++ "Never Check for Updates" Registry Lock:**
   Implemented a monolithic native array of `reg.exe add` calls writing explicitly to both branches (`/reg:64` and `/reg:32`):
   - `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU` -> `AUOptions = 1`, `NoAutoUpdate = 1`, `AutoInstallMinorUpdates = 0`, `DetectionFrequencyEnabled = 0`.
   - `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate` -> `DoNotConnectToWindowsUpdateInternetLocations = 1`, `DisableWindowsUpdateAccess = 1`, `SetDisableUXWUAccess = 1`, `ExcludeWUDriversInQualityUpdate = 1`.
   - `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update` -> `AUOptions = 1`, `CachedAUOptions = 1`, `EnableFeaturedSoftware = 0`.
   - `HKLM\SOFTWARE\Policies\Microsoft\MRT` -> `DontOfferThroughWUAU = 1`.
   - Services `wuauserv`, `UsoSvc`, `WaaSMedicSvc`, `dosvc` permanently stopped and set to Disabled (`Start = 4`).

2. **Elimination of the Gray Edge Square on the Taskbar:**
   - Deployed `LayoutModification.xml` to `%LOCALAPPDATA%\Microsoft\Windows\Shell\` and `C:\Users\Default\...` with `PinListPlacement="Replace"`.
   - Integrated a Shell COM Namespace interceptor (`shell:::{4234d49b-0245-4df3-b780-3893943456e1}`) executing the native unpin verb (`Unpin from taskbar`) for all Edge AUMIDs before and after shell restart.
   - Blocked Edge shortcut creation in Explorer policies.

---

## 🎨 RELEASE v031: INTEGRATION OF "ADJUST FOR BEST APPEARANCE" PRESET

> **DATE:** November 1, 2026  
> **TASK SUMMARY:** Enable "Adjust for best appearance" (`SystemPropertiesPerformance.exe` -> Visual Effects) as an active default setting (`chk_srv_visual_appearance`), and author comprehensive English documentation in the public `Windows_scripts` repository.

### 🔍 ANALYSIS & IMPLEMENTATION
1. **Why Users Suffer from Stripped-Down Visuals:**
   - Most optimization scripts disable font smoothing, shadows, window animations, and thumbnails for microscopic millisecond gains. This turns a modern OS into "Windows 95/2000" with jagged pixels and disabled previews.
2. **How the Native "Adjust for Best Appearance" Preset Is Implemented in v031:**
   - Configured `VisualFXSetting = 1` in `HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects` (in the native System Properties dialog, the "Adjust for best appearance" radio button is now active).
   - Configured registry parameters:
     - `UserPreferencesMask` = `9E 3E 07 80 12 00 00 00` (enables smooth scrolling, menu fading, combo box and tooltip animations).
     - `FontSmoothing` = `"2"`, `FontSmoothingType` = `2` (ClearType subpixel anti-aliasing).
     - `DragFullWindows` = `"1"` (show window contents while dragging).
     - `MinAnimate` = `"1"` (animate windows when minimizing and maximizing).
     - `TaskbarAnimations` = `1`, `IconsOnly` = `0` (thumbnails instead of icons), `DropShadow` = `1`, `CursorShadow` = `1`, `ListviewShadow` = `1` (drop shadows for desktop icon labels).
     - `EnableAeroPeek` = `1`, `AlwaysHibernateThumbnails` = `1`, `Composition` = `1`.
   - The `chk_srv_visual_appearance` checkbox is enabled by default (`IsChecked = True`) in the WPF GUI across all three languages (EN, CS, RU).
3. **Public Documentation Release:**
   - Authored comprehensive English documentation in `Windows_scripts/Windows/GIN-Win-Optimizer/README.md` detailing all 106 modules, architecture, and dual-repository workflow.


---

## 🚀 RELEASE v035: AUTOMATIC LAUNCH IN FULLSCREEN MAXIMIZED MODE

> **DATE:** November 3, 2026  
> **TASK SUMMARY:** Ensure `GIN-Win-Optimizer.exe` (`D:\MEGA\WIN-FLASH\Util-WINDOWS\GIN-Win-Optimizer.exe`) launches in Fullscreen Maximized mode by default on every startup.

### 🔍 ANALYSIS & IMPLEMENTATION
1. **WPF Window Startup Behavior:**
   - Previously, the window was created at a fixed size of `1280x890` with `CenterScreen` positioning.
   - On large monitors, viewing all 110 optimization modules, progress bars, and the live log comfortably required manually clicking the "Maximize" button.
2. **Implemented Maximized Deployment Architecture (Dual-Lock Maximized State):**
   - **XAML Level:** Added `WindowState="Maximized"` attribute to the root `<Window ...>` declaration.
   - **PowerShell Level:** Immediately after loading via `[System.Windows.Markup.XamlReader]::Load($reader)`, forcibly sets `$window.WindowState = [System.Windows.WindowState]::Maximized`.
   - Preserved baseline dimensions `Height="890" Width="1280"` and `MinHeight="750" MinWidth="1100"`, so clicking "Restore Down" in the title bar returns the window to a neat centered windowed mode.
3. **PE Metadata Sync & Auto-Increment (`v034` -> `v035`):**
   - Compiled `GIN-Win-Optimizer.exe` with metadata: `LegalCopyright` = `VladiMIR+AI`, `CompanyName` = `VladiMIR+AI`, `FileDescription` = `GIN-Win-Optimizer_v035`, `ProductName` = `GIN-Win-Optimizer_v035`, `ProductVersion` = `v035`, `FileVersion` = `v035` (`0.35.0.0`).
   - Deployed to local Samba cloud storage (`/storage/soft/WIN-FLASH/Util-WINDOWS/`), MEGA cloud (`/MEGA/WIN-FLASH/Util-WINDOWS/`), DE-222 node cache, and Desktop (`/MEGA/DOCS/desktop/`).


---

## 🚀 RELEASE v036: 93% BINARY SIZE REDUCTION (FROM 2.45 MB TO 174 KB) VIA NATIVE CSC.EXE & 100% TURNKEY ZERO-PROMPT EXECUTION

> **DATE:** November 3, 2026  
> **TASK SUMMARY:** Drastically reduce `GIN-Win-Optimizer.exe` size (from 2.45 MB down to micro-footprint) and strictly adhere to 100% autonomous turnkey execution without redundant user prompts.

### 🔍 ANALYSIS & ENGINEERING SOLUTIONS
1. **Cause of Binary Bloat in v034/v035:**
   - The Go compiler (`main.go`) was used to build `.exe`, statically bundling the entire heavy Go runtime (Garbage Collector, goroutine scheduler, type tables) into the PE file, exceeding 2.45 MB.
2. **Migration to Native Windows C# Compiler (`csc.exe`):**
   - Developed a native C# launcher `Program.cs`, compiled using standard `csc.exe` (`C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe`).
   - Binary size dropped from **2,461,696 bytes** to **174,592 bytes (170 KB)** — a **93% reduction**!
   - The `.exe` binary is now even smaller than the uncompressed source `.cmd` script (~242 KB), as it embeds the gzip-compressed `engine.ps1.gz` engine (52 KB) and native multi-layer icon.
3. **100% Feature Parity Preserved:**
   - Windows GUI subsystem (`/target:winexe`), zero console flicker (`ProcessWindowStyle.Hidden`, `CreateNoWindow = true`).
   - Embedded `requireAdministrator` manifest with standard UAC shield.
   - Windows kernel mutex `Local\GIN_WIN_OPTIMIZER_MUTEX` that brings an existing window to the foreground.
   - PE file metadata: version `v036` (`0.36.0.0`), company and copyright `VladiMIR+AI`.
4. **Synchronization & Retention:**
   - 2-version policy: retained `GIN-Win-Optimizer.exe`, `GIN-Win-Optimizer_v036.cmd`, and `GIN-Win-Optimizer_v035.cmd`. Deleted obsolete `v034.cmd` from working directories.
   - Synced to `D:\MEGA\WIN-FLASH\Util-WINDOWS\`, `Secret_Privat`, and `Windows_scripts`.

---

## 🚀 RELEASE v038: UNIVERSAL 32-BIT X86 / 64-BIT NATIVE EXE (172 KB), AUTO-MAXIMIZED STARTUP & NETWORK SERVICE PROTECTION (LAN/NEXUSDB/SPOOLER)

> **DATE:** November 4, 2026  
> **TASK SUMMARY:** Ensure 100% compatibility of `GIN-Win-Optimizer.exe` with 32-bit Windows 10 Pro (x86) while maintaining micro-size (172 KB), automatic Fullscreen Maximized window launch, and elimination of network collisions (auto-start for network discovery, printing, and accounting database services).

### 🔍 ANALYSIS & ENGINEERING SOLUTIONS
1. **Windows 10 32-bit Incompatibility Issue:**
   - Previously, `GIN-Win-Optimizer.exe` was compiled with the `x64` flag (PE32+), preventing launch on 32-bit office operating systems (`STATUS_INVALID_IMAGE_NOT_64BIT`).
   - Rebuilt in pure **PE32 Intel 80386 (x86)** format. This architecture is universal: runs natively on 32-bit OSes and runs via standard WOW64 on 64-bit OSes.
2. **Dual-Path PowerShell Resolver (Sysnative vs System32):**
   - Implemented smart PowerShell launch routing: on 64-bit Windows, the 32-bit launcher invokes the native 64-bit PowerShell via `C:\Windows\Sysnative\WindowsPowerShell\v1.0\powershell.exe` (full access to the 64-bit registry), whereas on 32-bit Windows it invokes the standard `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`.
3. **Protection of Network Resources, Printing, and Databases (Ultarix Standard):**
   - Guaranteed auto-start (`Automatic` + `Start-Service`) for services:
     - `FDResPub` (Function Discovery Resource Publication)
     - `fdPHost` (Function Discovery Provider Host)
     - `LanmanWorkstation` and `LanmanServer` (SMB network access)
     - `lmhosts` and `Dnscache` (Network name resolution)
     - `Spooler` (Print Spooler)
     - `FSServer412Service` (NexusDB Server V4 / FORM studio)
   - Enabled system policies:
     - `EnableLinkedConnections = 1` (visibility of mapped network drives `E:`, `S:`, `Z:` in elevated administrator sessions).
     - `AllowInsecureGuestAuth = 1` (unhindered access to network shares).
4. **Guaranteed Fullscreen Maximized Launch:**
   - Locked in both XAML (`WindowState="Maximized"`) and PowerShell code (`$window.WindowState = [System.Windows.WindowState]::Maximized`).
5. **Retention & Delivery:**
   - Current versions: `GIN-Win-Optimizer.exe`, `GIN-Win-Optimizer_v038.cmd`, `GIN-Win-Optimizer_v037.cmd`.
   - Deployed to `D:\MEGA\WIN-FLASH\Util-WINDOWS\` (`/storage/soft/WIN-FLASH/Util-WINDOWS/`).
