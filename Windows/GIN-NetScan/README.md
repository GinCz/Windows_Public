# 🌐 GIN-NetScan: Ultra-Fast Multi-Subnet Hardware Network Discovery & Latency Profiler

<div align="center">

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011%20(64--bit)-0078D4?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_scripts)
[![Language](https://img.shields.io/badge/Language-Go%201.22%2B%20Native%20WinAPI-00ADD8?style=for-the-badge&logo=go&logoColor=white)](https://go.dev/)
[![UI Architecture](https://img.shields.io/badge/UI-Native%20Win32%20GDI-success?style=for-the-badge)](https://github.com/GinCz/Windows_scripts)
[![Release](https://img.shields.io/badge/Release-v035%20(Latest)-brightgreen?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_scripts/raw/main/Windows/GIN-NetScan/GIN-NetScan.exe)
[![RAM Footprint](https://img.shields.io/badge/Idle%20RAM-~2.5--3.5%20MB-00E676?style=for-the-badge&logo=speedtest&logoColor=white)](https://github.com/GinCz/Windows_scripts)
[![License](https://img.shields.io/badge/License-MIT%20%7C%20Open%20Source-blue?style=for-the-badge)](LICENSE)

<br/>

### ⚡ Enterprise Multi-Subnet LAN Scanner, Latency Profiler & 36-Port Security Auditor
**100% Standalone • Pure Go Native Win32 GDI • Hardware ARP Cache Probing • Zero External Dependencies • Sub-Second Discovery**

<br/>

[![Download GIN-NetScan](https://img.shields.io/badge/🚀%20Download-GIN--NetScan.exe%20(v035)-00E676?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_scripts/raw/main/Windows/GIN-NetScan/GIN-NetScan.exe)
[![Direct Mirror](https://img.shields.io/badge/📥%20Mirror-Direct%20Raw%20Download-0284C7?style=for-the-badge&logo=github&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_scripts/main/Windows/GIN-NetScan/GIN-NetScan.exe)
[![GitHub Repository](https://img.shields.io/badge/💻%20GitHub-Windows_scripts%2FGIN--NetScan-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_scripts/tree/main/Windows/GIN-NetScan)

---

`#GINNetScan` `#NetworkScanner` `#LANDiscovery` `#PortScanner` `#Win32API` `#GoLang` `#Windows11` `#Windows10` `#SysAdmin` `#DevOps` `#NetworkDiagnostics` `#SubnetScanner` `#CyberSecurity` `#ZeroDependencies` `#OpenSource` `#VladiMIR_AI` `#GinCz`

</div>

---

## ⚡ 1-Click PowerShell Launch & Download

Copy and paste into Windows PowerShell to download and run immediately with zero installation:

```powershell
Invoke-WebRequest -Uri "https://github.com/GinCz/Windows_scripts/raw/main/Windows/GIN-NetScan/GIN-NetScan.exe" -OutFile "$env:USERPROFILE\Downloads\GIN-NetScan.exe"; Start-Process "$env:USERPROFILE\Downloads\GIN-NetScan.exe"
```

---

## 💡 Overview & Architecture

**GIN-NetScan** is an ultra-fast, standalone hardware network discovery and diagnostic desktop engine engineered in native **Go (1.22+)** using direct **Win32 API** and **GDI** drawing. It operates completely independently without requiring .NET Framework, Java, Python, packet-filter drivers (no WinPcap or Npcap required), or third-party background services.

By combining low-level Windows Socket APIs, asynchronous hardware ARP cache queries (`SendARP`), and concurrent multi-threaded ICMP ping routines, GIN-NetScan scans entire `/24` (254 hosts) and `/16` (65,534 hosts) subnets in sub-second cycles with an idle memory footprint of only **~2.5 to 3.5 MB RAM**.

---

## 🌟 Key Features

* **⚡ Asynchronous Hardware ARP & ICMP Probing:** Queries network adapters directly through kernel-level ARP tables and concurrent ICMP echoes for immediate host availability.
* **🎨 Real-Time Color-Coded Latency (RTT):**
  * `< 5 ms`: **Emerald Green** — Ultra-fast wired local gigabit/10G LAN.
  * `< 30 ms`: **Fluent Blue** — Excellent, stable Wi-Fi or local network connection.
  * `≥ 30 ms`: **Amber / Coral Orange** — High latency, Wi-Fi interference, or congested route.
* **🔍 Built-in 36-Port Service Auditor:** Instant on-demand TCP service inspection across 36 industry-standard administration, web, database, cloud, and IoT ports (triggered via right-click on any detected node).
* **🌈 Color-Coded Hardware Device Classification:** Automated OUI MAC-address decoding mapping nodes into 11 distinct color classes with full-color visual indicators.
* **💾 1-Click Inventory Text Export:** Saves comprehensive network audit logs directly to disk in clean UTF-8 text formatting.
* **📦 2-in-1 Portable Binary + Optional Native Installer:**
  * Fully portable standalone `.exe` — run from any folder, flash drive, or network share.
  * Built-in optional installer button registering into `C:\Program Files\GIN-NetScan\` with clean Windows Add/Remove Programs integration.

---

## 🌈 Color-Coded Device Classification

| Visual Indicator | Device Category | Distinct Accent Color | Typical Nodes & Vendors |
| :---: | :--- | :--- | :--- |
| 👑 🌐 | **Gateway / Core Router** | Royal Indigo / Purple | Default Gateway, Core MikroTik, Cisco, OPNsense, Ubiquiti UDM |
| 📱 🍎 | **Apple Ecosystem** | Apple Sky Blue | iPhone, iPad, MacBook, Mac Studio, iMac, Apple Watch |
| 📱 📲 | **Android & Smartphones** | Emerald Green | Samsung Galaxy, Google Pixel, Xiaomi, OnePlus, Android Tablets |
| 💻 🖥️ | **PC & Workstations** | Fluent Windows Blue | Windows 10/11 Desktops, Laptops, Linux Workstations |
| ⚡ 💡 | **Smart IoT Nodes & Sensors** | Warm Amber Gold | Smart Bulbs, Relays, ESP32 / ESP8266, Zigbee / Matter Hubs |
| 📡 📶 | **Access Points & Mesh** | Cyan / Teal | UniFi APs, Keenetic, TP-Link Omada, Aruba Networks |
| 📹 📷 | **Surveillance Cameras** | Radiant Coral Red | IP Cameras, RTSP Streamers, Hikvision, Dahua, Reolink NVRs |
| 📺 🎬 | **Smart TVs & Media Boxes** | Vibrant Magenta / Violet | Android TV, Apple TV, Google TV, Samsung Tizen, LG webOS |
| 🖨️ 📄 | **Network Printers** | Warm Bronze / Amber | HP LaserJet, Canon, Epson, Brother Network MFP |
| 💻 🗄️ | **NAS Servers & Storage** | Deep Navy Blue | Synology DiskStation, QNAP, TrueNAS, Samba File Servers |
| 👻 🕵️ | **Ghost / Stealth Nodes** | Slate Neutral Gray | Unidentified OUI, Stealth Firewall Nodes, Virtual Adapters |

---

## 🔍 Built-in 36-Port Service Auditor

GIN-NetScan includes an integrated multi-threaded TCP port scanner verifying the 36 most critical network service ports:

| Port | Service Protocol | Primary Role & Layer |
| :---: | :--- | :--- |
| **21** | FTP | File Transfer Protocol |
| **22** | SSH | Secure Shell Remote Administration |
| **23** | Telnet | Legacy Remote Terminal |
| **25** | SMTP | Mail Transfer Agent |
| **53** | DNS | Domain Name System Resolver |
| **80** | HTTP | Plaintext World Wide Web |
| **110** | POP3 | Post Office Protocol Mail Retrieval |
| **135** | MS-RPC | Microsoft Windows RPC Endpoint Mapper |
| **139** | NetBIOS | Windows NetBIOS Session Service |
| **143** | IMAP | Internet Message Access Protocol |
| **443** | HTTPS | Encrypted TLS Web Service |
| **445** | SMB | Microsoft Directory & File Sharing |
| **993** | IMAPS | Encrypted IMAP over TLS |
| **995** | POP3S | Encrypted POP3 over TLS |
| **1433** | MSSQL | Microsoft SQL Server Database |
| **1521** | Oracle DB | Oracle Database Listener |
| **1883** | MQTT | IoT Message Queuing Telemetry Transport |
| **3306** | MySQL | MySQL & MariaDB Relational Database |
| **3389** | RDP | Windows Remote Desktop Protocol |
| **5000** | Synology / UPnP | Synology DSM Management & UPnP Services |
| **5432** | PostgreSQL | PostgreSQL Object-Relational Database |
| **5900** | VNC | Virtual Network Computing Remote Screen |
| **6379** | Redis | In-Memory Key-Value Data Store |
| **8000** | Dev HTTP | Alternative Web Server / FastAPI / Django |
| **8080** | HTTP Alt | Apache Tomcat, Web Proxy, Alternate HTTP |
| **8443** | HTTPS Alt | Alternative SSL/TLS Web Administrative Console |
| **8888** | Web Console | Jupyter, Web Admin Dashboards, FastPanel |
| **9000** | Portainer | Docker Container Management UI / FastPanel PHP |
| **9090** | Prometheus | Prometheus Metrics Exporter & Cockpit |
| **9443** | Portainer SSL | Secure Docker Container Management HTTPS |

---

## 👤 Author & Architecture

* **Author & Lead Architect:** **Vladimir Bulantsev** ([@GinCz](https://github.com/GinCz)) & **VladiMIR+AI**
* **Engineering Background:** Senior Infrastructure & DevOps Engineer, PCI DSS Certified Analyst, Windows & Linux Sysadmin.
* **GitHub Profile:** [https://github.com/GinCz ↗](https://github.com/GinCz)
* **LinkedIn:** [https://www.linkedin.com/in/gincz/ ↗](https://www.linkedin.com/in/gincz/)
* **Repository:** [https://github.com/GinCz/Windows_scripts ↗](https://github.com/GinCz/Windows_scripts)

---

## 📄 License & Distribution

Distributed under the **MIT License**. Free for personal, academic, and commercial use.  
Developed with zero third-party telemetry, zero advertisement frameworks, and zero external runtime bloat.

---

<div align="center">

`#GINNetScan` `#NetworkScanner` `#LANDiscovery` `#PortScanner` `#Win32API` `#GoLang` `#Windows11` `#Windows10` `#SysAdmin` `#DevOps` `#NetworkDiagnostics` `#SubnetScanner` `#CyberSecurity` `#ZeroDependencies` `#OpenSource` `#VladiMIR_AI` `#GinCz`

</div>
