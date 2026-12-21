# Changelog — GIN Job Tracker

## v011 (2026-12-21)
- **Fixed Self-Lock in `Update-Silent.cmd`:** `Update-Silent.cmd` now copies itself to `%TEMP%\gin_jt_update_runner.cmd` before running PowerShell `Expand-Archive -Force`, preventing `tar.exe` from aborting when overwriting `Update-Silent.cmd` inside `%LOCALAPPDATA%\GIN-JobsCz-Tracker`. Also logs to `%TEMP%\gin_jt_update.log`.

## v010 (2026-12-21)
- **Right-Click Backup & Restore:** Added `Backup History (Export JSON)` (saves all tracked applications into a single `GIN-JobTracker-Backup_YYYY-MM-DD.json` file via `chrome.downloads`) and `Restore History (Import JSON)` (`restore.html` / `restore.js` to merge/restore from JSON after a clean browser reinstall).

## v009 (2026-12-21)
- **Silent Updater (`Update-Silent.cmd`) Fix:** Now force-closes Cent Browser (`taskkill /F /IM chrome.exe /T`), detects the most recently active profile (`Default` / `Profile *`), and relaunches Cent Browser directly into that profile with `--profile-directory` + `--restore-last-session` (no manual closing and no Profile Picker). Also uses `raw.githubusercontent.com` with cache-buster.

## v008 (2026-12-21)
- **Jobs.cz Company Subdomains & Teamio ATS:** Added full support for company-branded `*.jobs.cz` career subdomains (e.g. `vzp.jobs.cz`, `cnb.jobs.cz`, etc.) and `*.teamio.com` application forms in `manifest.json` and `portals.js`.

## v012 Installer (2026-12-21)
- **Full English Translation (`GIN-JobsCz-Tracker_Install_v012.cmd`):** Translated all installer console messages, prompts, and instructions to English for the public repository (`GinCz/Windows_Public`).
- **Documentation:** Updated `README.md` with full details on 1-click installation, `gin-jobtracker-update://` right-click updates, and Chromium's one-time `chrome://extensions/` security behavior.

## v011 Installer (2026-12-21)
- **TLS 1.2/1.3 & `curl.exe` Fix (`GIN-JobsCz-Tracker_Install_v011.cmd`):** Fixed PowerShell 5.1 SSL/TLS connection closed error on GitHub by forcing `Tls12 | Tls13` and using `curl.exe` with retries against `raw.githubusercontent.com` directly.

## v007 + v010 Installer (2026-12-21)
- **Zero-Click Local Auto-Update (`Update from GitHub`):** Right-clicking the icon → **Update from GitHub** now triggers `gin-jobtracker-update://run` when a newer version exists on GitHub.
- **`Update-Silent.cmd` + `GIN-JobsCz-Tracker_Install_v010.cmd`:** Installer registers `HKCU\Software\Classes\gin-jobtracker-update` pointing to `Update-Silent.cmd`, which silently downloads the latest ZIP, extracts over `%LOCALAPPDATA%\GIN-JobsCz-Tracker`, and restarts Cent Browser with `--restore-last-session` (preserving all tabs and history).

## v009 Installer (2026-12-21)
- **Active Profile Detection (`GIN-JobsCz-Tracker_Install_v009.cmd`):** Automatically detects the most recently used browser profile (`Default` / `Profile *`) and passes `--profile-directory` so `chrome://extensions/` opens directly inside the active profile instead of stopping at the Profile Picker.

## v008 Installer (2026-12-21)
- **Bugfix (`GIN-JobsCz-Tracker_Install_v008.cmd`):** Fixed `Invoke-Expression` regex matching (`(?ms)^#PS_BEGIN\r?\n(.*)^#PS_STOP`) so the embedded PowerShell block no longer captures `<#` from the wrapper line, and added `try/catch` error pause so the window never closes silently.

## v007 Installer (2026-12-21)
- **Admin PowerShell 1-Click Installer (`GIN-JobsCz-Tracker_Install_v007.cmd`):** Self-elevates as Administrator, runs embedded PowerShell (zero `.ps1` files), downloads the latest extension ZIP from GitHub, verifies file integrity and Cent Browser profile registration, copies path to clipboard, and pauses for key press before closing.

## v006 (2026-12-21)
- **Right-Click "Update from GitHub":** Added `contextMenus` item on the toolbar icon. Right-clicking the icon and selecting **Update from GitHub** checks `manifest.json` in `GinCz/Windows_Public`; if a newer version is available, it displays a `NEW` badge and downloads the latest ZIP archive automatically (or shows `OK` for 4s if already up to date).
- **1-Click Pure CMD Installer:** Added `GIN-JobsCz-Tracker_Install_v006.cmd` (CRLF, zero `.ps1` dependencies, uses built-in `curl.exe` + `tar.exe` + `clip.exe`) for first-time installation from GitHub.

## v005 (2026-12-21)
- **Multi-Portal Expansion (24 Czech & International Portals):** Added `portals.js` supporting:
  - **Czech Republic:** Jobs.cz, Práce.cz, Profesia.cz, StartupJobs.cz, VolnáMísta.cz, HitPráce.cz, JenPráce.cz, DobráPráce.cz, NaBrigádu (.cz / .info), Bazoš.cz (`prace.bazos.cz`), Cocuma.cz, Fajn-Brigády.cz, ÚřadPráce.cz, Atmoskop.cz.
  - **International / Remote:** LinkedIn Jobs, Indeed (`indeed.com`, `cz.indeed.com`), Glassdoor, Arc.dev, Jobeka (.com / .cz), NoFluffJobs, Welcome to the Jungle, Jooble, RemoteOK, We Work Remotely, Monster.
- **Namespaced Storage Keys:** Uses `<portal>:<id>` keys (with automatic backward compatibility for legacy `jobs.cz` numeric IDs from `v004`).
- **Multilingual Submit Detection:** Detects Czech, Slovak, and English application submit buttons (`Odeslat odpověď`, `Odeslat žádost`, `Submit application`, `Send application`, etc.) while ignoring search/login forms.

## v004 (2026-12-21)
- **Bugfix:** Removed `Odpovědět` (`clicked_reply`) auto-marking so merely opening an ad or inspecting the reply form no longer marks a vacancy as applied. Only clicking **Odeslat odpověď** (or submitting the `/jof/<ID>/` form) marks the vacancy with the green checkmark.

## v003 (2026-12-21)
- Translated extension to English; simplified states to Grey (not applied) and Green Checkmark (applied); published to `GinCz/Windows_Public` with EN/RU/CS documentation.

## v002 (2026-12-21)
- Removed all in-page floating badges and popup UI in favor of a pure toolbar icon indicator.

## v001 (2026-12-21)
- Initial release for `jobs.cz`.
