# 🤖 OpenAI Codex & ChatGPT Desktop — Universal Windows Installer

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011%20(x64)-0078D4?logo=windows&logoColor=white)](https://microsoft.com/windows)
[![Architecture](https://img.shields.io/badge/Architecture-x64-blue)](https://openai.com)
[![Package](https://img.shields.io/badge/Package-OpenAI.Codex-10a37f?logo=openai&logoColor=white)](https://openai.com/codex/)
[![Store Bypass](https://img.shields.io/badge/Microsoft%20Store-Bypass%20Direct-success)](https://store.rg-adguard.net)
[![License](https://img.shields.io/badge/License-MIT-blue)](https://github.com/GinCz/Windows_Public)
[![Author](https://img.shields.io/badge/Author-VladiMIR%20Bulantsev%20(GinCz)-orange)](https://github.com/GinCz)

[![⬇️ Download Installer](https://img.shields.io/badge/⬇️%20Download-Install__ChatGPT__Codex__Universal.cmd-brightgreen?style=for-the-badge)](https://github.com/GinCz/Windows_Public/raw/main/Windows/CODEX_ChatGPT/Install_ChatGPT_Codex_Universal.cmd)

> **Standalone monolithic CMD installer for the ChatGPT Desktop app with the built-in Codex AI agent for Windows 10 and 11, without needing to open or repair the Microsoft Store.**

---

## 📌 Overview

The official ChatGPT desktop application for Windows (`OpenAI.Codex`) includes the full-featured **Codex** agentic assistant for planning, analyzing, and writing code.

Normally, installing the app requires opening the Microsoft Store, which often fails when Store services are broken (`wsreset`, login errors, AppX Delivery Optimization failures, or corporate restrictions).

**`Install_ChatGPT_Codex_Universal.cmd`** solves this problem once and for all:
* 🚀 **100% Zero-Dependency (Single File):** No external scripts, archives, or Python required. Just one clean `.cmd` file.
* 🛡️ **Automatic UAC Elevation:** Automatically requests Administrator privileges on launch and restarts in an elevated context.
* ⚡ **Direct Store CDN Query (Product ID `9PLM9XGG6VKS`):** Queries official Microsoft/OpenAI delivery servers directly, finds the latest `.msixbundle` / `x64.msix` version, and downloads it.
* 📦 **Native Installation via Windows AppX API:** Deploys the package using `Add-AppxPackage`, bypassing the Store GUI.
* 🔄 **Automatic Fallback:** If the direct CDN query is unavailable, automatically falls back to installing via `winget install --id 9PLM9XGG6VKS -s msstore`.
* 🔔 **Audio Notification:** Plays the system `chimes.wav` sound upon installation completion.

---

## 🚀 Quick Start

### Option 1: Run the CMD File
1. Download [`Install_ChatGPT_Codex_Universal.cmd`](https://github.com/GinCz/Windows_Public/raw/main/Windows/CODEX_ChatGPT/Install_ChatGPT_Codex_Universal.cmd).
2. Double-click it on any Windows 10/11 (x64) PC.
3. Confirm the UAC (User Account Control) prompt.
4. Wait for the download and installation to finish. The app will appear in the **Start** menu.

### Option 2: One-Line PowerShell Execution (as Administrator)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -Command "& { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $url = 'https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/CODEX_ChatGPT/Install_ChatGPT_Codex_Universal.cmd'; $dest = \"$env:TEMP\Install_ChatGPT_Codex_Universal.cmd\"; if (-not (Test-Path $dest) -or (Get-Item $dest).Length -eq 0) { (New-Object System.Net.WebClient).DownloadFile($url, $dest) }; Start-Process cmd.exe -ArgumentList \"/c `\"$dest`\"\" -Verb RunAs }"
```

---

## 🛠️ Technical Details

| Parameter | Value |
| :--- | :--- |
| **Product ID (Microsoft Store)** | `9PLM9XGG6VKS` |
| **Official Package Name** | `OpenAI.Codex` (`OpenAI.Codex_26.901.4073.0_x64__2p2nqsd0c76g0`) |
| **Publisher** | OpenAI (`CN=50BDFD77-8903-4850-9FFE-6E8522F64D5B`) |
| **Package Format** | Store-Signed `MSIXBundle` / `MSIX` |
| **Supported OS** | Windows 10 Pro / Home (x64, build 19041+), Windows 11 (x64) |
| **License Requirements** | OpenAI account (Free / Plus / Pro / Team for Codex agent usage) |

---

## 📁 Directory Structure

```text
Windows/CODEX_ChatGPT/
├── Install_ChatGPT_Codex_Universal.cmd   # Universal standalone installer
├── README.md                             # Documentation and guide
└── RULES.md                              # Delivery rules
```

---

## 👤 Author & Support

* **Author:** Vladimir Bulantsev ([GinCz](https://github.com/GinCz))
* **Repository:** [Windows_Public](https://github.com/GinCz/Windows_Public)
* **Email:** `gin@volny.cz` / `gin.vladimir@gmail.com`

**Topics:** `windows` `chatgpt` `openai-codex` `microsoft-store-bypass` `cmd-installer` `appx` `powershell`

---

# ⚡ IRONCLAD DELIVERY RULE: ONLY TO VLADIMIR'S DESKTOP (D:\MEGA\DOCS\desktop)

> **STRICT BAN ON OTHER FOLDERS AND SERVER DE-222:**
> All new applications, utilities, scripts (CMD, BAT, PS1), Excel spreadsheets, files, and compiled Windows releases **MUST BE AUTONOMOUSLY SAVED ONLY TO VLADIMIR'S DESKTOP WITHOUT REMINDERS**:
> - **Local path on Vladimir's PC:** `D:\MEGA\DOCS\desktop`
> - **MEGA cloud sync path:** `/MEGA/DOCS/desktop/`
> - **Upload command from DE-222 server:** `mega-put -c "<file_path>" "/MEGA/DOCS/desktop/"`
>
> 🛑 **STRICT PROHIBITION:** Leaving newly created or updated files only locally on the server, only in the git repository, or on network drives is forbidden. Every Windows release file (`.cmd`, `.bat`, `.exe`, `.xlsx`, `.zip`) MUST be placed in `/MEGA/DOCS/desktop/` immediately after creation!


---

## 🛠️ Build Server & Packaging (`DE-222`)
- **Build Server:** `DE-222` (`152.53.182.222`, Ubuntu 24.04 x64).
- **Toolchain:** Pure script project (`.cmd` / `.bat` / `.ps1`), zero compilation required. Packaged on `DE-222` (UTF-8 without BOM + Windows CRLF `\r\n` for `.cmd`/`.bat`) and delivered via `mega-put` to `/MEGA/DOCS/desktop/`.
- **Policy:** Do **NOT** install build tools locally on Vladimir's Windows PC.
