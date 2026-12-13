# 🪟 Windows Applications & Executable Suite (`Windows/`)

> **Repository:** [Windows_Public ↗](https://github.com/GinCz/Windows_Public)  
> **Author / Architect:** Vladimir Bulantsev ([GinCz ↗](https://github.com/GinCz)) & Anti-Gravity AI  
> **Platform:** Windows 7 / 8 / 10 / 11 / Server 2008–2025 (x86_64 / x86)  
> **License:** MIT — 100% Free & Open Source

---

## 🧭 Catalog of Windows Applications and Executables (.exe)

This folder and its subdirectories contain all proprietary native Windows utilities, network scanners, VPN clients, and automation scripts developed within the **GinCz + Anti-Gravity AI** ecosystem.

| Application / Package | Executable (.exe) / Script | Purpose and Key Capabilities | Status & Version |
| :--- | :--- | :--- | :---: |
| 🚀 **[GIN-Win-Optimizer ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Win-Optimizer)** | `GIN-Win-Optimizer_v031.cmd` *(Private)* | Windows 10/11 Ultimate Optimizer & Deep Cleaner Plus: 106+ Dism++ tweaks, visual effects 'Adjust for Best Appearance' default preset, quadruple native reg.exe Windows Update lockdown, LayoutModification.xml Taskbar Edge unpinning, safe single-threaded live terminal output, dual audio confirmation, trilingual WPF GUI. | 🟢 `v031` (Active) |
| 🏢 **[Work Time Stat ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/Work_Time_Stat)** | *Custom Administrative Rollout* | Customizable employee computer activity monitoring and working time analytics solution designed for businesses. Non-intrusive Win32 telemetry, real-time presence indicators, chronological timelines, and application usage reporting. | 🟢 Enterprise / Custom |
| 🖼️ **[GIN-Wallpaper-Calend ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Wallpaper)** | [**`GIN-Wallpaper-Calend_v028_Setup.exe`**](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-Wallpaper/GIN-Wallpaper-Calend_v028_Setup.exe) | Smart dynamic 4K UHD wallpaper switcher engine (Wallhaven API) with desktop calendar overlay: 14 categories (including Trucks & Jeeps, Models & Fashion), 16 fonts, quick save to Pictures button, duplicate-free cache, and only ~1.5–2 MB RAM footprint. | 🟢 `v027` (Active) |
| 🎙️ **[GIN-Voice ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)** | [**`GIN-Voice.exe`**](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-Voice/GIN-Voice.exe) | Ultra-fast native Win32 voice input (Groq Whisper Large v3 + AI Normalizer Qwen 27B LPU). Instant dictation (0.15s), smart multilingual input eliminating Cyrillic transliteration of Czech/English (Code-Switching), customizable-font HUD bar, 0% CPU idle. | 🟢 `v032` (Active) |
| 🌐 **[GIN-NetScan ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-NetScan)** | [**`GIN-NetScan.exe`**](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-NetScan/GIN-NetScan.exe) | Ultra-fast native Win32 LAN subnet scanner (SendARP, ICMP, color-coded device classification, Latency RTT color scale, 36-port security audit). Standalone with zero dependencies. | 🟢 `v035` (Active) |
| 📊 **[GIN-NetSpeed ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-NetSpeed)** | [**`GIN-NetSpeed_v003.exe`**](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-NetSpeed/GIN-NetSpeed_v003.exe) | 100% Portable native Win32/GDI per-process internet speed monitor (NetBalancer alternative), 15-minute multi-graph (up to 4 apps simultaneously), and built-in cloud storage benchmark (MEGA, Google Drive, OneDrive, Yandex.Disk, Mail.Ru Cloud, Dropbox). | 🟢 `v003` (Open Source) |
| 🛡️ **[GIN-VPN ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-VPN)** | [**`GIN-VPN.exe`**](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-VPN/GIN-VPN.exe) | High-speed native Xray VLESS-Reality client with embedded Xray Core engine, duplicate launch protection (Single-Instance), server sorting, live dual-IP verification, and auto-update. | 🟢 `v056` (Active) |
| ☁️ **[MEGA Drive ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/MEGA)** | `MEGA_Drive_Universal.cmd` | Autonomous MEGA drive (`M:`) mounter with 2FA support, automatic reconnection, and quota management. | 🟢 Stable |
| 🤖 **[CODEX ChatGPT ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/CODEX_ChatGPT)** | `Install_ChatGPT_Codex_Universal.cmd` | Universal installer and quick-launch shortcut for the ChatGPT Codex desktop environment. | 🟢 Stable |
| 🛡️ **[Xray VPN Suite ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/VPN)** | `XRAY-VPN_VladiMIR__Win-ALL_109_&&&.bat` | Turnkey standalone Xray Core installers supporting Windows 7/10/11 with a dynamic vector GDI+ shield in the system tray. | 🟢 Stable |

---

## ⚡ Ironclad Regulation: Single Current Copy on Desktop via MEGA

> [!IMPORTANT]
> **Executable Synchronization Rule (.exe):**  
> When building, updating, or releasing a new version of any Windows application (`GIN-NetScan`, `GIN-VPN`, etc.), a strict standard is enforced:
>
> 1. **Single Latest Version Only:** Exactly **one current version** of the binary is always present on the user's desktop.
> 2. **Automatic Version Rotation:** Before uploading a new build, all previous outdated `.exe` files are guaranteed to be deleted from the desktop cloud folder.
> 3. **Target Synchronization Directory:**
>    - MEGA Cloud Path: `/MEGA/DOCS/desktop/`
>    - Local PC Path: `D:\MEGA\DOCS\desktop\`
>    - Owner / Account: `gin.vladimir@gmail.com`
> 4. **Companion Assets:** Along with the binary, the native high-resolution `.ico` application icon is uploaded to the desktop.

### Deployment Pipeline Commands on DE-222 Server Node:
```bash
# 1. Remove outdated binary versions
mega-rm "/MEGA/DOCS/desktop/<old_binary_vXXX>.exe" 2>/dev/null || true

# 2. Instant upload of the latest fresh copy and icon
mega-put -c "<path_to_new_binary_vYYY.exe>" "/MEGA/DOCS/desktop/"
mega-put -c "<path_to_icon.ico>" "/MEGA/DOCS/desktop/"
```

---

## 🛠️ Building Binaries from Source Code (Go / Windows PE)

All `.exe` applications are cross-compiled on the central **DE-222** server using Go for the `windows/amd64` target architecture with embedded native `rsrc` icon resources:

```bash
# 1. Generate COFF .syso resource with manifest and icon
rsrc -ico app_icon.ico -o rsrc_windows_amd64.syso

# 2. Monolithic build of a pure Win32 GUI binary (without a black console window)
GOOS=windows GOARCH=amd64 go build -ldflags="-s -w -H=windowsgui" -o App_vXXX.exe main.go
```

---

## 📂 `Windows/` Directory Structure

```text
Windows/
├── README.md                      # This consolidated registry of Windows applications
├── RULES.md                       # Deployment and MEGA synchronization regulation
├── GIN-NetScan/                   # Local network scanner GIN-NetScan (v025)
│   ├── main.go                    # Win32 GUI source code in Go
│   ├── Gin-NetScan.ico            # Original application icon
│   ├── rsrc_windows_amd64.syso    # Embedded PE icon resource
│   ├── RULES.md                   # Local application regulation
│   └── README.md                  # Detailed scanner documentation
├── VPN/
│   ├── README.md                  # General Xray VPN installer documentation
│   ├── GIN-VPN/                   # GIN-VPN client (v013) with Glassmorphism UI
│   │   ├── main.go                # Native Win32 launcher source code
│   │   ├── GIN-VPN.ps1            # Main GUI client (PowerShell / WinForms)
│   │   ├── GIN-VPN.bat            # UAC auto-launcher
│   │   ├── Uninstall.ps1          # Uninstaller
│   │   ├── Uninstall.cmd          # Uninstaller entry point
│   │   ├── Gin-VPN.ico            # GIN-VPN icon
│   │   └── README.md              # GIN-VPN documentation
│   └── *.bat / *.ps1              # Universal Xray VPN installers (7/10/11)
├── MEGA/
│   ├── MEGA_Drive_Universal.cmd   # Universal CMD mounter for MEGA drive
│   ├── Mount_MEGA_M.bat / .ps1    # Scripts to mount drive M:
│   ├── Unmount_MEGA_M.bat / .ps1  # Scripts to unmount drive M:
│   └── README.md                  # Instructions for working with MEGA drive
└── CODEX_ChatGPT/
    ├── Install_ChatGPT_Codex_Universal.cmd # ChatGPT Codex installer
    └── README.md                           # Integration description
```

---

*Developed for [GinCz Windows Infrastructure ↗](https://github.com/GinCz).*