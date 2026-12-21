<div align="center">

# GIN Jobs.cz Tracker (`v003`)

**Language:** 🇬🇧 **English** | [🇷🇺 Русский](README.ru.md) | [🇨🇿 Čeština](README.cs.md)

![Platform](https://img.shields.io/badge/Browser-Chrome%20%7C%20Cent%20Browser%20%7C%20Edge-4285F4?logo=googlechrome&logoColor=white)
![Manifest](https://img.shields.io/badge/Manifest-V3-10B981)
![Version](https://img.shields.io/badge/Version-v003-brightgreen)
![License](https://img.shields.io/badge/License-MIT-blue)

A zero-clutter, privacy-first Chromium extension that tracks which **Jobs.cz** vacancies you have already applied to — using only the toolbar icon.

**[⬇️ Download GIN-JobsCz-Tracker_v003.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v003.zip)**

</div>

---

## 🎯 Why This Extension Exists
When browsing job listings on **Jobs.cz** (`/rpd/<ID>/` or `/jof/<ID>/`), the website does not clearly mark whether you already clicked **Odpovědět** or submitted **Odeslat odpověď** days, weeks, or months ago.

**GIN Jobs.cz Tracker** solves this without adding any popups, banners, or overlays to the webpage:
- **Grey Icon (`⚪`)**: You have not applied to this vacancy yet (or you are on a non-vacancy page).
- **Green Checkmark Icon (`✅`)**: You already clicked **Odpovědět** or submitted **Odeslat odpověď** on this vacancy. Hovering over the icon shows the exact date and time (`DD.MM.YYYY HH:MM`).
- **1-Click Manual Toggle**: Clicking the toolbar icon on any Jobs.cz vacancy page toggles its status between **Grey** and **Green** manually.

---

## ⚙️ Technical Features
- **Manifest V3** architecture with lightweight `background.js` service worker.
- **SPA Navigation Support**: Detects Next.js App Router client-side URL changes on `jobs.cz` automatically.
- **100% Local & Private**: Stores application timestamps locally in `chrome.storage.local` — zero external servers, zero telemetry, zero ads.
- **Compatible Browsers**: Cent Browser, Google Chrome, Microsoft Edge, Brave, Opera, Vivaldi.

---

## 📦 Installation (Cent Browser / Google Chrome)
1. Download **[GIN-JobsCz-Tracker_v003.zip](https://github.com/GinCz/Windows_Public/raw/main/Google-Chrome/GIN-JobsCz-Tracker/GIN-JobsCz-Tracker_v003.zip)** and extract it to a permanent folder (e.g., `D:\AI\Extensions\GIN-JobsCz-Tracker\`).
2. Open `chrome://extensions/` in your browser.
3. Enable **Developer mode** (top-right toggle).
4. Click **Load unpacked** and select the extracted folder.
5. Click the **Extensions (puzzle)** icon in the top-right toolbar and **Pin** `GIN Jobs.cz Tracker` so it stays visible next to your other toolbar icons.

---

## 🔄 Changelog (`v003`)
- Switched all UI tooltips, manifest metadata, and code comments to **English**.
- Simplified indicator states strictly to **Grey** (not applied) and **Green Checkmark** (applied); removed the red icon.
- Added multilingual documentation (`README.md`, `README.ru.md`, `README.cs.md`) and direct ZIP archive release in `GinCz/Windows_Public`.
