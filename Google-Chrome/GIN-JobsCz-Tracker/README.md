<div align="center">

# GIN Job Tracker (`v010`)

**Language:** 🇬🇧 **English** | [🇷🇺 Русский](README.ru.md) | [🇨🇿 Čeština](README.cs.md)

![Platform](https://img.shields.io/badge/Browser-Chrome%20%7C%20Cent%20Browser%20%7C%20Edge-4285F4?logo=googlechrome&logoColor=white)
![Manifest](https://img.shields.io/badge/Manifest-V3-10B981)
![Version](https://img.shields.io/badge/Extension-v010-brightgreen)
![Installer](https://img.shields.io/badge/Installer-v012.cmd-blue)
![Portals](https://img.shields.io/badge/Portals-24%20Supported-blue)
![License](https://img.shields.io/badge/License-MIT-blue)

A zero-clutter, privacy-first Chromium extension that tracks which job vacancies you have already applied to across **24 Czech & international job portals** — using only the toolbar icon.

**[⬇️ Download GIN-JobsCz-Tracker_v010.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v010.zip)** • **[🚀 1-Click Installer (`v012.cmd`)](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_Install_v012.cmd)**

</div>

---

## 🎯 How It Works
No popups, no banners, no overlays on the webpage — only the toolbar icon in the top-right corner:
- **Grey Icon (`⚪`)**: First visit / not applied yet (or non-vacancy page).
- **Green Checkmark Icon (`✅`)**: You already submitted an application on this vacancy (`Odeslat odpověď`, `Submit application`, etc.). Hovering over the icon shows the portal name, exact date & time (`DD.MM.YYYY HH:MM`), and vacancy ID.
- **1-Click Manual Toggle**: Clicking the toolbar icon on any supported vacancy page manually toggles its status between **Grey** and **Green Checkmark** (useful when applying via an external ATS).
- **Permanent Local Storage & 1-Click Backup/Restore**: Stored in `chrome.storage.local` forever (~50,000+ vacancies). Right-click the icon → **Backup History (Export JSON)** to save a single `.json` file, or **Restore History (Import JSON)** after a clean reinstall.

---

## 🚀 1-Click Installation (Windows — Cent Browser / Chrome)
Run **[GIN-JobsCz-Tracker_Install_v012.cmd](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_Install_v012.cmd)**:
1. Self-elevates in an **Administrator PowerShell** window (single UAC prompt).
2. Downloads the latest release (`v010`) directly from GitHub over TLS 1.2/1.3 (`curl.exe`).
3. Extracts files to `%LOCALAPPDATA%\GIN-JobsCz-Tracker` and verifies all required assets.
4. Registers the `gin-jobtracker-update://` protocol in `HKCU\Software\Classes` for future 1-click updates.
5. Copies `%LOCALAPPDATA%\GIN-JobsCz-Tracker` to your clipboard (`Ctrl+V`).
6. **One-time browser step:** Open `chrome://extensions/` in your address bar, enable **Developer mode**, click **Load unpacked**, press **`Ctrl+V`** → **Enter**, and **Pin** the icon to the toolbar.
   *(Note: Chromium blocks external processes from opening `chrome://` URLs and requires a local folder path for unpacked extensions — this manual step is only needed once.)*

### 🔄 Future Updates (Right-Click Inside Browser)
Once installed via `v012.cmd`, you never need to download ZIPs manually:
- **Right-click the toolbar icon → `Update from GitHub`**.
- If a newer version is available on GitHub, the extension triggers `gin-jobtracker-update://run` → `Update-Silent.cmd` downloads & unpacks the update over `%LOCALAPPDATA%\GIN-JobsCz-Tracker` and restarts Cent Browser with `--restore-last-session` (preserving all open tabs and 100% of your application history).
- *(On the very first update, check "Always allow" in the browser confirmation dialog.)*

---

## 🌍 Supported Job Portals (24)

### 🇨🇿 Czech Republic
- **Jobs.cz** (`jobs.cz` + company subdomains like `vzp.jobs.cz`, `teamio.com`)
- **Práce.cz** (`prace.cz`)
- **Profesia.cz** (`profesia.cz`)
- **StartupJobs.cz** (`startupjobs.cz`)
- **VolnáMísta.cz** (`volnamista.cz`)
- **HitPráce.cz** (`hitprace.cz`)
- **JenPráce.cz** (`jenprace.cz`)
- **DobráPráce.cz** (`dobraprace.cz`)
- **NaBrigádu** (`nabrigadu.cz`, `nabrigadu.info`)
- **Bazoš.cz** (`prace.bazos.cz`, `bazos.cz`)
- **Cocuma.cz** (`cocuma.cz`)
- **Fajn-Brigády.cz** (`fajn-brigady.cz`)
- **ÚřadPráce.cz** (`uradprace.cz`)
- **Atmoskop.cz** (`atmoskop.cz`)

### 🌐 International & Remote
- **LinkedIn Jobs** (`linkedin.com`)
- **Indeed** (`indeed.com`, `cz.indeed.com`)
- **Glassdoor** (`glassdoor.com`, `glassdoor.co.uk`)
- **Arc.dev** (`arc.dev`)
- **Jobeka** (`jobeka.com`, `jobeka.cz`)
- **No Fluff Jobs** (`nofluffjobs.com`)
- **Welcome to the Jungle** (`welcometothejungle.com`)
- **Jooble** (`jooble.org`, `cz.jooble.org`)
- **RemoteOK** (`remoteok.com`)
- **We Work Remotely** (`weworkremotely.com`)
- **Monster** (`monster.com`, `monster.cz`)
