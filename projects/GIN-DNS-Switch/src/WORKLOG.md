# 📋 WORKLOG: GIN-DNS-Switch

## [v014] — 2026-12-07
- **Open Full Network Connections Control Panel (`ncpa.cpl`):**
  - Replaced single-adapter properties opener (`Open-AdapterProperties`) with `Open-NetworkConnections`, launching `ncpa.cpl` (Control Panel -> Network and Internet -> Network Connections, with `explorer.exe shell:::{7007ACC7-3202-11D1-AAD2-00805FC1270E}` fallback) so all network adapters are visible and accessible directly.
  - Updated button labels (`BtnAdapter` / `BtnAdapterDone`) across `EN`, `RU` (`⚙ Сетевые подключения`), and `CS`.
- **Version & Delivery:** Incremented version to `v014`, rebuilt `GIN-DNS-Switch_v014_Setup.exe`, and delivered to MEGA Desktop and WIN-FLASH (rotating out old releases).

## [v013] — 2026-12-07
- **Multi-Adapter Checkbox Selector (Wi-Fi + Wired Ethernet):**
  - Added `Get-PhysicalAdapters` to discover all physical network adapters (both connected `Up` and `Disconnected` LAN/Wi-Fi adapters, excluding virtual interfaces like VirtualBox, VMware, Hyper-V, Loopback, Wintun, WireGuard, TAP, Npcap, Bluetooth).
  - Added a `Target adapters:` (`Целевые адаптеры:` / `Cílové adaptéry:`) `WrapPanel` in the WPF UI with custom dark-mode checkboxes; **all discovered physical adapters are checked by default**.
  - Updated `Apply-DnsSettings` so NetTCPIP, `netsh` (IPv4 + IPv6), and WMI `SetDNSServerSearchOrder` target **strictly the checked adapters** instead of all `IPEnabled` NICs.
  - Added validation if all adapters are unchecked (`ErrNoAdapter` warning) and countdown cancellation when toggling checkboxes.
- **Version & Delivery:** Incremented version to `v013` (`version.json`, `app.rc`, `uninstaller/app.rc`, `installer.go`, `README.md`), built `GIN-DNS-Switch_v013_Setup.exe`, and delivered to MEGA (`/MEGA/WIN-FLASH/Util-WINDOWS/N E T/` and `/MEGA/DOCS/desktop/`).

## [Config & Directives] — 2026-11-16
- **Default Release Delivery Paths Fixed (Vladimir):**
  - Strictly 2 target directories established and fixed for all subsequent versions of `GIN-DNS-Switch_vXXX_Setup.exe`:
    1. Utilities / Archive: `D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\` (MEGA cloud: `/MEGA/WIN-FLASH/Util-WINDOWS/N E T/`).
    2. Cloud Desktop: `D:\MEGA\DOCS\desktop\` (MEGA cloud: `/MEGA/DOCS/desktop/`).
  - Created `RULES.md`, updated `version.json` (`release_targets`), and updated build script `build_release.sh` for automatic dual-target upload via `mega-put`.
  - Current release `v012` synchronized to both target directories.

## [v012] — 2026-11-08
- **Priority Targeting of Physical Realtek Adapter (Excluding VirtualBox Host-Only):**
  - Added `Get-PrimaryActiveAdapter`: identifies the physical network adapter via default gateway route (`0.0.0.0/0`) and `Virtual = $false` flag.
  - 100% excluded VirtualBox, VMware, Hyper-V, and Loopback virtual interfaces from `Apply-DnsSettings`, `Get-CurrentDnsState`, and `Open-AdapterProperties`.
  - The "⚙ Adapter Settings" button now opens properties of the actual physical adapter (`Ethernet` / `Realtek USB GbE Family Controller`) rather than VirtualBox's virtual `Ethernet 2`.
- **Build & Delivery:** Installer `GIN-DNS-Switch_v012_Setup.exe` cleanly built on DE-222 and uploaded to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v012_Setup.exe`).

## [v011] — 2026-11-08
- **Root Fix for Repeated DNS Application (Re-enabling BtnApply):** Resolved the issue where the "APPLY SETTINGS" button stayed disabled after the first application.
  - Clicking "Adapter Settings" stops the countdown, opens the properties window, and immediately re-enables the Apply button (`IsEnabled = $true`).
  - Selecting any other profile radio button among the 6 options instantly resets the close timer, hides the adapter button, and re-enables the Apply button (`IsEnabled = $true`).
  - Exiting the countdown loop on cancellation guarantees the Apply button remains active. You can now switch any profiles consecutively without restarting the app.
- **Desktop Cleanup — Strictly Single Versioned Installer:** Removed all unversioned duplicates (`GIN-DNS-Switch_Setup.exe`) and old builds (`v008`, `v009`, `v010`) from MEGA Desktop (`/MEGA/DOCS/desktop/`). Kept strictly one file: `GIN-DNS-Switch_v011_Setup.exe`.
- **Build & Delivery:** Installer `GIN-DNS-Switch_v011_Setup.exe` cleanly built on DE-222 and uploaded to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v011_Setup.exe`).

## [v010] — 2026-11-08
- **Silent English Installer with Auto-Launch:** Installer translated to English, popup windows (`MessageBox`) completely removed. Files extract in a fraction of a second and `GIN-DNS-Switch.cmd` launches automatically.
- **Bright Highlight for Selected Card:** The active radio button's circular left icon now glows brightly in neon accent color with a high-contrast 2px white border, and the card is highlighted with a bright outline (`#38BDF8`). The selected profile is visible immediately.
- **English by Default & Language Persistence:** Languages ordered (`EN`, `RU`, `CS`), with English set as default. User selection is saved in the Registry (`HKCU:\Software\GIN-DNS-Switch\Language`) and restored on every subsequent launch.
- **Localized GitHub Logo Tooltip:** The `VladiMIR + AI` link tooltip is fully localized for EN, RU, and CS (`GitHub page (https://github.com/GinCz/)`).
- **10-Second Timer & "Adapter Settings" Button:**
  - Auto-close timeout increased from 3 to 10 seconds.
  - An interactive `⚙ Adapter Settings ({0})` button appears in the countdown bar.
  - Clicking it cancels the timer, keeps the window open, and opens the configured adapter's properties window via Shell Namespace 49 to disable IPv6 and verify IPv4.
- **Build & Delivery:** Installer `GIN-DNS-Switch_v010_Setup.exe` cleanly built on DE-222 and uploaded to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v010_Setup.exe`).

## [v009] — 2026-11-08
- **Root Fix for "Cannot find property Text on this object" Crash:** Inside `BtnApply`, the `TxtBtnApply` element was placed inside a XAML `<ControlTemplate>`, causing `$window.FindName("TxtBtnApply")` to return `$null` and throw a RuntimeException when writing `.Text`. Button text is now set properly via `BtnApply`'s `ContentPresenter`, and all control references were verified by automated audit (0 errors).
- **Build & Delivery:** Installer `GIN-DNS-Switch_v009_Setup.exe` cleanly rebuilt in Go and uploaded to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v009_Setup.exe`).

## [v008] — 2026-11-08
- **Single File Without Duplicates:** Only one file `GIN-DNS-Switch.cmd` is now created in `C:\Program Files\GIN-DNS-Switch\` (versioned duplicate file removed; installer automatically cleans up any old versioned copies).
- **Dedicated Uninstaller Icon:** Generated and embedded a custom high-contrast red trash/uninstall icon for `Uninstall.exe` via Win32 `.syso` resource.
- **Compact Header & Scroll Removal:**
  - Single-line header: `GIN-DNS-Switch • Windows DNS Switcher` on the left, language buttons `RU | EN | CS` on the right.
  - Removed the "Select system-wide DNS profile" subtitle line.
  - Removed `ScrollViewer`; window auto-sizes to height (`SizeToContent="Height"`), fitting all 6 cards cleanly without scrolling.
- **Exact Card Order (1–6):**
  1. 🟢 **AdGuard DNS** (`94.140.14.14` • `94.140.15.15`) — Ad-free
  2. 🌸 **AdGuard Family** (`94.140.14.15` • `94.140.15.16`) — Kids & SafeSearch
  3. 🔵 **Google + Cloudflare** (`8.8.8.8` • `1.1.1.1`) — Max speed & streaming
  4. 🟣 **Quad9 Security** (`9.9.9.9` • `149.112.112.112`) — Malware protection
  5. 🟡 **Yandex.DNS** (`77.88.8.8` • `77.88.8.1`) — Russia, Certificates, Gosuslugi
  6. 🔴 **ISP Default DNS** — Clean DHCP / Router (last position)
- **"Update" Button Fix:** Moved to the UI thread via Dispatcher. If already up to date (`v008`), the button turns green `✔ Latest version installed (v008)`, plays a soft single chime, and the app does **NOT** close.
- **Installer & Delivery:** `GIN-DNS-Switch_v008_Setup.exe` cleanly compiled in Go on DE-222 and delivered to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v008_Setup.exe`).

## [v007] — 2026-11-08
- **Rollback to Reference Stable Architecture v004:** Full return to proven, working v004 code (triple DNS application engine: WMI + NetTCPIP + Netsh, 6 profiles, clean startup without parser exceptions).
- **Eliminated "Name '#' is not recognized" Error:** Cleaned source files of experimental blocks and hidden BOM bytes. Verified with PowerShell AST parser — 0 syntax errors, 0 unrecognized commands.
- **Clean Build & Delivery:** Installer `GIN-DNS-Switch_v007_Setup.exe` compiled in Go for Windows amd64 on build node DE-222 and uploaded directly to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-DNS-Switch_v007_Setup.exe`). Removed intermediate `v005` and `v006` files.

## [v006] — 2026-11-08
- **Root Cause Found:** DNS application and "Update" ran inside `[ThreadPool]::QueueUserWorkItem` — PowerShell scriptblocks in a thread pool lack a runspace, so the code silently failed to execute (DNS was not written, "Update" closed the app).
- Everything now runs on the UI thread with live redraws. DNS is written to registry `Tcpip\Parameters\Interfaces\{GUID}\NameServer` (matching the IPv4 dialog) + WMI + `netsh validate=no` + NetTCPIP, followed by read-back verification. Errors display a red status line without closing the window, logged to `%TEMP%\GIN-DNS-Switch.log`.
- **Hotfix 04e619a (UTF-8 BOM Clean):** Fixed critical `CommandNotFoundException` (`Name '#' is not recognized`). An invisible UTF-8 BOM (`\xef\xbb\xbf`) had slipped in before a `#` comment on line 647, causing `Invoke-Expression` to parse it as a command name. Stripped all hidden BOM bytes, rebuilt in Go, and uploaded to Desktop.
- Installer: `GIN-DNS-Switch_v006_Setup.exe`.

## [v005] — 2026-11-08
- Compact UI: single-line header "Smart DNS Switcher" + RU/EN/CS, removed "Select profile" line, removed ScrollViewer, `SizeToContent` window (no scroll).
- New order: AdGuard → AdGuard Family → Google+Cloudflare → Quad9 → Yandex → ISP Default DNS.
- Installer: `GIN-DNS-Switch_v005_Setup.exe` (MEGA Desktop + Util-WINDOWS).

## [v004] — 2026-11-08
- **Status:** 🟢 Release Ready (v004 Critical Reliability & Architecture Release)
- **Task Initiator:** Vladimir (fixing DNS application on active USB/Ethernet adapter, reworking uninstaller following GIN-Wallpaper/GIN-VPN pattern, smart Update button with version check without closing, removing duplicate Cloudflare 1.1.1.1, mandatory version in installer filename `GIN-DNS-Switch_v004_Setup.exe`).
- **Architecture & Key Fixes:**
  1. **Triple-Engine DNS Application Architecture:**
     - Previously, running NetTCPIP cmdlets asynchronously via raw ThreadPool could lose session context or privileges.
     - Implemented a robust 3-layer application algorithm:
       1) **WMI `Win32_NetworkAdapterConfiguration.SetDNSServerSearchOrder`** — universal Windows standard, reliably changes DNS on Realtek USB GbE, PCI, and Wi-Fi NICs.
       2) **NetTCPIP `Set-DnsClientServerAddress`** — updates the modern Windows network profile stack.
       3) **`netsh interface ipv4 set dnsservers`** — direct console binding to active network interfaces.
     - Step 1 now explicitly prints the reconfigured adapter name: `[✓] Network adapters configured successfully (Realtek USB/Ethernet)`.
  2. **In-Process UAC Check:**
     - Added strict `WindowsPrincipal.IsInRole(Administrator)` inside PowerShell; automatically relaunches with `-Verb RunAs` if not elevated.
  3. **Smart "Update" Button:**
     - Queries `version.json` on GitHub.
     - If already on latest (`v004`): **the app does NOT close**, displays a bright green checkmark `✔ Latest version installed (v004)`, plays a soft single chime, and resets after 3 seconds.
     - If a newer version exists on GitHub: downloads the code, plays signature **double chime**, shows `✔ Updated!`, and silently restarts the script.
  4. **Native Uninstaller `Uninstall.exe` (GIN-Wallpaper Standard):**
     - Written in Go and compiled to `Uninstall.exe` (1.6 MB).
     - Copies itself to `%TEMP%` on launch, releases locks on `C:\Program Files\GIN-DNS-Switch\`, removes all registry keys (`HKLM` and `HKCU`), cleans Desktop and Start Menu shortcuts, deletes the program folder, and self-deletes.
  5. **Profile Consolidation:**
     - Removed standalone 7th Cloudflare 1.1.1.1 entry.
     - Kept 6 clean profiles:
       1) 🟢 **AdGuard DNS** (`94.140.14.14` • `94.140.15.15`) — Ad-free
       2) 🔵 **Google + Cloudflare** (`8.8.8.8` • `1.1.1.1`) — Speed, streaming & banking
       3) 🔴 **ISP Default DNS** — Clean DHCP / Router
       4) 🟡 **Yandex.DNS** (`77.88.8.8` • `77.88.8.1`) — Russia, Gosuslugi, Sber, MinTsifry certs
       5) 🟣 **Quad9 Security** (`9.9.9.9` • `149.112.112.112`) — Antivirus & phishing
       6) 🌸 **Family DNS** (`94.140.14.15` • `94.140.15.16`) — Kids safe mode 18+
  6. **Versioned Installer Naming Standard:**
     - Strictly versioned filename: `GIN-DNS-Switch_v004_Setup.exe`.
     - Uploaded to MEGA Cloud Desktop: `MEGA/DOCS/desktop/GIN-DNS-Switch_v004_Setup.exe`.
     - Old unversioned files on Desktop removed.

## [v003] — 2026-11-07
- Auto-update and Yandex.DNS.

## [v002] — 2026-11-07
- White vector SVG icons.

## [v001] — 2026-11-07
- Initial release.
