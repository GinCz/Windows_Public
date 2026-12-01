# 📜 GIN-VPN: Changelog and Version History

> **Project:** GIN-VPN by VladiMIR+AI  
> **Repository:** [Windows_Public / GIN-VPN ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-VPN)  
> **Author:** Vladimir Bulantsev ([GinCz ↗](https://github.com/GinCz))  
> **Purpose:** Complete interactive chronological log of releases, censorship-circumvention protocols, and architectural improvements.

---

## 🔬 Detailed Version Breakdown (Interactive Log)

*(Click any release header below to expand or collapse details)*

<details open>
<summary><b>🔥 Release v097 (30.11.2026) — HTML/403 Protection in IP Detection and Strict net.ParseIP Validation [Current Version]</b></summary>
<br>

* **Key Changes:**
  - **🛡️ 100% Protection Against HTML Errors (403 Forbidden / WAF) in Tray & Diagnostics:**
    - Fixed a critical external IP parser vulnerability (`detectOriginalISPAsync`) where raw HTML from an Nginx 403 error page could appear in the system tray and diagnostics window.
    - Added strict HTTP status code validation (`r.StatusCode == http.StatusOK`) when polling all external IP detection endpoints.
  - **🌐 Strict IP Format Validation (`net.ParseIP`):**
    - Every incoming response is validated against IPv4/IPv6 syntax (`net.ParseIP(cleanIP)`). Invalid responses, HTML tags, and server error pages are immediately discarded.
    - Optimized closing of network response descriptors (`r.Body.Close()`) on every loop iteration without descriptor leaks.
  - **🚀 Priority for Proven DoH/CDN Endpoints:**
    - Primary polling targets independent lightweight endpoints (`api.ipify.org`, `icanhazip.com`) protected against accidental web server blocks.
  - **⚙️ Built with Go 1.20.14 (`/opt/go1.20`):**
    - Full compatibility preserved with Windows 7 SP1 x64, Windows 8, Windows 10, and Windows 11.

</details>

<details>
<summary><b>Release v096 (27.11.2026) — Auto-Connect On/Off Toggle Button with Visual Strikethrough</b></summary>
<br>

* **Key Changes:**
  - **🔘 Interactive Auto-Connect Toggle (`[★ Auto]` / `[⊘ Auto]`):**
    - The button to the right of "Connect" ("▶ Start") now functions as a full auto-connect toggle switch.
    - When auto-connect is disabled, the word **"Auto" on the button is visually crossed out with a bright red line**, the background switches to muted dark gray, and the tooltip shows: *"⊘ Auto-connect DISABLED (click to enable auto-start)"*.
    - When auto-connect is enabled, the button returns to the active blue 3D mode displaying `★ Auto`.
  - **🛡️ Blocking Automatic Connection at Startup:**
    - If auto-connect is disabled by the user, the program **does not automatically connect to a server on launch**, instead opening the main window in a clean Standby state until the user manually enables auto-connect or clicks Connect.
  - **💾 Reliable State Persistence in Settings and Registry:**
    - The `AutoConnect` flag is persisted in JSON configuration (`settings.json`) and in the Windows Registry (`HKCU\Software\VladiMIR\GIN-VPN\AutoConnect`), fully preserving the user's choice across restarts.
  - **📊 Indicator Synchronization in Server List:**
    - The first column of the server list displays `✔` for the selected default server when auto-connect is active, and `⊘` when temporarily disabled via the toggle.

</details>

<details>
<summary><b>Release v095 (07.11.2026) — Windows 7 Compatibility Hotfix: Built Strictly with Go 1.20.14 (`/opt/go1.20`)</b></summary>
<br>

* **Key Changes:**
  - **⚙️ Forced Compilation on Canonical Go 1.20.14 Toolchain (`/opt/go1.20`):**
    - Fixed a critical regression in v094 that was mistakenly compiled with system Go 1.22. Starting with Go 1.21, Google dropped Windows 7 support, causing the binary to fail to launch (`KERNEL32.dll` entry point error).
    - v095 is built with Go 1.20.14, preserving full support for Windows 7 SP1 x64, Windows 8/8.1, and Server 2008 R2.
  - **🛡️ Includes All Subscription Mirror and EU Node Updates from v094:**
    - Purged obsolete mirrors and updated fallback RU and EU route lists.

</details>

<details>
<summary><b>Release v094 (05.11.2026) — Subscription Mirror Cleanup and Expanded European Node Collector</b></summary>
<br>

* **Key Changes:**
  - Removed broken subscription mirrors and migrated subscriptions to direct GitHub Gist and Russian gateways.
  - Version synchronization with the Android v031 mobile client.

</details>

<details>
<summary><b>Release v093 (31.10.2026) — Seamless WinINet Binary Blob Synchronization (`DefaultConnectionSettings`) on Connect/Disconnect in Windows 7</b></summary>
<br>

* **Key Changes:**
  - **🌐 Full Binary Blob Writing for `DefaultConnectionSettings` and `SavedLegacySettings`:**
    - Fixed the issue where internet access dropped while connected on Windows 7.
    - Implemented canonical `INTERNET_PER_CONN_OPTION` binary blob generation:
      - **When enabling VPN (`enabled = true`):** builds a 98-byte blob with flags `0x03` (`PROXY_TYPE_PROXY | PROXY_TYPE_DIRECT`), proxy address `127.0.0.1:10809`, and bypass list. The blob is written directly to the WinINet Registry (`DefaultConnectionSettings` and `SavedLegacySettings`), ensuring Windows 7 browsers (Chrome, Yandex, IE) route all web traffic through the active Xray tunnel.
      - **When disabling VPN (`enabled = false`):** builds a clean 56-byte blob with flag `0x01` (`DIRECT`, direct internet) and zero-length proxy settings, ensuring instant recovery to a direct connection without hangs.
  - **⚙️ Compiled Strictly with Go 1.20.14 Toolchain (`/opt/go1.20`):**
    - 100% compatibility with Windows 7 / 8 / Server 2008 R2 kernels preserved.

</details>

<details>
<summary><b>Release v092 (30.10.2026) — Built on Dedicated Go 1.20.14 Toolchain for 100% Windows 7 / 8 / Server 2008 R2 Kernel Compatibility</b></summary>
<br>

* **Key Changes:**
  - **⚙️ Switched to Target Go 1.20.14 Compiler (`/opt/go1.20`):**
    - Resolved critical Windows 7 incompatibility: starting with Go 1.21, Google officially ended support for Windows 7, 8, and Windows Server 2008/2012, causing binaries built with Go 1.22+ to crash immediately on startup while loading `KERNEL32.dll` (entry point error).
    - The v092 binary is compiled with the canonical Go 1.20.14 toolchain, retaining full native compatibility with Windows 7 SP1 and newer.
  - **🛡️ Preserves All v091 Improvements:**
    - Deep cleanup of `Connections`, `DefaultConnectionSettings`, `SavedLegacySettings`, `ProxyServer`, `ProxyOverride`, `AutoConfigURL`, and `netsh winhttp reset proxy` on tunnel disconnect is fully preserved and verified.

</details>

<details>
<summary><b>Release v091 (30.10.2026) — 100% Windows 7 Compatibility: Deep Proxy Reset (`Connections`, `DefaultConnectionSettings`, `SavedLegacySettings`, `WinHTTP`) on Disconnect</b></summary>
<br>

* **Key Changes:**
  - **🛡️ Deep System Proxy Cleanup on Disconnect for Windows 7 / 8 / 10 / 11:**
    - Fixed a critical Windows 7 bug where clicking "Disconnect" or "Exit" broke internet connectivity with `ERR_SSL_PROTOCOL_ERROR` ("This site can't provide a secure connection") or `ERR_PROXY_CONNECTION_FAILED`.
    - `setWindowsProxy(false, "")` now deterministically performs a full cleanup cycle:
      1. Sets `ProxyEnable = 0`.
      2. Deletes `ProxyServer` from `HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings`.
      3. Deletes `ProxyOverride` and `AutoConfigURL`.
      4. Completely purges connection configuration binary blobs (`reg delete ...\Connections /va /f`), including `DefaultConnectionSettings` and `SavedLegacySettings`.
      5. Runs `netsh winhttp reset proxy` to reset system-wide network services.
      6. Notifies the OS via `InternetSetOptionW` (`INTERNET_OPTION_SETTINGS_CHANGED` and `INTERNET_OPTION_REFRESH`).
  - **🚀 Instant Self-Cleanup in Installers (`GIN-VPN_Installer.exe`, `.cmd`):**
    - Before launch and deployment, the installer now automatically performs deep cleanup of stuck proxy settings, immediately restoring the PC to a clean working state.

</details>

<details>
<summary><b>Release v090 (30.10.2026) — "✕ CANCEL / STOP" Button During Connection, Auto-Failover Isolation to Current Subscription, and Auto-Set Default Server</b></summary>
<br>

* **Key Changes:**
  - **⏹️ "✕ CANCEL / STOP" Button on Right 1/3 of Connect Button:**
    - During connection or auto-failover (`isConnecting == true`), the large button splits smoothly into two parts: left (2/3) shows the blue status bar `● CONNECTING...`, while the right (1/3) shows an orange **`✕ CANCEL`** button.
    - Clicking `✕ CANCEL` (or the status button itself) immediately aborts all connection attempts, stops the Xray core, and returns the UI to its idle state.
  - **🔒 Strict Auto-Failover Isolation Within Current Subscription (No Infinite Loops):**
    - Automatic server failover upon connection failure is now isolated **strictly within the selected subscription** (`p.Subscription == targetSub`).
    - Eliminated infinite cycling ("looping top to bottom indefinitely"): the algorithm checks each server in the current subscription exactly once in order (from fastest to slowest). Once all nodes in the subscription are exhausted, the process stops deterministically with an informative log report.
  - **⭐ Automatic Default Server Assignment on Success (Auto-Default):**
    - As soon as any server from a subscription connects successfully, it is **automatically promoted to the default server (`Default = "✔"`)**.
    - The `✔` checkmark appears immediately in the "Auto" column, settings are saved to local storage, and subsequent launches of GIN-VPN connect directly to this proven working server.

</details>

<details>
<summary><b>Release v089 (30.10.2026) — Auto-Sort Servers by Ping, Fast Handshake (3.5s), Double Error Tone, and Auto-Failover to Next Node</b></summary>
<br>

* **Key Changes:**
  - **⚡ Automatic Server Sorting by Speed When Clicking "~ Ping":**
    - Clicking "~ Ping" (`testSubscriptionPingAsync`) measures TCP ping across all servers, then physically reorders the list in memory and on disk from fastest to slowest (unresponsive servers are placed at the bottom).
    - The list automatically expands, displays the sorted results with latency values, and focuses Server #1 (the fastest node).
  - **🎯 Connect to Currently Selected Table Server:**
    - `toggleVpn()` (`► CONNECT VPN` button) now honors the active selection in the server table: if the fastest server is highlighted, connection initiates directly to that server rather than an arbitrary default profile.
  - **⏱️ Faster Connection Verification (Timeout Reduced from 15s to 3.5s):**
    - Handshake and proxy echo verification timeout through the core was reduced to an optimal 3.5 seconds (replacing the previous 5.5s + 5.5s retry + pauses). Working servers connect in 300–800 ms.
    - Secondary latency checks for DE-222 and RU-109 were moved to an asynchronous background thread so the system proxy activates instantaneously without blocking the UI.
  - **🔊 Double Error Audio Cue:**
    - On connection failure, `playConnectionFailSound()` plays the hardware error chime twice with a 200 ms interval.
  - **🔄 Automatic Failover to Next Server on Failure:**
    - If the selected server fails to respond within 3.5 seconds, the client plays the double error tone and automatically switches to the next server in the sorted list (2nd fastest, then 3rd, etc.) until a stable connection is established.
    - Clicking `✕ DISCONNECT` immediately aborts the auto-failover chain.

</details>

<details>
<summary><b>Release v088 (30.10.2026) — Universal Xray Core v26.10.29 (Windows 7/8/10/11) and Win32 Error Fix</b></summary>
<br>

* **Key Changes:**
  - **🚀 Fixed Xray Startup Error on Windows 7 ("%1 is not a valid Win32 application"):**
    - Embedded the official universal `xray.exe` v26.10.29 binary compiled with PE Subsystem 6.0 header (Windows Vista / Windows 7+).
    - The previous binary required Subsystem 10.0 (Windows 10+), causing the Windows 7 SP1 kernel loader to reject the process with `ERROR_BAD_EXE_FORMAT` (193).
    - The new engine is 100% compatible with Windows 7 SP1 (x64) as well as Windows 10, Windows 11, and Windows Server.
  - **🛡️ Seamless Automatic Core Extraction Update:**
    - Updated the expected core byte-size check in the client to the exact size (34,556,928 bytes), automatically replacing old incompatible cores on first launch without manual user intervention.

</details>

<details>
<summary><b>Release v087 (30.10.2026) — Universal Minimalist Emoji-Free UI, Server Name Cleanup, and Windowless Xray Launch</b></summary>
<br>

* **Key Changes:**
  - **✨ Complete Removal of Flag Surrogates and Stray Letters from Server List:**
    - Implemented `cleanProfileName()`: automatically strips regional indicator flag surrogates (`🇳🇱`, `🇬🇧`, `🇩🇪`, `🇫🇮`, `🇺🇸`) and stray prefix codes, leaving clean names such as `GIN-NL-01`, `GIN-FI-02`, `166_EU_AlexBel_Win7`. Eliminates double empty boxes `[][]` on Windows 7 and garbled glyphs on Windows 10/11.
  - **🎨 Universal Cross-Platform UI Symbols (Windows 7–11):**
    - Theme buttons switched to universal Basic Multilingual Plane (BMP) symbols: Day `☼` (U+263C), Gray `☁` (U+2601), Night `☾` (U+263E), Sound `♪` (U+266A) / `✕`.
    - Replaced emoji squares with crisp elements: subscription folder icon replaced with `▼` / `►` arrows, shield removed from title `GIN-VPN by VladiMIR+AI`, and emojis removed from status/action buttons (`+ Paste / QR`, `✔ Save`, `★ Auto`, `~ Ping`, `» Update`, `[i] Info`).
  - **🚀 Eliminated Flashing Black CMD Windows & Fixed Xray Launch on Windows 7:**
    - All `taskkill` calls now run in 100% hidden background mode (`CREATE_NO_WINDOW`), preventing console window flashes when clicking Connect.
    - `xray.exe` now reliably receives the native `bcryptprimitives.dll` polyfill across all extraction paths (`%LOCALAPPDATA%\GIN-VPN\`, `C:\Program Files\GIN-VPN\`, and temp directories), ensuring stable VLESS Reality tunnel startup on Windows 7.

</details>

<details>
<summary><b>Release v086 (30.10.2026) — Native Go 1.20 Build and Built-in ProcessPrng Polyfill (`bcryptprimitives.dll`) for Windows 7 SP1</b></summary>
<br>

* **Key Changes:**
  - **⚡ Full Native Compatibility with Windows 7 SP1 (Go 1.20 Toolchain):**
    - `GIN-VPN.exe` is now compiled using the native Go 1.20.14 toolchain, which officially supports Windows 7 / 8 / 8.1 without restrictions.
    - Resolved the critical OS conflict caused by missing `ProcessPrng` API and `bcryptprimitives.dll` on Windows 7.
  - **🛡️ Embedded `bcryptprimitives.dll` Micro-Polyfill:**
    - When installing on Windows 7 / 8 (`Major < 10`), the installer automatically deploys a compiled native `bcryptprimitives.dll` polyfill into `C:\Program Files\GIN-VPN\`, forwarding `ProcessPrng` to the proven `SystemFunction036` (`RtlGenRandom`) in `advapi32.dll`.
    - Ensures 100% stable operation of both the GUI and high-speed Xray Core engine on Windows 7.

</details>

<details>
<summary><b>Release v085 (30.10.2026) — Official Installer File Version (1.0.85.0), MEGA Folder Auto-Pickup, and Sync</b></summary>
<br>

* **Key Changes:**
  - **🏷️ Official Installer File Version (1.0.85.0 instead of 0.0.0.0):**
    - Added complete .NET assembly metadata (`AssemblyVersion`, `AssemblyFileVersion`, `AssemblyInformationalVersion("v085")`, `AssemblyTitle`, `AssemblyCompany`).
    - Windows Explorer file properties now cleanly display `File version: 1.0.85.0`.
  - **📁 Instant Smart Local Binary Pickup from Launch Directory:**
    - When launched from the MEGA folder (`D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\VPN\`), the installer detects adjacent `GIN-VPN*.exe` files and copies them instantaneously in 0.1s with zero network delay.
  - **☁️ Direct MEGA Cloud #1 Sync:**
    - Updated and synchronized executables in the target MEGA folder: `GIN-VPN_Installer.exe`, `GIN-VPN_v085.exe`, `GIN-VPN.exe`.

</details>

<details>
<summary><b>Release v084 (30.10.2026) — Autonomous Cross-Platform Windows 7, 8, 10, 11 Setup (Zero-Click Auto-Detect & TLS Self-Healing)</b></summary>
<br>

* **Key Changes:**
  - **🛡️ 100% Autonomous Installer Operation Across All Windows Versions (Zero-Click):**
    - Completely eliminated `The requested security protocol is not supported` errors on Windows 7 / 8 / 8.1.
    - Implemented cascading security protocol initialization: `TLS 1.2 (3072) | TLS 1.1 (768) | TLS 1.0 (192)` with safe addition of `TLS 1.3 (12288)` strictly on supported systems (Windows 10 / 11 / Server 2022+).
    - Autonomous self-healing of Schannel and .NET Framework registry keys (`SchUseStrongCrypto=1`, `SystemDefaultTlsVersions=1`, enabling TLS 1.2 Client under `SCHANNEL\Protocols\TLS 1.2\Client`) when launched on Windows 7 / 8.
    - Graceful handling of outdated root CA certificates on legacy systems (`ServerCertificateValidationCallback`).
  - **🚀 Two-Tier Russian HTTP/HTTPS Mirrors (Zero TLS Dependency):**
    - Added high-speed dedicated Russian servers `RU-109` (`http://prodvig-saita.ru/vpn/GIN-VPN.exe`) and `CloudCore-191` (`https://4at.gincz.com/download/GIN-VPN.exe`) directly into the micro-installer stack.
    - Guarantees 1-click download and launch of GIN-VPN even on unpatched Windows 7 SP1 machines.
  - **⚡ `.cmd` Installer Synchronization:**
    - Updated `GIN-VPN_Installer.cmd`, `Install_GIN-VPN.cmd`, and `Install_GIN-VPN__109.cmd` to the universal compatibility standard.

</details>

<details>
<summary><b>Release v083 (30.10.2026) — VPN Connection Success Sound Notification (Message Nudge)</b></summary>
<br>

* **Key Changes:**
  - **🔊 Crisp Modern Connection Success Sound (`Message Nudge`):**
    - Added `playConnectionSuccessSound()`: upon successfully establishing the encrypted VPN tunnel and enabling the system proxy, plays the crisp two-tone readiness chime `Windows Message Nudge.wav` (Variant #7).
    - Three-tier playback stack: direct `Windows Message Nudge.wav` file -> system alias `DeviceConnect` -> WinAPI `MessageBeep(0x40)`.
    - Fast, unobtrusive, and strictly respects the global mute toggle (`isMuteSound`).

</details>

<details>
<summary><b>Release v082 (30.10.2026) — VPN Connection Failure Sound Notification (`DeviceFail` / `Hardware Fail`)</b></summary>
<br>

* **Key Changes:**
  - **🔊 Audio Alert on VPN Error or Failure (`DeviceFail`):**
    - Added `playConnectionFailSound()`: when server handshake fails, the proxy tunnel does not respond, or a profile is unreachable, Windows plays the system hardware error tone `DeviceFail` (`Windows Hardware Fail.wav`).
    - Three-tier resilient playback stack: direct `Windows Hardware Fail.wav` file -> system alias `DeviceFail` -> WinAPI `MessageBeep(0x10)`.
    - Strictly respects the mute button state (`isMuteSound`).

</details>

<details>
<summary><b>Release v081 (30.10.2026) — Complete Ban on Portable Mode, Instant Auto-Install on Launch, Zero Desktop Litter</b></summary>
<br>

* **Key Changes:**
  - **🚫 Complete Elimination of Portable Mode (Zero Desktop Litter):**
    - Running the application in portable mode has been permanently disabled. If launched from outside the installation directory (`C:\Program Files\GIN-VPN\` or `%LOCALAPPDATA%\Programs\GIN-VPN\`), `autoSelfInstall()` triggers: the app silently installs itself, creates `GIN-VPN.lnk` shortcuts on the Desktop and in the Start Menu, copies `uninstall.exe` and version manifests, launches the installed copy, and deletes the temporary `.exe` file from the Desktop.
  - **🛡️ `gin_vpn.log` Logging Isolation:**
    - `initDiskLogger()` never creates `gin_vpn.log` on the Desktop or in user folders. Logs are written strictly inside the installation folder or `%LOCALAPPDATA%\GIN-VPN\gin_vpn.log`.
  - **⚡ Micro-Installer Window Title Cleanup:**
    - Streamlined window title: strictly "GIN-VPN — Install & Launch" (EN) / localized equivalent.

</details>

<details>
<summary><b>Release v080 (30.10.2026) — Silent Native Uninstall Without PowerShell Windows, Auto Bilingual Installer (RU/EN), Full File Suite</b></summary>
<br>

* **Key Changes:**
  - **🪟 Complete Elimination of Flashing PowerShell Windows on Uninstall & Reinstall:**
    - `isUserAdmin()` rewritten from slow `powershell.exe` to native WinAPI `shell32.dll!IsUserAnAdmin` (0 ms, 0 child processes, 0 console flashes).
    - UAC elevation in `performUninstall()` switched to WinAPI `shell32.dll!ShellExecuteW` with `runas` verb.
    - Shortcut and Windows Registry cleanup switched to direct file deletion and `reg delete` with `CREATE_NO_WINDOW`. Uninstall is now completely clean and silent.
  - **🌍 Automatic System Language Detection (RU / EN-CS):**
    - The universal micro-installer `GIN-VPN_Installer.exe` automatically detects the Windows UI language: runs in Russian for Russian/Belarusian/Ukrainian locales, and in English for Czech (`cs`), English (`en`), and all other locales.
  - **📦 Complete Component Suite in `C:\Program Files\GIN-VPN\`:**
    - Installer reliably deploys: `GIN-VPN.exe`, dedicated `uninstall.exe`, `version.json`, and `version.txt`.
    - Added full Windows Registry registration (`UninstallString`, `DisplayVersion`, `Publisher`, `DisplayIcon`, `EstimatedSize`) for "Add or Remove Programs" (Windows Settings / Control Panel).

</details>

<details>
<summary><b>Release v079 (30.10.2026) — Bidirectional Symmetric Smart Geo-Split Routing (RU &lt;=&gt; EU) and Ultra-Light Native Installer</b></summary>
<br>

* **Key Changes:**
  - **🖱️ Context Menu Conflict Resolution (Right-Click Fix):**
    - Completely eliminated menu conflicts and double-firing between `NM_RCLICK` and `WM_CONTEXTMENU`.
    - **Right-clicking empty list area:** deterministically opens the global "Server List" menu (Import/Export Backup, Edit Rules, Add Subscription, Refresh).
    - **Right-clicking subscription row ([+] GIN_VPN):** opens the subscription management menu (Update from URL, Collapse/Expand, Ping Servers, Rename, Delete).
    - **Right-clicking a specific server:** opens the server actions menu (Connect, Ping, Copy VLESS Key, Move in List, Delete).
  - **💾 Backup Export Fix (Fix Export Access Denied):**
    - Fixed `Access is denied` error when attempting direct writes into `C:\Program Files\GIN-VPN\`.
    - Integrated native Windows `SaveFileDialog` so users can choose any convenient backup folder (Desktop, Documents, MEGA, USB flash drive).
    - Accurately resolves the real Desktop path (`[Environment]::GetFolderPath('Desktop')`) even when redirected to cloud folders (OneDrive / MEGA / localized directories).
  - **🌍 Complete Bidirectional Russia &lt;=&gt; Europe Routing Logic:**
    - **When connected to a European VPN (from Russia):** All `.ru`, `.su`, `.xn--p1ai` domains, Gosuslugi, mos.ru, Russian banks, VK, Yandex, Ozon, WB, and custom list services route **DIRECTLY (Direct)** without consuming VPN bandwidth or triggering foreign-IP blocks on Russian services. All global traffic (YouTube, Instagram, ChatGPT, Spotify, international websites) routes through **VPN (Proxy)**.
    - **When connected to a Russian VPN (from Europe / abroad):** All `.ru`, `.su`, `.xn--p1ai` domains, Gosuslugi, mos.ru, Russian banks, Kinopoisk, and Russian services route **THROUGH RUSSIAN VPN (Proxy)**, granting access to Russian resources from Europe. All European and global websites (YouTube, Google, Netflix, Spotify, ChatGPT, Czech and European services) route **DIRECTLY (Direct)** with zero VPN overhead or slowdown.
  - **🔍 ISP and Geolocation Detection Fix:** Fixed a bug where checking IP via `prodvig-saita.ru` falsely reported the user's country as `RU` even when physically located in Europe.
  - **⚡ Bidirectional Tunnel Verification (`verifyTunnelRouting`):** When connecting to RU nodes, real exit IP verification runs through the Russian gateway via proxy, immediately confirming and displaying the Moscow server's IP.
  - **🚀 Ultra-Light Native Installer `Install_GIN-VPN.exe`:** Compact (~30 KB) executable with the branded shield icon that silently detects the fastest reachable mirror (RU-109, CloudCore-191, GitHub), downloads the latest release, installs to Program Files, creates a Desktop shortcut, and launches the client immediately.

</details>

<details>
<summary><b>Release v078 (29.10.2026) — Disk Logger Deadlock Elimination and Guaranteed Launch on Windows 11 / 10</b></summary>
<br>

* **Key Changes:**
  - **⚡ Complete Elimination of Recursive Lock (Deadlock Free):** Fixed a critical `sync.Mutex` deadlock inside `initDiskLogger()` that caused Go runtime to abort immediately with `ExitCode: 2` when creating the log file.
  - **📄 Guaranteed `gin_vpn.log` Writing:** The log file is created and immediately populated with complete system and session startup details.
  - **🚀 Instant Window Startup on Windows 11:** The app launches smoothly without delays.

</details>

<details>
<summary><b>Release v077 (29.10.2026) — Persistent Disk Log `gin_vpn.log`, Universal Windows 11 / 10 Startup, and Adaptive `Install_GIN-VPN__109.cmd`</b></summary>
<br>

* **Key Changes:**
  - **📁 Automatic Persistent Disk Log (`gin_vpn.log`):** Creates and continuously appends a detailed `gin_vpn.log` report inside the executable folder (and `%LOCALAPPDATA%\GIN-VPN\gin_vpn.log`). Logging begins at the first millisecond of startup: EXE path, working directory, OS platform, admin token status, PID, command-line args, Win32 initialization steps, mutex checks, and tray operations.
  - **🛡️ Universal Startup Fix for Windows 11 and Windows 10:** Fixed startup blocks caused by hidden zombie background processes. If Windows reports an existing `Local\GIN_VPN_SINGLE_INSTANCE_MUTEX` but no active GUI window exists, the client no longer exits blindly; it automatically cleans up stale background instances and opens the main window smoothly.
  - **🚀 SmartScreen / Mark of the Web Unblocking on Windows 11:** The built-in PowerShell updater now strips Windows Mark of the Web (`Unblock-File`) from updated `GIN-VPN.exe` and `uninstall.exe`.
  - **🚨 Full Critical Crash Interception (`Crash & Panic Guard`):** Added a global `defer-recover` handler that captures any unexpected exceptions with full stack traces directly into `gin_vpn.log` and displays an informative Windows dialog.
  - **🇷🇺 Server 109 Mirror Sync (`Install_GIN-VPN__109.cmd`):** Updated mirror matrix: high-speed Moscow CloudCore-191 server (HTTPS and IP), direct GitHub Raw, and RU-109 server (`prodvig-saita.ru`).

</details>

<details>
<summary><b>Release v076 (29.10.2026) — Eliminated "Access is denied" Error, Migrated to User AppData, and 10x Faster Node Switching</b></summary>
<br>

* **Key Changes:**
  - **🛡️ Eliminated "Access is denied" When Writing Xray Config:** Fixed `failed to write config file: open C:\Windows\Temp\gin_xray_config.json: Access is denied`. Core configs are now generated in an isolated user directory `%LOCALAPPDATA%\GIN-VPN\` (with multi-tier fallbacks to `%TEMP%\GIN-VPN\` and `%TEMP%`), where standard Windows users always have full write, overwrite, and delete permissions without UAC elevation.
  - **🧹 Forced Cleanup of Stale Config File Locks:** Prior to saving a new configuration, any existing config file is deleted first (`_ = os.Remove(cPath)`), preventing descriptor locks and Read-Only flag errors.
  - **⚡ Stopped Repeated `xray.exe` Re-Extraction (10x Faster Node Switching):** Previously, restricted permissions in `C:\Windows\Temp` prevented overwriting the core binary, triggering `xray_unpack.tmp` extraction on every server click. Now `xray.exe` extracts once to `%LOCALAPPDATA%\GIN-VPN\xray.exe`, is recognized immediately by exact size (34,375,680 bytes), and switches routes in fractions of a second.
  - **🏛️ Unified Application Path Architecture:** Unified `getStorageFilePath()`, `getSettingsFilePath()`, `getCustomRulesFilePath()`, and core storage under a single architectural entry point `getAppDir()`.

</details>

<details>
<summary><b>Release v075 (25.10.2026) — Empty Subscription Removal and Automatic Cleanup of Empty Server Folders</b></summary>
<br>

* **Key Changes:**
  - **🗑️ Automatic Cleanup of Empty Subscriptions:** If a subscription contains no servers or becomes obsolete, its folder no longer remains stuck in the UI.
  - **⚙️ Memory and List Synchronization Optimization.**

</details>

<details>
<summary><b>Release v074 (25.10.2026) — 6-Mirror Cloud Triad Synchronization and Clipboard Fallback</b></summary>
<br>

* **Key Changes:**
  - **☁️ 6 Cloud Sync Mirrors:** Resilient profile fetching across a distributed server network.

</details>

<details>
<summary><b>Release v073 (21.10.2026) — Dynamic Vertical Resize of Server Table and Connection Mute Toggle</b></summary>
<br>

* **Key Changes:**
  - **↕️ Vertical Window & Server Table Resizing:** The application window can now be freely resized vertically (`WS_THICKFRAME`), expanding the visible `SysListView32` server table area. With both subscriptions (RU + EU) expanded, all 20–30+ servers fit comfortably on screen without scrolling. Window width remains fixed (595 px), while all lower panels (diagnostics, key input, log, buttons) shift downward smoothly in real time.
  - **💾 Window Height Persistence:** User-selected window height is saved automatically in the Registry (`HKCU\Software\VladiMIR\GIN-VPN\WindowHeight`) and `settings.json`, ensuring the preferred size is restored on startup.
  - **🔇 VPN Connection Sound Mute Toggle:** Added an interactive `🔊` / `🔇` button to the top bar to the right of the `EN` / `RU` language buttons (with clean spacing). When muted, no system or Windows XP connection sounds play. Mute state persists across restarts.
  - **💡 Bilingual Tooltips:** Sound toggle tooltips update dynamically in Russian and English based on state (`Enabled` / `Muted`).

</details>

<details>
<summary><b>Release v072 (21.10.2026) — Simultaneous RU and EU Subscriptions (`GIN_VPN_RU` and `GIN_VPN_EU`)</b></summary>
<br>

* **Key Changes:**
  - **🌍 Multi-Subscription Architecture (Dual Subscription):** Full support for running `GIN_VPN_RU` (Russian nodes) and `GIN_VPN_EU` (European nodes) simultaneously in one unified list.
  - **🛡️ Per-Subscription Server Isolation:** Clean sorting, pinging, and updating without cross-location conflicts.

</details>

<details>
<summary><b>🔥 Release v071 (19.10.2026) — Active Desktop Self-Cleanup of Installer Binaries, Clean Program Files Install, and Shortcut Creation</b></summary>
<br>

* **Key Changes:**
  - **🧹 Active Desktop Self-Cleanup on Launch and Update:** Added background `purgeDesktopInstallersAsync()` and PowerShell updater cleanup to automatically remove obsolete `GIN-VPN_v*.exe` installer binaries from the user's Desktop and MEGA mirror when the client is already running or installed.
  - **📁 Clean `Install_GIN-VPN.cmd` Setup into `Program Files`:** The quick installer installs the executable strictly into `C:\Program Files\GIN-VPN\GIN-VPN.exe` and places only the clean `GIN-VPN.lnk` shortcut on the Desktop, sweeping away raw binaries.
  - **🛡️ 100% Cleanup of Residual Files from v069 Updates:** Completely resolved remnants left by legacy v069 update scripts (`GIN-VPN_v070.exe` on the Desktop).

</details>

<details>
<summary><b>Release v070 (19.10.2026) — Clean In-Place Auto-Update Without Copying Installers to Desktop</b></summary>
<br>

* **Key Changes:**
  - **🧹 Eliminated Copying Installers to Desktop and External Folders:** Removed background copying of installer executables to the user Desktop (`Desktop`), MEGA folders, and removable drives from `gin_vpn_self_updater.ps1`.
  - **🎯 Strict In-Place Update:** The updater cleanly replaces only the installed binary (at current execution path and `C:\Program Files\GIN-VPN\GIN-VPN.exe` / `uninstall.exe`), removes temporary files, and launches the updated client. Only the standard `GIN-VPN.lnk` shortcut remains on the Desktop.
  - **🛡️ Unified Behavior for Developer and End Users:** Identical clean workflow across all modes and environments.

</details>

<details>
<summary><b>Release v069 (19.10.2026) — Upgraded to Xray Core v26.10.17: Enhanced DPI/TSPU Bypass, Fresh Chrome ClientHello Fingerprints, Vision Signature Leak Fix, and Auto-Core Update</b></summary>
<br>

* **Key Changes:**
  - **🚀 Embedded Engine Upgraded to Xray Core v26.10.17 (17.10.2026):** Integrated fresh Xray Core v26.10.17 (32.8 MB) engineered to counter active Reality and TLS-signature blocking by TSPU (RKN) DPI systems.
  - **🛡️ Reality Anti-Detection and Updated uTLS ClientHello:** Updated embedded Reality module with latest Chrome fingerprints to prevent handshake-mismatch blocks.
  - **🔒 Fixed XTLS Vision CloseNotify Signature Leak:** Patched an XTLS Vision vulnerability that previously allowed DPI to fingerprint closing socket packets during direct-copy transitions.
  - **🛡️ Built-in Root CAs Against MITM:** Enabled protection against traffic interception/inspection using third-party or national root certificates.
  - **⚡ WFP (Windows Filtering Platform) Integration:** Embedded leak prevention for DNS and traffic during network interface switches or drops.
  - **🔄 Automatic Replacement of Obsolete `xray.exe`:** Updated expected core size to 34,375,680 bytes — on startup, GIN-VPN automatically terminates legacy core processes and unpacks v26.10.17 into `C:\Windows\Temp\xray.exe`.

</details>

<details>
<summary><b>Release v068 (19.10.2026) — Reference Xray Core v26.7.28, gRPC Gun Mode Fix, Auto PAC/ProxyOverride Cleanup, Reliable Tunnel Verification, and Full Country Support</b></summary>
<br>

* **Key Changes:**
  - **🚀 Embedded Engine Upgraded to Xray Core v26.7.28:** Replaced the early-2025 Xray binary with stable Xray Core `v26.7.28` (36.9 MB), verified 100% compatible with modern VLESS Reality TSPU servers. Added forced restart and auto-update of `C:\Windows\Temp\xray.exe` when outdated cores are detected.
  - **⚡ Fixed gRPC Gun Mode (`multiMode: false`):** Fixed a critical config generation bug for gRPC subscription nodes (5 of 7 Djinn Proxy Hub servers). Previously `mode=gun` erroneously set `multiMode: true`, breaking streams. Gun mode now sets `multiMode: false`, ensuring instant connectivity.
  - **🧹 Automatic Cleanup of Legacy PAC Scripts and `ProxyOverride`:** Enabling the system proxy now deletes leftover `AutoConfigURL` keys (often left by Happ, Clash, or Hiddify and breaking browser internet) and writes a clean `ProxyOverride` (`<local>;localhost;127.0.0.1`) to prevent local traffic loops.
  - **🛡️ Reliable Tunnel Verification & Elimination of False "Connected" Status:** Removed false TCP-ping fallback that prematurely reported success on unresponsive tunnels. Verification timeout increased to 4.5 seconds using fast CDN endpoints (`ip-api.com`, `api.ipify.org`, `icanhazip.com`) with a single retry on failure.
  - **🛑 Guaranteed Termination of Stale Xray Processes (`Zero Dangling Core`):** Calls `taskkill /F /IM xray.exe` on node switching and app exit, preventing local port 10809/10808 conflicts.
  - **🌍 Accurate Country Detection and Subscription Structure Preservation:** Added URL decoding for node names and parsing of 2-letter country codes from `GIN-[CC]` format (Serbia `RS`, Finland `FI`, Estonia `EE`, Spain `ES`, Netherlands `NL`, USA `US`). Fixed erroneous clearing of subscription tags on restart.

</details>

<details>
<summary><b>Release v067 (18.10.2026) — Full Subscription Deletion & Renaming via Right-Click Context Menu, Installer Delivery Policy to VPN Folder Only</b></summary>
<br>

* **Key Changes:**
  - **🗑️ Complete Subscription Deletion via Right-Click:** Added `🗑️ Delete Subscription Completely` to the server-list context menu when right-clicking a subscription row. Prompts for confirmation displaying subscription name and server count, cleanly removes all servers of that subscription, clears saved URL/name in the Windows Registry (`Software\VladiMIR\GIN-VPN`) and `profiles.json`, disconnects any active tunnel if needed, and refreshes the table immediately. Also bound to `Del` / `Shift+Del` on a subscription row.
  - **✏️ Rename Subscription via Right-Click:** Added `✏️ Rename Subscription...` to the subscription context menu. Opens a styled modal dialog prefilled with the current subscription name, validates input, and updates both the Windows Registry and all matching server profiles.
  - **📁 Exact Subscription Server Count:** The subscription context menu header now shows the exact server count belonging to that subscription: `📁 Subscription: <Name> (<N> servers)`, instead of the global node total.
  - **🚀 Release Delivery Policy (Desktop - NO, VPN Folder - OK):** Standardized rule: new `.exe` releases are NOT placed on the Desktop (`D:\MEGA\DOCS\desktop - NO`). They reside exclusively in the MEGA Cloud VPN software folder (`D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\VPN - OK`).

</details>

<details>
<summary><b>🔥 Release v066 (18.10.2026) — Expanded VPN Server List to 9 Rows and Optimal Workspace Layout</b></summary>
<br>

* **Key Changes:**
  - **Server List Expanded by One More Row (9 Rows):** Increased `SysListView32` table height from 188px to 212px (+24px), fitting 9 servers (or 1 subscription header + 8 nodes) completely without vertical scrolling.
  - **Proportional UI Scaling:** Main window height cleanly adapted (from 665px to 689px), shifting all subsequent blocks — route diagnostics, VLESS key input, 3-line log, control buttons, and bottom status footer — down by exactly 24px while keeping all spacing intact.
  - **Full Compatibility Across All Themes:** Smooth diagnostics card rounding, button color schemes, and active connection highlights work seamlessly in Day (☀️), Gray (⛅), and Night OLED (🌙) themes.

</details>

<details>
<summary><b>🔥 Release v065 (18.10.2026) — Auto-Expand Subscription on Speed Test, Unified Fastest-First Server Sorting, "Verify IP VPN" Button, and PING Column Optimization</b></summary>
<br>

* **Key Changes:**
  - **Instant Subscription Expansion on Speed Test:** Clicking "⏱️ Ping" automatically expands the "GIN-Proxy-HUB" subscription folder, providing an immediate full view of all servers during testing.
  - **Unified Smart Speed Sorting Across All Servers:** After ping measurement, all servers (both subscription and manually added nodes) are sorted in ascending order of latency. The fastest server is guaranteed to appear at the top, is auto-selected, and scrolled into view. Server indices sequentially reflect their global speed ranking.
  - **Purple "Verify IP VPN" Button:** Renamed the quick route-check button below the log from "Refresh IP" to the clear and accurate "Verify IP VPN" with its signature purple styling and optimized width for both portable and installed modes.
  - **PING Column Optimization Without Horizontal Scroll:** Removed redundant left icons (`⚡` and `⏱️`) from the PING column, displaying compact values (e.g., `42 ms` or `Timeout`). Column width optimized to 62px so total table width stays cleanly inside the viewport even when a vertical scrollbar appears.

</details>

<details>
<summary><b>🔥 Release v064 (18.10.2026) — Height Optimization: 8 Server Rows, 3 Log Lines, Concise Portable Status, "GIN-Proxy-HUB (N)" Naming, and Folder State Persistence</b></summary>
<br>

* **Key Changes:**
  - **Concise Portable Mode Status:** Replaced long bottom status text with compact: `GIN-VPN is not installed. Running portable.`, fitting cleanly in the status footer across all screens and DPI scales without truncation.
  - **Expanded Server List to 8 Rows:** Increased `SysListView32` height to 188px to display 8 full server rows without vertical scrolling.
  - **Compact Log Window (3 Lines):** Optimized log box height to 58px (3 clean monospace lines), reclaiming 78px of vertical space for the server table.
  - **Concise Subscription Display "GIN-Proxy-HUB (N)":** The subscription title column now shows only the clean name and server count in parentheses, e.g., `GIN-Proxy-HUB (10)`, preventing column overflow.
  - **Reliable Subscription Folder State Persistence:** Expanded/collapsed state is saved simultaneously to the Windows Registry (`Software\VladiMIR\GIN-VPN\SubscriptionExpanded`) and `settings.json`. Expanded by default on first launch so all nodes are visible immediately, and restored on every subsequent launch.

</details>

<details>
<summary><b>🔥 Release v063 (18.10.2026) — Iconic Windows XP Startup Sound on Connect, Concise Update Banner, and Brand Version Badge (`VladiMIR+AI ||| v063`)</b></summary>
<br>

* **Key Changes:**
  - **Windows XP Sound on VPN Connect:** Embedded authentic Windows XP startup audio (`Windows XP Startup.wav`), played in real time via native WinMM API (`PlaySoundW` with `SND_MEMORY | SND_ASYNC`) immediately upon establishing the VLESS-Reality tunnel.
  - **Concise Bottom Banner:** Replaced bulky update label with clean `Click [Check Updates] to verify`.
  - **Version Moved to Author Brand Block:** Moved version text to the bottom-right brand label: `VladiMIR+AI ||| v063` right-aligned (`SS_RIGHT`).
  - **Responsive Dimensions and Layout:** Bottom bar elements aligned to the UI grid across all three themes (☀️ Day, ⛅ Gray, 🌙 Night).

</details>

<details>
<summary><b>🔥 Release v062 (18.10.2026) — Interactive Version Up-to-Date Indicator (`✔️ Up to date`) with Chime Feedback and Zero Blocking Popups</b></summary>
<br>

* **Key Changes:**
  - **Seamless Up-to-Date Confirmation Without Blocking Popups:** Clicking "🔄 Update" (both for the app and subscription server list) no longer shows an intrusive modal `MessageBox` requiring an "OK" click.
  - **On-Button Visual Indicator:** The app update button turns into a sleek green checkmark indicator `[ ✔️ Up to date ]` and the subscription button turns into `[ ✔️ Updated ]`, smoothly reverting after 3 seconds.
  - **Audio Confirmation (Chime Sound):** Plays a soft native Windows notification chime (`PlaySoundW` / `SystemNotification` / `MB_ICONASTERISK`) when confirming up-to-date status or completing subscription updates.
  - **Bilingual Localization (RU / EN):** Up-to-date statuses, system logs, and button captions fully localized for Russian and English.

</details>

<details>
<summary><b>🔥 Release v061 (18.10.2026) — 3 Color Themes (☀️ Day, ⛅ Gray Cloud / Graphite, 🌙 Night), Language-Agnostic Theme Icons, and VPN Folder Delivery Policy</b></summary>
<br>

* **Key Changes:**
  - **3 Color Themes (Day / Gray Cloud / Night):** Added a balanced graphite-gray theme (⛅) positioned between bright Day (☀️) and deep OLED Night (🌙), styled in soft slate-graphite tones (`#2D343C`) comfortable for extended viewing.
  - **Universal Language-Agnostic Theme Icons:** Replaced text labels ("Day" / "Night") with compact `☀️`, `⛅`, `🌙` icon buttons featuring active 3D highlight and localized tooltips.
  - **Adaptive Component Rendering:** All dialogs (routing rules editor, profile rename), `SysListView32` table, diagnostics card, key input box, and system log adapted to all three palettes (including mint-emerald terminal log text in Gray theme).
  - **Zero Desktop Clutter Delivery Policy:** Per updated project rules, new installer releases are no longer pushed to the user's Desktop, going strictly to the VPN utilities directory (`/MEGA/WIN-FLASH/Util-WINDOWS/N E T/VPN/`) as updates are handled by the built-in auto-updater.

</details>

<details>
<summary><b>🔥 Release v060 (18.10.2026) — Separation of Subscriptions & Individual Servers, 6-Button Action Bar, Side Key Buttons, Under-Log Controls, and Ping Sorting</b></summary>
<br>

* **Key Changes:**
  - **Clear Separation Between Subscriptions and Individual Servers:** "Djinn Proxy hub" subscription servers group cleanly at the top with a collapsible `[+]`/`[-]` header, while manually added individual servers stay accessible below.
  - **Smart Speed Sorting (`⏱️ Ping`):** Clicking "⏱️ Ping" runs parallel latency probes and sorts the visible list fastest-first, while preserving user-defined default order (`▲`/`▼`) across restarts or when clicking the `#` column header.
  - **Compact 6-Button Toolbar:** Removed the standalone "Servers" header row and consolidated all 6 main buttons into one ergonomic row: `[ ▶ Start ]`, `[ ⭐ Auto ]`, `[ ▲ ]`, `[ ▼ ]`, `[ ⏱️ Ping ]`, `[ 🔄 Update ]`, saving vertical space.
  - **Stacked Key Buttons on the Right:** Key input sits on the left with two equal-sized buttons stacked on the right: `[ 📋 Paste / QR ]` above `[ 💾 Save ]`.
  - **Under-Log Controls & Unified Footer:** Moved `[ 🔍 Refresh IP ]`, `[ 📋 Copy All ]`, and `[ 🧹 Clear ]` directly under the log window, and merged installation status with `VladiMIR+AI` branding into one bottom line.

</details>

<details>
<summary><b>🔥 Release v059 (18.10.2026) — Quick Server Deletion with Shift+Delete and Enter Confirmation</b></summary>
<br>

* **Key Changes:**
  - **Instant Server Deletion (`Shift + Delete`):** Select any server in the table and press `Shift + Delete` to remove it.
  - **1-Click Confirmation (`Enter`):** The confirmation dialog defaults focus to "Yes" (`IDYES`), enabling instant confirmation via `Enter`.
  - **Reliable Key Interception:** Handled both directly inside `SysListView32` (`LVN_KEYDOWN`) and in the global Win32 message loop without interfering with text editing in log or key fields.
  - **Automatic Next-Server Selection:** Automatically highlights the next server in the list after deletion for rapid cleanup.
  - **Context Menu Hint:** Added `Shift+Del` shortcut hint to the `🗑️ Delete server from list` context menu item.

</details>

<details>
<summary><b>🔥 Release v058 (18.10.2026) — Interactive "Jin Proxy hub" Subscription Group with `[+]`/`[-]` Collapse, Parallel Server Ping (`⏱️`), and Quick Refresh (`🔄`)</b></summary>
<br>

* **Key Changes:**
  - **"Jin Proxy hub" Subscription Grouping:** Servers imported from Proxy hub URLs are grouped under a unified subscription row displaying node count and status.
  - **Interactive Collapse/Expand (`[+]` / `[-]`):** Collapse subscription nodes into a compact header or expand them with one click.
  - **"⏱️ Clock" Button (Parallel Server Ping):** Probes all subscription servers concurrently via TCP with color-coded latency in the "Ping" column (green < 120 ms, amber 120–250 ms, red/timeout > 250 ms).
  - **"🔄 Refresh" Button (Instant Sync):** Reloads the latest node list from the Proxy hub server in 1 click while saving the subscription URL to the Windows Registry.
  - **Expanded Context Menu:** Added right-click shortcuts for ping testing, subscription refresh, and collapsing/expanding.

</details>

<details>
<summary><b>🔥 Release v057 (18.10.2026) — Smart VLESS Reality Subscription Support (URL & Base64)</b></summary>
<br>

* **Key Changes:**
  - **Automatic Subscription URL Recognition:** Pasting URLs like `http://63.178.216.88/sub.txt` or `https://kuma.gincz.com/sub.txt` via `[ 📋 Paste / 📷 QR ]`, the input box, or the context menu immediately detects, fetches, and parses all subscription nodes.
  - **Base64 and Plaintext List Support:** Properly decodes standard and URL-safe Base64 Xray/V2Ray subscriptions with automatic country extraction from node tags (`[FI]`, `[IT]`, `[BG]`, `[US]`, `[RS]`, `[SG]`, `[MD]`).
  - **Full gRPC Reality Support:** Added `serviceName` and `mode` parameters to the Xray config generator for stable connections to modern gRPC subscription nodes.
  - **Context Menu Item "🔗 Add / Update Subscription (URL)":** Fast 1-click refresh and synchronization of the latest server list.

</details>

<details>
<summary><b>🔥 Release v056 (15.10.2026) — Duplicate Launch Protection (Single-Instance Mutex)</b></summary>
<br>

* **Key Changes:**
  - **Single-Instance Protection:** Attempting to launch a second instance terminates the new process immediately.
  - **Auto-Focus Existing Window:** The already running GIN-VPN main window automatically restores from the system tray and comes to the foreground.
  - **Two-Tier Kernel Guard:** Combination of a named Win32 system mutex (`CreateMutexW`) and registered window class check prevents duplicate processes.

</details>

<details>
<summary><b>🔃 Release v055 (15.10.2026) — Full-Size Server Sorting Buttons and Strict Update Validator</b></summary>
<br>

* **Key Changes:**
  - Full-size `[ ▲ Up ]` and `[ ▼ Down ]` buttons above the server table for instant node reordering with automatic persistence in `settings.json`.
  - Added server sorting actions to the right-click context menu.
  - Strict update validator: downloads a new binary only when the GitHub version number is strictly higher than the installed version.

</details>

<details>
<summary><b>⚡ Release v054 (14.10.2026) — Instant Right-Click Auto-Update</b></summary>
<br>

* **Key Changes:**
  - Right-clicking `[ 🔄 Update ]` triggers background download and restart without unnecessary confirmation dialogs.
  - Concise tray context menu item `[ 🔄 Update Now ]`.

</details>

<details>
<summary><b>🌐 Release v053 (14.10.2026) — Dual IP Check (Direct vs VPN)</b></summary>
<br>

* **Key Changes:**
  - Automatic dual IP verification: simultaneously checks direct ISP external IP and VPN tunnel IP for visual leak detection (IP Leak Guard).
  - Compact auto-connect checkbox column for servers.

</details>

<details>
<summary><b>🚀 Release v050 (12.10.2026) — Embedded Monolithic Xray Core Engine (VLESS Reality)</b></summary>
<br>

* **Key Changes:**
  - Completely self-contained executable: high-speed Xray Core (VLESS + Reality + Vision) embedded in compressed form inside the binary.
  - Zero third-party tools, Python, or external library dependencies required.
  - Supports Windows 7 SP1, 8.1, 10, 11, and Windows Server.

</details>
