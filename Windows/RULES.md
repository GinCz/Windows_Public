# 📌 Mandatory Rules for Windows EXE Applications and Installers (Strict Windows Application & Release Protocol)

> **Status:** Absolute regulation for all Windows projects (GIN-VPN, GIN-NetScan, installers, and all others)  
> **Owner:** Vladimir Bulantsev (GinCz)  
> **Updated:** 30.10.2026  

---

## 🔒 1. Feature Preservation (Zero Regression Rule)
- **NOTHING FROM EXISTING FUNCTIONALITY MAY BE REMOVED** unless the user (Vladimir) specifically and explicitly requests it.
- All existing UI elements, buttons, logic, profiles, diagnostics, network protocols, hotkeys, and context menus must be strictly preserved and remain fully functional across any updates.

---

## ⚡ 2. New Version on Every Change, v000 Format, and .exe Properties (Strict Auto-Bump & PE Metadata Standard)
1. **Every change increments the version:**
   - On **ANY** change, fix, addition, or feature improvement, **the next working version is ALWAYS created** (for example, `v002` -> `v003`, `v040` -> `v041`).
2. **Version number format — strictly three digits:**
   - The version is written strictly with a lowercase `v` and three digits: for example, `v003`, `v030`, `v041`, `v105`.
3. **Prohibition on putting the version number in the installed executable filename:**
   - The application executable is named strictly: `<AppName>.exe` (and the release installer: `<AppName>_Setup.exe` or `<AppName>_vXXX.exe`).
4. **Mandatory and complete population of .exe file properties (Windows PE Details & Tooltip):**
   - In the properties of every `.exe` file, ALL fields are ALWAYS populated without exception via Windows resources (`VERSIONINFO` / `app.rc` / `AssemblyInfo.cs` / `windres`):
     - **`LegalCopyright`:** strictly `VladiMIR+AI` (writing "Bulantsev", "GinCz", "Goth", etc. is strictly prohibited);
     - **`CompanyName`:** strictly `VladiMIR+AI`;
     - **`FileDescription`:** `<AppName>_vXXX` (application name, underscore, lowercase `v` and three version digits, for example `GIN-Installer_v030`, `GIN-Voice_v041`, `GIN-NetScan_v015`);
     - **`ProductName`:** `<AppName>_vXXX` (application name, underscore, lowercase `v` and three version digits, for example `GIN-Installer_v030`);
     - **`ProductVersion`:** strictly `vXXX` (for example `v030`, `v041`);
     - **`FileVersion` (text string in `StringFileInfo`):** strictly `vXXX` (or `0.XXX.0.0`);
     - **`FileVersion` (system binary structure `VS_FIXEDFILEINFO` / `AssemblyVersion` / `FILEVERSION`):** strictly `0.XXX.0.0` (for example, for `v030` -> `0.30.0.0`, for `v041` -> `0.41.0.0`, for `v001` -> `0.1.0.0`);
     - **Resource language:** English (`English (United States)`, `040904b0` / `langID 0x0409`, `charset 0x04b0` / `1200 Unicode`);
     - **Modification date:** system build / file creation date is preserved.
   - **Main requirement:** when hovering the mouse cursor in Windows Explorer, in the tooltip and in the "Details" tab of the file properties, the version number, description `<AppName>_vXXX`, and author `VladiMIR+AI` must be visible immediately and completely.
5. **Synchronous update of all project files:**
   - The version number is updated synchronously:
     - In PE resources (`app.rc` / `AssemblyInfo.cs` / `rsrc_windows_amd64.syso`);
     - In code constants (`AppVersion = "v041"`, `AppTitle = "...[v041]"`);
     - In documentation (`README.md`, `CHANGELOG.md`, `version.json`, `version.txt`);
     - In the Windows Registry (`DisplayVersion`).

---

## 🖥️ 3. Binary Delivery — ONLY to Vladimir's Desktop in MEGA (D:\MEGA\DOCS\desktop)
1. **Total ban on writing to Server_222:**
   - **We NO LONGER write to the network share folder on Server_222!** Writing compiled files to DE-222 server shares (`/storage/soft/...`, `S:\soft\...`, `\\DE-222\...`) is strictly prohibited.
2. **Writing EXCLUSIVELY to Desktop in MEGA Cloud:**
   - All newly created files, utilities, BAT/CMD scripts, PowerShell launchers, compiled `.exe` files, and installers **MUST be written by the agent ONLY to Vladimir's Desktop at:**
     - Vladimir's local path: `D:\MEGA\DOCS\desktop`
     - MEGA cloud path: `/MEGA/DOCS/desktop/` (command: `mega-put -c "<file>" "/MEGA/DOCS/desktop/"`).
3. **Self-sorting principle:**
   - **After verifying on the Desktop, Vladimir moves them to their target system folders himself.** The agent does not have the right to arbitrarily scatter binaries across other storage folders.
4. **Single current version on the Desktop:**
   - The Desktop in `D:\MEGA\DOCS\desktop\` always contains only the current copy of the file. All old versions are immediately deleted before upload:
     ```bash
     mega-rm -f "/MEGA/DOCS/desktop/<AppName>_Setup_v*.exe" "/MEGA/DOCS/desktop/<AppName>_v*.exe" 2>/dev/null || true
     mega-put -c "<AppName>_v<NEW>.exe" "/MEGA/DOCS/desktop/"
     mega-put -c "<AppName>.exe" "/MEGA/DOCS/desktop/"
     ```

---

## 🔒 4. Separation of Private and Public Repositories (Private vs Public Repo Architecture)
1. **Source code — ONLY in private repositories:**
   - All source code (`.cs`, `.go`, `.c`, `.cpp`, `.h`, `.manifest`, `.rc`, `.syso`, `build.bat`, build scripts, and internal configs) is stored **ONLY IN PRIVATE REPOSITORIES** (`Secret_Privat`, etc.).
   - Publishing Windows application source code to public repositories is strictly prohibited.
2. **Public repositories — ONLY English description and installer:**
   - In public repositories (`Windows_scripts`, `Linux_Server_Public`, etc.), inside the `Windows/<AppName>/` folder, only the following are placed:
     - **ONLY an English description** (`README.md` strictly in English);
     - **ONLY the compiled release installer / binary** (`.exe`).
     - No source code files, compilation scripts, or auxiliary internal project files may exist in public repositories.

---

## 📦 5. Standard for Lightweight Online Installers (<AppName>_Installer.exe)
1. **Unified naming standard:**
   - All compact online installers must strictly follow the format: `<AppName>_Installer.exe` (for example: `GIN-VPN_Installer.exe`, `GIN-NetScan_Installer.exe`).
   - Naming with an action prefix such as `Install_<AppName>.exe` is prohibited so that files in Windows Explorer and MEGA cloud directories automatically group alphabetically next to the main application.
2. **Characteristics and visual style:**
   - Native compact C#/.NET executable file up to **50–70 KB** in size (without heavy external frameworks or libraries, compiled using built-in `csc.exe` .NET 4.0/4.8).
   - Mandatory embedding of the branded application icon (`/win32icon:<AppName>.ico`).
   - Automatic administrator privilege elevation request (UAC elevation) when writing to `C:\Program Files` is required.
   - Dark-themed graphical interface with a live download progress bar, percentages, and display of the current mirror server.
3. **Dynamic version resolution and protection against stale mirrors (Anti-Stale):**
   - The installer must never blindly download an unversioned file `.../<AppName>.exe` from the first available server without checking the version.
   - Before downloading, the installer queries `version.json` / `version.txt` (with an anti-cache timestamp `?t=<timestamp>`), determining the exact latest version (e.g., `v079`) and the official release URL.
   - Downloading proceeds first via versioned URLs (`<AppName>_v<LATEST>.exe`).
   - Upon completion of the download, the temporary file undergoes mandatory content verification for the target version signature: if an external server returned a stale cached binary, the file is discarded and the installer falls back to the next mirror (GitHub / CloudCore-191).
4. **Storage location:**
   - The lightweight installer is stored in the cloud utilities directory `D:\MEGA\WIN-FLASH\Util-WINDOWS\...` instead of 20-megabyte monolithic distributions.

---

## 🌐 6. GitHub Synchronization (GitHub Project Release)
1. **Content separation between private and public repositories:**
   - **Private repository [Secret_Privat ↗](https://github.com/GinCz/Secret_Privat):**
     - Full source code of all projects (`Windows/<AppName>/`), build scripts, resources, manifests, and complete documentation.
   - **Public repositories ([Windows_Public ↗](https://github.com/GinCz/Windows_Public), [Linux_Server_Public ↗](https://github.com/GinCz/Linux_Server_Public)):**
     - The `Windows/<AppName>/` folder contains **ONLY** an English description (`README.md` in English) and **the compiled release binary/installer** (`.exe`).
     - Source code is **NOT PUBLISHED** to public repositories.
2. **Timely cleanup of old binaries:**
   - Old binaries are deleted from repositories (`git rm <old_binary>.exe`) so Git repository size does not bloat.

---

## 🔗 7. Ironclad Rule of Clickable Links and Repositories (Clickable Links & Repos Mandate)
1. **Strictly clickable Markdown links with arrow `↗`:**
   - All links sent to the user (Vladimir) in messages MUST be clickable GitHub links with an arrow `↗` at the end (for example: `[Windows_Public ↗](https://github.com/GinCz/Windows_Public)`).
   - Sending local file links (`file:///...`) or non-clickable plain text paths is strictly prohibited.
2. **Mandatory clickable repository link on any commits:**
   - When making any changes (commit, push) to the `Windows_Public` project or related repositories, the agent **MUST provide a direct clickable link to that exact GitHub repository in its response**.

---

## 🚫 8. Ban on Cloudflare Proxy for the GIN-Chat Project (4at.gincz.com Direct DNS)
1. **CATEGORICALLY PROHIBITED** to enable Cloudflare CDN proxying (orange cloud, `proxied: true`) for the `4at.gincz.com` domain.
2. The domain must operate exclusively via direct DNS (Grey Cloud, `proxied: false`) pointing to the `CloudCore_191` server (`31.59.126.191`), as Cloudflare IP pools are blocked in Russia.

---

## 🛑 Absolute Prohibitions
- ❌ **PROHIBITED** to write files to network folders/drives on Server_222 (`/storage/soft/`, `S:\soft\`, `\\DE-222\...`) — delivery goes **strictly to Vladimir's Desktop `D:\MEGA\DOCS\desktop`**.
- ❌ **PROHIBITED** to publish Windows application source code in public repositories.
- ❌ **PROHIBITED** to specify anything other than `VladiMIR+AI` in `LegalCopyright` or `CompanyName`.
- ❌ **PROHIBITED** to trim, drop, or break existing features without an explicit request.
- ❌ **PROHIBITED** to make edits without incrementing the version and rebuilding the `.exe`.
- ❌ **PROHIBITED** to finish a task without uploading the fresh binary or created CMD/BAT/EXE installer to `D:\MEGA\DOCS\desktop\`.
- ❌ **PROHIBITED** to leave old outdated binary versions on the Desktop.
- ❌ **PROHIBITED** to send the user local `file:///...` links or non-clickable text instead of GitHub links with arrow `↗`.
- ❌ **PROHIBITED** to enable Cloudflare orange cloud for `4at.gincz.com`.
- ❌ **PROHIBITED** to download outdated versions via the installer without version number validation.
