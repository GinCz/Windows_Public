
## [2026-12-11] GIN-Win-Optimizer v062
- **Fix:** Set desktop "This PC" icon (`HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}`) `(Default)` value to `$env:COMPUTERNAME` when `chk_ui_show_this_pc` is enabled, so the desktop icon keeps the computer's network name instead of resetting to "This PC".
- **Deployment:** Generated `GIN-Win-Optimizer_v062.cmd` and `GIN-Win-Optimizer_v062.zip`; deployed to `D:\MEGA\WIN-FLASH\Util-WINDOWS\` and `D:\MEGA\DOCS\desktop\`.


## [2026-12-12] Windows Installers: Pre-Download Existence Check in PowerShell
- **Change:** Updated 1-click PowerShell launch & download commands in `README.md` across Windows projects to check whether the target installer/script already exists and is non-empty (`if (-not (Test-Path $f) -or (Get-Item $f).Length -eq 0)`) before downloading.
- **Files updated:**
  - `projects/GIN-Wallpaper/README.md`
  - `Windows/GIN-Wallpaper/README.md`
  - `Windows/GIN-NetScan/README.md`
  - `Windows/GIN-NetSpeed/README.md`
  - `Windows/GIN-Win-Optimizer/README.md`
  - `Windows/CODEX_ChatGPT/README.md`


## [2026-12-13] GIN-Win-Optimizer v066
- **Changes:**
  - Separated font size (`cmbSetupFontSize`: `(Auto)`, `10 pt`–`15 pt`) from font style (`cmbSetupFont`) in Quick Setup Bar.
  - Synchronized `txtSetupHostname` -> `txtSetupDescription` and unified Computer NetBIOS Name, `srvcomment`, and Desktop "This PC" CLSID `{20D04FE0-3AEA-1069-A2D8-08002B30309D}` `(Default)` label so all three share one name and never reset to "Этот компьютер".
- **Deployment:** Built `GIN-Win-Optimizer_v066.cmd` and `GIN-Win-Optimizer_v066.zip`, purged `v064`, delivered to MEGA `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`, and pushed to GitHub.


## [2026-12-13] GIN-Win-Optimizer v067 (Hotfix)
- **Fix:** Restored `@(` array prefix in `$xamlBase64 = (@(...) -join '')` in `engine.ps1`, resolving the PowerShell `ParseException` on startup.
- **Deployment:** Built `GIN-Win-Optimizer_v067.cmd` and `GIN-Win-Optimizer_v067.zip`, purged `v066`, delivered to MEGA `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`, and pushed to GitHub.


## [2026-12-13] GIN-Win-Optimizer v073
- **Fixes:**
  - Fixed rogue `.\HKCU\` directory creation in working directory by passing `"HKCU:"` (with colon) to `$configureUserHive` in `engine.ps1`.
  - Fixed Desktop "This PC" (`{20D04FE0-3AEA-1069-A2D8-08002B30309D}`) icon renaming: enforces `$unifiedName` on both `(Default)` and `LocalizedString` across `HKCU`, active `HKEY_USERS\S-1-5-21-*`, and `HKCU:\Software\Classes\CLSID` instead of skipping when `"Мой компьютер"` / `"Этот компьютер"` is present.
- **Deployment:** Built `GIN-Win-Optimizer_v073.cmd` and `GIN-Win-Optimizer_v073.zip` (purged `v071`), uploaded to MEGA `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/` via `de222`, and pushed to `GinCz/Windows_scripts`.


## [2026-12-13] GIN-Win-Optimizer v074
- **Fixes:**
  - **Sort by Type in All Folders:** Enforced `SortByList = "prop:System.ItemTypeText;System.ItemNameDisplay"` and `LogicalViewMode = 4` directly in `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\FolderTypes\*\TopViews\*` (64-bit & 32-bit) via `SeRestorePrivilege` (`REG_OPTION_BACKUP_RESTORE`), since Windows 10/11 ignores `HKCU\...\FolderTypes`.
  - **Desktop "This PC" Icon Name (`Set-GinThisPcIconName`):** Pure .NET 64/32-bit `RegistryKey` enforcement across `Explorer\CLSID` and `Classes\CLSID` (`HKCU` + `HKU\S-1-5-21-*` + `_Classes`), preserving manual custom names (e.g. `Vlad`) or applying Quick Setup hostname, re-asserted while `explorer.exe` is stopped.
  - **Live DPI-Aware Explorer Font Size (10–18 pt):** Added Win32 `SystemParametersInfoW` (`SPI_SETICONTITLELOGFONT` + `SPI_SETNONCLIENTMETRICS`) with real monitor DPI + proportional `Accessibility\TextScaleFactor` (without `chk_ui_text_scale_110` overwrite).
  - **Cleanup & Delivery:** Purged `/MEGA/DOCS/desktop/HKCU` and obsolete versions in MEGA; uploaded `GIN-Win-Optimizer_v074.cmd` to `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/` (retaining `v074` & `v073`).


## [2026-12-14] MEGAsync_5.16_Setup_v001 (Classic Red Tray Icon + Update Lock)
- **Root Cause & Hosting:** Official `mega.nz/MEGAsyncSetup64.exe` always serves the latest monochrome black-icon release, and MEGAsync's built-in `MEGAupdater.exe` silently overwrites older installs. Published `MEGAsync_5.16.exe` (78.7 MB, SHA-256 `995E2FA47947C7101428A83506C01884AEBA314BB0B31874A66F17630177C0D7`) to GitHub Releases (`GinCz/Windows_Public` tag `megasync-v5.16`) for fast, zero-auth direct CDN delivery.
- **Installer (`Windows/MEGA/MEGAsync_5.16_Setup_v001.cmd`):**
  - Auto-elevates to Administrator (`fltmc` + `Start-Process -Verb RunAs`), UTF-8 without BOM, CRLF line endings.
  - Hybrid source: checks local `%~dp0MEGAsync_5.16.exe` first with SHA-256 verification; falls back to GitHub Releases CDN with TLS 1.2 + live 70-char progress bar and SHA-256 verification.
  - Stops running `MEGAsync.exe`/`MEGAupdater.exe`, runs silent NSIS install (`/S`), and permanently locks auto-updates via IFEO (`HKLM\...\Image File Execution Options\MEGAupdater.exe` -> `rundll32.exe`) plus renaming `MEGAupdater.exe` -> `MEGAupdater.exe.bak`.
- **Deployment:** Generated companion `MEGAsync_5.16_Setup_v001.zip`, uploaded `MEGAsync_5.16_Setup_v001.cmd` to MEGA `/MEGA/WIN-FLASH/Util-WINDOWS/N E T/CLOUDs/MEGA/`, and pushed to `GinCz/Windows_scripts`.

### 2026-12-17 вЂ” GIN-Voice v067: recover from Groq dictation rate limits

- Diagnosis: v066 recorded normally, but Groq returned HTTP 429 with 100/100 daily requests used for Whisper Large v3. A long recording lost both chunks. Whisper Large v3 Turbo accepted the same account and audio format.
- Fix: retry once on Turbo after HTTP 429 in dictation and the Settings check. Report an explicit localized rate-limit error if both models are limited; do not silently insert incomplete text when a chunk is rate-limited on both.
- Verification: DE-222 safe_build; Windows tests passed for primary success, fallback, dual rate limit, and invalid key. Live API accepted a synthetic speech sample, and the installed v067 initialized its F4 hook. Microphone and paste with real user speech were not exercised.
- Delivery: v067 was copied to the MEGA desktop and MUSIC mirror. SHA-256: 762ff758e2e68194e899aa9edc59606e9ef3e59bf926e21fb49e862de550c865. Rollback: reinstall v066 from the retained installer; the previous local executable was backed up before updating.

### 2026-12-17 - GIN-Voice v068: local dictation log

- Add a Settings toggle, five retention options, and an Open dictation log button. New installations and upgrades default to enabled for 30 days.
- Store new successful dictations locally in UTF-8 in dictation.txt, grouped by local date and timestamped per line. Expired days are pruned on startup and at midnight, and when retention changes. Turning logging off stops new entries; the existing short tray history stays independent.
- Verification: Windows regression tests passed for UTF-8, grouping, disabling, calendar cutoffs, pruning, migration, and existing Groq fallback. The installed v068 Settings window was inspected and verified checked, with 30 days selected and all five options present.
- Built on DE-222 via safe_build; SHA-256: 064c94b31bdc04f7259f45296a7ba54edf10392f5ec6f5f45686037dbf1a08c7. Delivered to both MEGA mirrors. Rollback: reinstall retained v067; local v067 binary and configuration backed up before updating.


## [2026-12-21] GIN-PDF-RW (v033) & GIN-DNS-Switch (v014) README Screenshots & Changelog Update
- **Screenshots Added:**
  - `GIN-PDF-RW/assets/preview.png` (from `D:\MEGA\DOCS\desktop\PDF.png`, `v033` interface)
  - `Windows/GIN-DNS-Switch/assets/preview.png` & `projects/GIN-DNS-Switch/assets/preview.png` (from `D:\MEGA\DOCS\desktop\DNS.png`, `v014` interface)
- **Documentation Updates (English):**
  - `GIN-PDF-RW/README.md`: Updated to `v033`, embedded `assets/preview.png`, consolidated to a single 1-click download (`GIN-PDF-RW_v033_Setup.exe`), and added full `v020`–`v033` Version History table.
  - `Windows/GIN-DNS-Switch/README.md` & `projects/GIN-DNS-Switch/README.md`: Updated all feature highlights and screenshot references to `v014`, consolidated to a single 1-click download (`GIN-DNS-Switch_v014_Setup.exe`), and included complete `v004`–`v014` Version History table.


## [2026-12-21] GIN-Voice (v072) Screenshot, Download Link, Changelog & Public Repos Audit
- **Screenshot Added:**
  - `Windows/GIN-Voice/assets/preview.png` (from `D:\MEGA\DOCS\desktop\Voice.png`, `v072` Settings & Control Center; Groq API key fields masked for public repo safety while preserving full `893x778` PNG quality).
- **GIN-Voice Updates (`v072`):**
  - Added `Windows/GIN-Voice/GIN-Voice_Setup_v072.exe` and updated `Windows/GIN-Voice/GIN-Voice_Setup.exe` from `v072` `GIN-Voice.exe`; removed outdated `GIN-Voice_Setup_v052.exe`.
  - Rewrote `Windows/GIN-Voice/README.md` in English with `v072` 1-click download badge/table, embedded `assets/preview.png`, key capabilities (`v071`–`v072` 3-key quality-only failover, `v068` dictation log, 18 languages, HUD, auto-dictionary), `v065`–`v072` Version History table, and hashtags.
  - Updated `README.md` and `Windows/README.md` links for `GIN-Voice` to `v072` (`GIN-Voice_Setup_v072.exe`).
- **Public Repos Tagging:**
  - Added `#Tags & Topics` sections to `Windows/GIN-VPN/README.md` and `GIN-Desktop/README.md` (and `Android/README.md`).

## [2026-12-21] WinUtil_VladiMIR Preview Image & Tags
- Added `projects/WinUtil_VladiMIR/assets/preview.jpg` (from `D:\MEGA\DOCS\desktop\LinkedIn_WinUtil.jpg`) and embedded it in `projects/WinUtil_VladiMIR/README.md` along with `#Tags & Topics`.

## [2026-12-21] GIN-IT (WinUtil_VladiMIR) Real UI Screenshot
- Replaced generic `projects/WinUtil_VladiMIR/assets/preview.jpg` with the actual `GIN-IT` (`v2026-08-30`) UI screenshot as lossless `projects/WinUtil_VladiMIR/assets/preview.png` (`1245x861`) and updated `projects/WinUtil_VladiMIR/README.md` (`alt="GIN-IT (WinUtil VladiMIR Edition)"`).
- Verified all 5 project screenshots across public repositories (`Windows_Public` and `Android`): `GIN-DNS-Switch`, `GIN-Cinema`, `GIN-PDF-RW`, `GIN-Voice` (with masked Groq API keys), and `GIN-IT` (`WinUtil_VladiMIR`).

## [2026-12-23] GIN-PDF-RW v037 — Tight Window Mode Fix & Page-Range Printing
- **Root Causes:**
  1. `ExitFullscreenToWindow()` changed `WindowStyle` to `SingleBorderWindow` before `WindowState = WindowState.Normal` while the window had started maximized borderless (`WindowStyle.None`), causing Win32 `SW_RESTORE`/`SetWindowPlacement` to snap the restored window to full work-area width (`1920x1040`) instead of tightly wrapping the PDF sheet.
  2. `ExecutePrint()` did not set `UserPageRangeEnabled = true`, `CurrentPageEnabled = true`, or `MinPage`/`MaxPage` on `PrintDialog`, and always called `printDialog.PrintVisual(pageBorder, ...)` (printing only the currently displayed page).
- **Fixes (`GIN-PDF-RW/src/App.cs`, `Setup.cs`, `Uninstall.cs`, `build.cmd`):**
  1. Reordered `ExitFullscreenToWindow()` to restore `WindowState.Normal` before `WindowStyle.SingleBorderWindow`, reduced initial `BuildUi()` size to `720x920`, and re-applied the calculated tight PDF bounds (`Width`, `Height`, `Left`, `Top`) + `DoFitPage()` via `DispatcherPriority.Background`.
  2. Enabled `UserPageRangeEnabled`, `CurrentPageEnabled`, `MinPage = 1`, `MaxPage = totalPages` in `ExecutePrint()` and added `PdfPageRangePaginator : DocumentPaginator` to render and print `AllPages`, `CurrentPage`, or `UserPages` (e.g. page `3` or `2-5`) at high resolution via `NativePdfRenderer.RenderPage`.
- **Build & Delivery:** Built `GIN-PDF-RW_v037_Setup.exe` via GitHub Actions (`windows-latest`, run `51335349500`), updated `GIN-PDF-RW/releases/` and `src/version.json`, and uploaded `GIN-Voice_Setup_v037_Setup.exe` -> `/MEGA/DOCS/desktop/`.

## [2026-12-30 12:18] GIN-Voice v073 — Bulletproof Auto-Paste Release [Antigravity_Home]
- Released `GIN-Voice_Setup_v073.exe` and `GIN-Voice.exe` (`v073`, SHA-256 `E69E98A6FC46A2F032D400DBDB7056E634FE62F0D66250492AB5CAD9CCE9597D`).
- Replaced legacy `keybd_event` with atomic `SendInput` (`VK_LCONTROL` + `'V'`), added `waitClipboardFree` guard against Windows Clipboard History (`cbdhsvc`) lock contention, added stuck-modifier cleanup, and hardened target window focus restoration via `AttachThreadInput`.
- Synced `README.md`, `CHANGELOG.md`, `HELP.md`, `setup_guide.html`, `version.json`, `version.txt`, and `app.rc`.
