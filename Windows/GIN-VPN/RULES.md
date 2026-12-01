# 📌 Mandatory Rules for Windows EXE Applications (Strict Windows Application & Release Protocol)

> **Status:** Absolute protocol for all Windows projects (GIN-VPN, GIN-NetScan, and any others)  
> **Owner:** Vladimir Bulantsev (GinCz)  
> **Approval Date:** 30.10.2026  

---

## 🔒 1. Feature Preservation (Zero Regression Rule)
- **NOTHING FROM EXISTING FUNCTIONALITY MAY BE REMOVED**, unless the user (Vladimir) explicitly and specifically asks for it.
- All existing UI elements, buttons, logic, profiles, diagnostics, network protocols, hotkeys, and context menus must be strictly preserved and remain fully functional across all modifications.

---

## ⚡ 2. New Version on Every Change (Auto-Bump Version)
- On **ANY** change, fix, addition, or removal of features, **a new working version is ALWAYS created** (for example, `v023` -> `v024`, `v034` -> `v035`).
- The version number is synchronously updated across all project files:
  1. In code constants (`AppVersion = "v024"`, `AppTitle = "...[v024]"`);
  2. In the compiled binary filename (`<AppName>_v024.exe`);
  3. In documentation (`README.md`, `version.txt`);
  4. In the Windows Registry and installers (`DisplayVersion`).

---

## 📦 3. Lightweight Online Installer Standard (<AppName>_Installer.exe)
- **Unified naming:** `<AppName>_Installer.exe` (for example: `GIN-VPN_Installer.exe`).
- **Compact and native:** Native C#/.NET (.NET 4.0/4.8, csc.exe) up to **50–70 KB** in size with the branded icon.
- **Dynamic version polling:** Before starting the download, the installer polls `version.json` / `version.txt` (with an anti-cache timestamp) and determines the latest release number.
- **Versioned link priority:** Downloads use versioned URLs first (`<AppName>_v<LATEST>.exe`).
- **Stale mirror protection (Anti-Stale):** The downloaded temporary file is checked for the target version signature. If a mirror returns an old binary, it is discarded and the installer falls back to the next mirror (GitHub / CloudCore-191).
- **Storage location:** Stored in the MEGA utilities directory (`D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\VPN\GIN-VPN_Installer.exe`). Storing the monolithic 20 MB binary in MEGA is not required.

---

## 🖥️ 4. Desktop Delivery and Shortcuts
- **FORBIDDEN to copy the heavy binary to the Desktop (`D:\MEGA\DOCS\desktop - NO`):** Vladimir updates programs via the built-in auto-update system.
- Only the clean shortcut `GIN-VPN.lnk` is placed on the Desktop.

---

## 🌐 5. GitHub Synchronization (GitHub Project Release)
- The compiled binary (`<AppName>_v<NEW>.exe` and `<AppName>.exe`), installer `<AppName>_Installer.exe`, source code, manifests (`version.json`, `version.txt`), and `README.md` are immediately committed and pushed to the project repositories:
  - [Windows_Public ↗](https://github.com/GinCz/Windows_Public) — `Windows/<AppName>/`
  - [Secret_Privat ↗](https://github.com/GinCz/Secret_Privat) — `Windows/<AppName>/`
- Old binaries are removed from repositories (`git rm <old_binary>.exe`) to avoid bloating Git history.

---

## ⚡ 6. Auto-Update Cache Protection Protocol (Anti-Cache Protocol)
- During auto-update releases, the following files are always synchronized:
  1. `version.json` (structured release manifest);
  2. `version.txt` (plain-text version number `vXXX`);
  3. `README.md` (public badges and links).
- All HTTP requests for checking and downloading updates must include:
  - Anti-cache headers: `Cache-Control: no-cache, no-store, must-revalidate`, `Pragma: no-cache`.
  - A unique timestamp query parameter in the URL (`?t=<nanoseconds>`) to bypass the 5-minute Fastly CDN cache TTL on `raw.githubusercontent.com`.
  - Numeric version comparison: `parseVersionNumber(remote) > parseVersionNumber(local)`.

---

## 🛑 Absolute Prohibitions
- ❌ **FORBIDDEN** to trim, drop, or break existing features without an explicit request.
- ❌ **FORBIDDEN** to make edits without incrementing the version and rebuilding the `.exe`.
- ❌ **FORBIDDEN** to copy GIN-VPN binaries to the Desktop (`D:\MEGA\DOCS\desktop - NO`).
- ❌ **FORBIDDEN** to complete a task without verifying the lightweight installer is up to date in `/MEGA/WIN-FLASH/Util-WINDOWS/N E T\VPN/`.
- ❌ **FORBIDDEN** to release an installer without an actual-version validation mechanism.
