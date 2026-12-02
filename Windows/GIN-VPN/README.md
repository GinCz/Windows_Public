# 🛡️ GIN-VPN by VladiMIR+AI (v097)
### Native High-Speed Xray Client (VLESS + Reality + Vision) for Windows

---

<div align="center">

# 🚀 [DOWNLOAD LATEST GIN-VPN (v097)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN_v097.exe)
### ⚡ Click the green button for an instant download of the ready-to-run program:

<br/>

[![Download GIN-VPN](https://img.shields.io/badge/📥_DOWNLOAD_GIN--VPN.exe_(v097)-DIRECT_DOWNLOAD_(19_MB)-00C853?style=for-the-badge&logo=windows&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN_v097.exe)

<br/>

[![Alternative Mirror](https://img.shields.io/badge/Download_Mirror_(GitHub_Raw)-1E88E5?style=flat-square&logo=github&logoColor=white)](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-VPN/GIN-VPN_v097.exe)
[![Version](https://img.shields.io/badge/Version-v097_(Latest_Release)-00E676.svg?style=flat-square)](https://github.com/GinCz/Windows_Public)
[![Platform](https://img.shields.io/badge/Platform-Windows_7_/_8.1_/_10_/_11_/_Server-0288D1.svg?style=flat-square)](https://microsoft.com/windows)
[![Engine](https://img.shields.io/badge/Engine-Xray_Core_VLESS--Reality-FF6D00.svg?style=flat-square)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/License-MIT_%7C_100%25_Free-76FF03.svg?style=flat-square)](https://opensource.org/licenses/MIT)

</div>

---

## ⚡ Quick Start (Zero Installation)

1. **Download** [`GIN-VPN_v097.exe`](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN_v097.exe) (19 MB) or the micro-installer [`GIN-VPN_Installer.exe`](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN_Installer.exe) (50 KB).
2. **Run it** on any Windows PC (Windows 7 SP1, 8.1, 10, 11, Windows Server 2008–2025). No third-party software, libraries, or Python installation is required — the high-speed Xray Core engine is already embedded inside the executable.
3. **Paste your VLESS key** (`[ 📋 Paste ]` button) and click **`[ ▶ CONNECT VPN ]`**.

---

## 🌟 Key Features of GIN-VPN (v056)

### 🛡️ 0. Single-Instance Protection (New in v056)
- **Ignore duplicate launches:** Attempting to open the application a second or subsequent time ignores and closes the new process copies cleanly.
- **Focus active window:** On a duplicate launch, the already running GIN-VPN main window automatically restores (including from the system tray) and comes to the foreground.
- **Two-tier kernel guard:** Combining a named Windows mutex (`CreateMutexW`) with registered window-class verification reliably prevents duplicate processes.

### 🔃 1. Visual Server Sorting Buttons [ ▲ Up ] and [ ▼ Down ]
- **Full-size sorting buttons:** The `[ ▲ Up ]` and `[ ▼ Down ]` buttons above the server table let you immediately move the selected server to any position in the list with automatic selection and order persistence.
- **Context menu sorting:** Right-clicking any server in the list provides `▲ Move Higher (Up)` and `▼ Move Lower (Down)` at the top of the context menu.

### 📁 1. Full Subscription Deletion & Renaming via Right-Click (New in v067)
- **Delete entire subscription (`🗑️ Delete Subscription Completely`):** Right-clicking a subscription row in the server list lets you delete the entire subscription along with all its servers in 1 click after confirmation. The subscription URL and name are cleanly removed from the Windows Registry.
- **Rename subscription (`✏️ Rename Subscription...`):** Easily change the subscription display name directly from the context menu.
- **Accurate server counter:** The subscription context menu header displays the exact number of servers belonging to that specific subscription.

### 🚀 1. Right-Click Auto-Update with Strict Version Check
- **Right-click `[ 🔄 Update ]`:** Immediately starts downloading and updating without confirmation prompts ONLY if a newer version is actually available on the server. If the latest version is already installed, the app logs this status and avoids unnecessary downloads and restarts.
- **Clean tray context menu:** Concise `[ 🔄 Update Now ]` item without unnecessary brackets or clutter.
- **Release placement policy (Desktop — NO, VPN Software Folder — OK):** When creating a new `.exe` release, the installer file is NOT placed on the Desktop (`D:\MEGA\DOCS\desktop - NO`). It only lives in the target VPN utilities folder in MEGA Cloud: `D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\VPN - OK`.

### 🔄 2. Built-in Smart Auto-Updater (In-App Auto-Updater)
- Left-clicking **`[ 🔄 Update ]`** checks GitHub for available updates.
- If a new version is available, a standard confirmation dialog is shown. On right-click, the update runs immediately when a newer version exists.

### 💾 2. Reliable Persistence for All Settings and Language
- The selected language (**RU / EN**) and theme (**Light / OLED Dark**) are immediately saved to the Windows Registry (`HKCU\Software\VladiMIR\GIN-VPN`) and `settings.json`.
- After rebooting the PC or restarting the app, all your settings, selected server, and theme are restored immediately from the first frame.

### 📑 3. Installation and Clean Removal (Official Windows Uninstaller)
- The **`[ 📑 Install ]`** button creates golden-shield shortcuts on the Desktop and in the Start Menu and registers the app in Windows "Add or Remove Programs".
- The built-in **`uninstall.exe`** cleanly and safely removes the application, restores system proxy settings, and cleans up shortcuts.

### 🛡️ 4. Smart Split Tunnel (Smart Split Shield)
- Russian websites (`.ru`, Gosuslugi, Sber, T-Bank, VKontakte, Yandex) route directly at your ISP's full speed.
- Restricted and international services (YouTube, Instagram, ChatGPT, Twitter/X) are routed through the high-speed encrypted VLESS Reality tunnel.
- The built-in rules editor lets you add custom domain exceptions (utilities, local services).

### 📦 5. 1-Click Server Backup Export and Import
- Export your entire server database to a text file `GIN-VPN_BackUp__YYYY-MM-DD.txt` on the Desktop.
- Fast server import from backup files or key lists with automatic duplicate protection.

---

## 🖥️ Screenshots and Themes

| Day Mode (Light Theme) | Night OLED Mode (Dark Theme) |
| :---: | :---: |
| Clean high-contrast light interface | Deep black OLED interface with zero visual artifacts |

---

## 🏛️ Application Architecture

```text
┌────────────────────────────────────────────────────────┐
│               GIN-VPN_v078.exe (Single File)           │
│  ┌─────────────────────────┐  ┌─────────────────────┐  │
│  │    Win32 GUI Client     │  │ Embedded Xray       │  │
│  │ (Dark/Day, Tray, Langs) │  │ Core Engine (Gzip)  │  │
│  └────────────┬────────────┘  └──────────┬──────────┘  │
└───────────────┼──────────────────────────┼─────────────┘
                │                          │ (In-memory unpack)
                │ IPC                      ▼
        ┌───────▼───────────────────────────────┐
        │       Local Xray Core Daemon          │
        └───────────────────┬───────────────────┘
                            │ (TLS Reality Vision)
        ┌───────────────────▼───────────────────┐
        │      Servers DE / RU / FI / ES        │
        └───────────────────────────────────────┘
```

---

## 🔒 Security and Privacy (Privacy-First)
- **100% clean open source code:** Go source code is available directly in this repository (`main.go`).
- **Leak protection:** On first launch, the server list is empty — your private keys are never exposed to third parties.
- **Settings protection:** Profile configurations are stored locally in the current user's Windows Registry.

---

## 👨‍💻 Author and Development
- **Author:** Vladimir Bulantsev ([GinCz ↗](https://github.com/GinCz)) & AI Assistant
- **Project Repositories:**
  - [Windows_Public / Windows / GIN-VPN ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-VPN)
  - [Linux_Server_Public / Windows / GIN-VPN ↗](https://github.com/GinCz/Linux_Server_Public/tree/main/Windows/GIN-VPN)


---

## 🛠️ Build Server & Toolchain (`DE-222`)
- **Build Server:** `DE-222` (`152.53.182.222`, Ubuntu 24.04 x64).
- **Pre-installed Tools on `DE-222`:** `go 1.22.2` (`CGO_ENABLED=0 GOOS=windows GOARCH=amd64`), `x86_64-w64-mingw32-windres`, `makensis v3.09-4`, `mega-put`.
- **Policy:** Do **NOT** install Go, MinGW, or NSIS locally on Vladimir's Windows PC. Always cross-compile on `DE-222` and deliver via `mega-put` to `/MEGA/DOCS/desktop/`.
