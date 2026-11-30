# 📜 GIN-NetScan: Changelog & Architecture Evolution

> **Project:** GIN-NetScan by VladiMIR+AI  
> **Repository:** [Windows_scripts / GIN-NetScan ↗](https://github.com/GinCz/Windows_scripts/tree/main/Windows/GIN-NetScan)  
> **Author:** Vladimir Bulantsev ([@GinCz ↗](https://github.com/GinCz))  
> **Purpose:** Comprehensive chronological release history, network optimizations, and Win32 engine evolutions.

---

## 🔬 Release History & Technical Breakdown

<details open>
<summary><b>🔥 Release v035 — ARP/ICMP Probing Optimization & Color-Coded Categorization [Current Production Release]</b></summary>
<br>

* **Core Enhancements:**
  - Optimized parallel network discovery across local subnets (`/24`, `/16`) through direct Windows kernel ARP table queries and multi-threaded ICMP ping routines.
  - Enhanced color differentiation of network nodes based on hardware MAC OUI vendors (Apple, Android, IoT, Routers, Surveillance Cameras, NAS, Printers).
  - Improved UI rendering performance using double-buffered Win32 GDI drawing, keeping idle memory consumption around ~2.5–3.5 MB RAM.
  - Refined on-demand 36-port service inspection dialog with instant port status indicators.
</details>

<details>
<summary><b>📦 Release v025 — Native Win32 GDI Redesign & Dual-Mode Installer</b></summary>
<br>

* **Architecture Highlights:**
  - Migrated UI components to pure Win32 GDI owner-drawn controls (`BS_OWNERDRAW`), eliminating all third-party UI dependencies.
  - Introduced 2-in-1 hybrid binary: runs 100% portably or installs into `C:\Program Files\GIN-NetScan` with clean Start Menu shortcuts.
  - Added 1-Click UTF-8 formatted network audit text log export.
</details>

<details>
<summary><b>🚀 Release v010 — Initial Go Engine Prototype</b></summary>
<br>

* **Foundational Architecture:**
  - Replaced legacy PowerShell/C# discovery scripts with a standalone high-performance compiled Go binary.
  - Sub-second `/24` subnet scanning via asynchronous socket calls.
</details>

---

<div align="center">

`#GINNetScan` `#Changelog` `#NetworkDiscovery` `#PortAuditor` `#GoLang` `#Win32API` `#SysAdmin` `#VladiMIR_AI` `#GinCz`

</div>
