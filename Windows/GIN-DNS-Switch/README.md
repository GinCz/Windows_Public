# 🌐 GIN-DNS-Switch `v014`

<div align="center">

[![Platform](https://img.shields.io/badge/Platform-Windows%207%20%7C%208.1%20%7C%2010%20%7C%2011%20(x64%20%7C%20x86)-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![Engine](https://img.shields.io/badge/Triple--Engine-WMI%20%7C%20NetTCPIP%20%7C%20Netsh-00C853?style=for-the-badge&logo=powershell&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![Latest Release](https://img.shields.io/badge/Release-v014%20(Latest)-00E676?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-DNS-Switch)
[![RAM Footprint](https://img.shields.io/badge/Idle%20RAM-0%20MB%20(Zero%20Background)-0284C7?style=for-the-badge&logo=speedtest&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![Dual-Stack](https://img.shields.io/badge/Stack-IPv4%20%2B%20IPv6%20Ready-7C3AED?style=for-the-badge&logo=internet-explorer&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![License](https://img.shields.io/badge/License-Freeware-FF6D00?style=for-the-badge)](https://github.com/GinCz/Windows_Public)

<br/>

### ⚡ Smart High-Performance DNS Profile Manager for Windows
**1-Click Switching • Multi-Adapter Checkboxes • Physical Adapter Auto-Detection • Trilingual UI • Zero Idle RAM**

<br/>

[![Download GIN-DNS-Switch v014](https://img.shields.io/badge/📥%20Download%20Latest-GIN--DNS--Switch%20v014%20Setup.exe-00E676?style=for-the-badge&logo=windows&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-DNS-Switch/GIN-DNS-Switch_v014_Setup.exe)

</div>

---

## 🏷️ Tags & Topic Keywords

```
#DNS #Windows10 #Windows11 #AdBlock #AdGuard #Cloudflare #GoogleDNS #Quad9 #YandexDNS #Privacy #CyberSecurity #WinAPI #Network #DHCP #OpenSource #SysAdmin #DevOps #SpeedTest #FamilySafety #SafeSearch #ParentalControl #Gaming #Streaming #AndroidTV #GoogleCast
```

---

## 📸 Application Screenshot & Interface

<div align="center">
  <img src="assets/preview.png" alt="GIN-DNS-Switch v014 Interface" width="520" />
  <p><em>Modern, dark-themed WPF control panel with multi-adapter checkboxes (WiFi / Ethernet / NET), real-time active DNS detection, vibrant neon card status, trilingual localization (EN / RU / CS), and direct Network Connections access.</em></p>
</div>

---

## 💡 Overview

**GIN-DNS-Switch** is a standalone, ultra-fast Windows DNS profile manager engineered with a native dark-mode WPF GUI.

Changing DNS manually in Windows usually requires navigating through 5 layers of menus:  
`Settings / Control Panel ➔ Network Connections ➔ Adapter Properties ➔ Internet Protocol Version 4 (TCP/IPv4) ➔ Properties ➔ Use the following DNS server addresses`.

**GIN-DNS-Switch eliminates this friction permanently.** With a single click from your Desktop or Start Menu:
- Automatically detects all physical network adapters (Wi-Fi, wired Ethernet, USB GbE) and excludes virtual interfaces.
- Applies your selected DNS profile across **IPv4 and IPv6** simultaneously on all checked adapters using a **Triple-Engine architecture (WMI + NetTCPIP + Netsh)**.
- Flushes the Windows DNS resolver cache (`ipconfig /flushdns`) and refreshes dynamic registrations (`ipconfig /registerdns`).
- Shuts down cleanly with **0 MB residual RAM footprint** — zero background daemons, zero telemetry, zero bloat.

---

## 🛡️ 6 Curated High-Performance DNS Profiles

| Profile | Badge | IPv4 Primary / Secondary | IPv6 Primary / Secondary | Primary Use Case & Security Benefit |
|---|---|---|---|---|
| 🟢 **AdGuard DNS** | `BLOCK ADS` | `94.140.14.14`<br/>`94.140.15.15` | `2a10:50c0::ad1:ff`<br/>`2a10:50c0::ad2:ff` | **System-Wide Ad Blocking:** Eliminates banners, pop-ups, video ads, telemetry, and phishing domains across all Windows apps and browsers. |
| 🌸 **Family AdGuard DNS** | `SAFE KIDS 18+` | `94.140.14.15`<br/>`94.140.15.16` | `2a10:50c0::bad1:ff`<br/>`2a10:50c0::bad2:ff` | **Parental Control & SafeSearch:** Enforces strict SafeSearch (Google, Bing, Yandex, DuckDuckGo) and blocks adult/18+ content while filtering ads. |
| 🔵 **Google + Cloudflare** | `FAST & TV` | `8.8.8.8`<br/>`1.1.1.1` | `2001:4860:4860::8888`<br/>`2606:4700:4700::1111` | **Maximum Speed & TV Streaming:** Optimal routing, sub-10ms response time, 100% Google Cast & Android TV compatibility, unblocks banking & e-commerce. |
| 🟣 **Quad9 Security** | `MALWARE BLOCK` | `9.9.9.9`<br/>`149.112.112.112` | `2620:fe::fe`<br/>`2620:fe::9` | **Swiss Non-Profit Malware Protection:** Threat intelligence from 20+ vendors. Blocks botnets, ransomware & phishing without breaking ad-monetized streams. |
| 🟡 **Yandex.DNS** | `RUSSIA & CERTS` | `77.88.8.8`<br/>`77.88.8.1` | `2a02:6b8::feed:0ff`<br/>`2a02:6b8:0:1::feed:0ff` | **Russian Digital Certificates & Services:** Optimized for Gosuslugi, Sberbank, VTB, Federal Tax Service (nalog.gov.ru), and domestic TLS root certs. |
| 🔴 **Provider DNS** | `ISP DIRECT` | `Automatic (DHCP)` | `Automatic (DHCP)` | **Pure DHCP Gateway Reset:** Instantly clears custom DNS overrides and restores default router gateway for local NAS (Synology/QNAP), LAN printers & captive portals. |

---

## ✨ Key Features & Technical Innovations (`v014`)

### 1. ☑️ Multi-Adapter Checkbox Selector (`WiFi` / `Ethernet` / `NET`)
- Discovers all physical network adapters (Wi-Fi and wired Ethernet) and displays them in the **Target adapters** bar, checked by default.
- Applies DNS changes strictly to checked adapters across NetTCPIP, `netsh` (IPv4 + IPv6), and WMI while ignoring virtual interfaces (*VirtualBox Host-Only*, *VMware*, *Hyper-V vEthernet*, *WSL*, *ZeroTier*, *WireGuard*).

### 2. 🔗 Direct Network Connections Control Panel (`ncpa.cpl`)
- After applying settings, the **«Network Connections»** button opens the classic Windows Network Connections Control Panel (`ncpa.cpl`) so you can inspect or configure every adapter directly in one click.

### 3. ⚡ Triple-Engine DNS Application Pipeline
Traditional DNS scripts that rely solely on `netsh` or `Set-DnsClientServerAddress` frequently fail on external USB Ethernet adapters or mixed IPv4/IPv6 stacks. **GIN-DNS-Switch** employs a 3-tier cascade:
1. **WMI (`Win32_NetworkAdapterConfiguration.SetDNSServerSearchOrder`)** — Hardware-level adapter configuration standard.
2. **NetTCPIP (`Set-DnsClientServerAddress`)** — Modern Windows networking profile stack for IPv4 and IPv6.
3. **Netsh Command Fallback (`netsh interface ipv4/ipv6 set dnsservers`)** — Direct low-level winsock binding.

### 4. 🔄 Continuous Profile Switching (No App Restarts)
Opening Network Connections or switching between profile cards immediately cancels any pending auto-close countdown and keeps **«APPLY SETTINGS»** active so you can compare and test profiles without reopening the app.

### 5. 🌐 Trilingual Dynamic GUI (EN / RU / CS)
- Instant one-click language switching between **English (`EN`, default)**, **Russian (`RU`)**, and **Czech (`CS`)**.
- Language preference is persisted in `HKCU:\Software\GIN-DNS-Switch\Language`.

### 6. 🔍 Real-Time Active DNS State Detection & Zero Idle RAM
Upon launch, **GIN-DNS-Switch** queries the active adapter's DNS configuration, detects which profile is active, and updates the status bar. Once applied, the window closes cleanly with **0 MB residual RAM**.

---

## 🚀 Download & Installation

### Option 1: Standalone 1-Click Installer (Recommended)

1. Download [`GIN-DNS-Switch_v014_Setup.exe`](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-DNS-Switch/GIN-DNS-Switch_v014_Setup.exe).
2. Run the installer. It silently unpacks the application files to `C:\Program Files\GIN-DNS-Switch\`, creates Desktop and Start Menu shortcuts, registers the uninstaller in *Windows Programs & Features*, and launches the utility immediately.
3. Select your preferred DNS profile and click **«APPLY SETTINGS»**.

### Option 2: Portable Script Execution

```cmd
:: Run with Administrator privileges
powershell -NoProfile -ExecutionPolicy Bypass -File "src\GIN-DNS-Switch.cmd"
```

### Option 3: Compile Setup from Source

Requirements: Go 1.22+ and MinGW-w64 (`x86_64-w64-mingw32-windres`).

```bash
git clone https://github.com/GinCz/Windows_Public.git
cd Windows_Public/Windows/GIN-DNS-Switch/src
./build_release.sh
```

---

## 🗑️ Clean Uninstallation

**GIN-DNS-Switch** includes a standalone native Go uninstaller (`Uninstall.exe`):
- Accessible via **Windows Settings ➔ Installed apps ➔ GIN-DNS-Switch ➔ Uninstall**.
- Cleanly removes all application files from `C:\Program Files\GIN-DNS-Switch\`, deletes registry keys (`HKLM` and `HKCU`), removes Desktop and Start Menu shortcuts, and self-deletes with zero residue.

---

## 📋 Version History

| Version | Date | Highlights |
|---|---|---|
| **`v014`** | **2026-12-07** | Post-apply button now opens Windows Network Connections Control Panel (`ncpa.cpl`) showing all network adapters so you can inspect or configure any adapter directly. |
| **`v013`** | **2026-12-07** | Multi-adapter checkbox selector (`WiFi`, `Ethernet`, `NET`, all physical adapters checked by default); targeted DNS application strictly to checked adapters across NetTCPIP, `netsh`, and WMI. |
| **`v012`** | **2026-11-08** | Physical adapter auto-detection (`Get-PrimaryActiveAdapter`); strict VirtualBox Host-Only exclusion; Shell Namespace 49 physical adapter properties launcher. |
| **`v011`** | **2026-11-08** | Fixed `BtnApply` re-enabling bug allowing unlimited consecutive profile switching; strictly single versioned installer layout. |
| **`v010`** | **2026-11-08** | English default installer with silent zero-popup install; neon card illumination; language persistence; 10s countdown with Adapter Settings button. |
| **`v009`** | **2026-11-08** | Fixed `BtnApply` template namescope bug via `ContentPresenter`, eliminating `RuntimeException`. |
| **`v008`** | **2026-11-08** | Single file in Program Files; embedded red uninstaller icon; compact single-line header; UI-thread sync updater; strict 6-card profile ordering. |
| **`v007`** | **2026-11-08** | Restored stable Triple-Engine DNS pipeline (`WMI + NetTCPIP + Netsh`) with clean UI-thread execution and UTF-8 CRLF integrity. |
| **`v006`** | **2026-11-08** | Root-cause fix moving DNS apply and Update actions from ThreadPool to UI thread with read-back verification and `%TEMP%\GIN-DNS-Switch.log`. |
| **`v005`** | **2026-11-08** | Compact single-line header, auto-height (`SizeToContent`) window without scrollbars, and updated 6-card ordering. |
| **`v004`** | **2026-11-07** | Triple-Engine DNS pipeline (`WMI + NetTCPIP + Netsh`); native compiled Go uninstaller; in-process UAC elevation check. |

---

## 👤 Author & Credits

- **Author:** Vladimir Bulantsev ([@GinCz](https://github.com/GinCz)) & AI (`VladiMIR + AI`)
- **Main Author Page:** [https://github.com/GinCz/](https://github.com/GinCz/)
- **Repository:** [GitHub: Windows_Public](https://github.com/GinCz/Windows_Public)
- **Direct Project Link:** [GIN-DNS-Switch](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-DNS-Switch)
- **License:** Freeware (Free for personal and commercial use)
