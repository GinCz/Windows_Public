# GIN-Agent for Windows (Autonomous Remote Management Agent)

[![Latest Version](https://img.shields.io/badge/Version-v043-blue?style=for-the-badge)](https://github.com/GinCz/Windows_Public/tree/main/projects/GIN-Agent)
[![⬇️ Download CMD](https://img.shields.io/badge/⬇️%20Download-GIN--Agent__Windows__v043.cmd-brightgreen?style=for-the-badge&logo=windows)](https://github.com/GinCz/Windows_Public/raw/main/projects/GIN-Agent/GIN-Agent_Windows_v043.cmd)
[![⬇️ Download ZIP](https://img.shields.io/badge/⬇️%20Download-GIN--Agent__Windows__v043.zip-0284C7?style=for-the-badge&logo=github)](https://github.com/GinCz/Windows_Public/raw/main/projects/GIN-Agent/GIN-Agent_Windows_v043.zip)

> Repository: [GinCz/Windows_Public](https://github.com/GinCz/Windows_Public)  
> Project: `projects/GIN-Agent/`  
> Author: [Vladimir Bulantsev (@GinCz)](https://github.com/GinCz)  
> Latest Version: `v043`

Autonomous, single-file polyglot (`.cmd` + embedded PowerShell) remote systems management and diagnostics agent for Windows 10/11 and Windows Server.

---

## ⚡ Overview

`GIN-Agent` is designed as a zero-dependency, ultra-resilient workstation administration agent:
* **Standalone Architecture:** Single polyglot batch file with zero external `.ps1` requirements.
* **3-Tier Redundant Auto-Updater:** Automatically checks GitHub Primary ➔ EU Node ➔ RU Node for version parity and self-updates seamlessly.
* **Remote Support Integration:** Configures and establishes secure RustDesk, Supremo, or reverse tunnels on demand.
* **Hardware & Process Watchdog:** Real-time health metrics, memory checks, SSD diagnostics, and network bandwidth tests.

---

## 📥 Direct Download & Packages

| Package | Version | Download | Verification |
| :--- | :-: | :--- | :--- |
| **GIN-Agent Standalone CMD** | `v043` | [⬇️ GIN-Agent_Windows_v043.cmd](https://github.com/GinCz/Windows_Public/raw/main/projects/GIN-Agent/GIN-Agent_Windows_v043.cmd) | UTF-8 CRLF |
| **GIN-Agent Companion ZIP** | `v043` | [⬇️ GIN-Agent_Windows_v043.zip](https://github.com/GinCz/Windows_Public/raw/main/projects/GIN-Agent/GIN-Agent_Windows_v043.zip) | ZIP Archive |

---

## 📋 Version History

<details>
<summary><b>Click to expand changelog</b></summary>

### v043 (Latest)
* Enhanced multi-region update probe with 5-second connection timeouts.
* Optimized process watchdog and remote session recovery.
* Automated companion `.zip` packaging.

### v042
* Added silent diagnostic mode and hardware JSON export.
* Fixed socket hang when querying offline endpoints.

</details>

---

## 🏷️ Tags & Topics

`#GINAgent` `#Windows10` `#Windows11` `#WindowsServer` `#RemoteManagement` `#SysAdmin` `#PowerShell` `#BatchScript` `#Diagnostics` `#OpenSource` `#VladiMIR_AI` `#GinCz`
