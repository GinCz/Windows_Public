# Changelog — GIN Jobs.cz Tracker

## v003 (2026-12-21)
- Translated entire extension (`manifest.json`, `background.js`, `content.js`, tooltips) to **English**.
- Simplified toolbar indicator to **Grey** (first visit / not applied yet) and **Green Checkmark** (already applied); removed the red icon completely.
- Published to `GinCz/Windows_Public` under `Google-Chrome/GIN-JobsCz-Tracker/` with multilingual documentation (`README.md`, `README.ru.md`, `README.cs.md`) and direct ZIP download.

## v002 (2026-12-21)
- Removed all in-page floating badges, CSS overlays, and popup UI in favor of a pure toolbar icon indicator (`background.js` MV3 service worker).
- Added 1-click manual toggle on the toolbar icon.

## v001 (2026-12-21)
- Initial release with `chrome.storage.local` tracking for `Odpovědět` and `Odeslat odpověď` clicks and SPA navigation detection on `jobs.cz`.
