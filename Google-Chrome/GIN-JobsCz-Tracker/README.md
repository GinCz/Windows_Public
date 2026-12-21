<div align="center">

# GIN Job Tracker (`v006`)

**Language:** 🇬🇧 **English** | [🇷🇺 Русский](README.ru.md) | [🇨🇿 Čeština](README.cs.md)

![Platform](https://img.shields.io/badge/Browser-Chrome%20%7C%20Cent%20Browser%20%7C%20Edge-4285F4?logo=googlechrome&logoColor=white)
![Manifest](https://img.shields.io/badge/Manifest-V3-10B981)
![Version](https://img.shields.io/badge/Version-v006-brightgreen)
![Portals](https://img.shields.io/badge/Portals-24%20Supported-blue)
![License](https://img.shields.io/badge/License-MIT-blue)

A zero-clutter, privacy-first Chromium extension that tracks which job vacancies you have already applied to across **24 Czech & international job portals** — using only the toolbar icon.

**[⬇️ Download GIN-JobsCz-Tracker_v006.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v006.zip)** • **[🚀 1-Click Installer (.cmd)](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_Install_v009.cmd)**

</div>

---

## 🎯 How It Works
No popups, no banners, no overlays on the page — only the toolbar icon in the top-right corner:
- **Grey Icon (`⚪`)**: First visit / not applied yet (or non-vacancy page).
- **Green Checkmark Icon (`✅`)**: You already submitted an application on this vacancy (`Odeslat odpověď`, `Submit application`, etc.). Hovering over the icon shows the portal name, exact date & time (`DD.MM.YYYY HH:MM`), and vacancy ID.
- **1-Click Manual Toggle**: Clicking the toolbar icon on any supported vacancy page manually toggles its status between **Grey** and **Green Checkmark** (useful when applying via an external ATS).
- **Right-Click Update from GitHub**: Right-click the toolbar icon → **Update from GitHub** to check for a newer release in `GinCz/Windows_Public` and download it immediately.
- **Permanent Local Storage**: Stored in `chrome.storage.local` forever (~50,000+ vacancies capacity) — survives browser restarts and ClearCache.

---

## 🌍 Supported Job Portals (24)

### 🇨🇿 Czech Republic
- **Jobs.cz** (`jobs.cz`)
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

---

## 📦 Installation (Cent Browser / Google Chrome)
1. Download **[GIN-JobsCz-Tracker_v006.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v006.zip)** and extract it to a permanent folder (e.g., `D:\AI\Extensions\GIN-JobsCz-Tracker\`).
2. Open `chrome://extensions/` in your browser.
3. Enable **Developer mode** (top-right toggle).
4. Click **Load unpacked** and select the extracted folder (or click **Reload (↻)** if updating).
5. Pin `GIN Job Tracker` to the top-right toolbar.
