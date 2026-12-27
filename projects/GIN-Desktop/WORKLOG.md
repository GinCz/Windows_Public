## Update: v073 (2026-12-14)
- **Tray-Only Spinning Hypno Icon (Disabled Large Floating HypnoHUD)**:
  - Removed `_hypnoHUD.StartHypno()` from `StartTrayHypnoAnimation()` so only the small system tray icon itself transforms into the spinning hypnotic ball during wallpaper downloads/transitions, without spawning the 110×110 floating overlay window on the desktop.
- **v073 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v073_Setup.exe` (919,552 bytes, SHA-256: `77c6987a06ace934491d845c893f34dab0b7293f18e6b9f129ae7657d4d055f0`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v073_Setup.exe` (purged `v072`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v073_Setup.exe` (purged `v071`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v072 (2026-12-14)
- **Split Retro Wallpaper Categories (`80s`, `90s`, `2000s`) & 3-Column Grid**:
  - Split `CatRetrowave` into 3 separate categories:
    - `retro80s`: `📼 Ретро 80-е (Synthwave)` / `📼 Retro 80s (Synthwave)` (`"80s retro"`, `"retrowave"`, `"synthwave"`, `"outrun 80s"`), preserving `"retrowave"` alias compatibility.
    - `retro90s`: `🕹️ Ретро 90-е (Vaporwave)` / `🕹️ Retro 90s (Vaporwave)` (`"90s retro"`, `"90s aesthetic"`, `"vaporwave"`, `"90s vintage"`).
    - `retro00s`: `💿 Ретро 2000-е (Нулевые)` / `💿 Retro 2000s (Y2K)` (`"y2k aesthetic"`, `"2000s retro"`, `"frutiger aero"`, `"2000s vintage"`).
  - Updated the Wallpaper category grid from 2 columns × 10 rows to 3 columns × 8 rows (accommodating 22 categories cleanly above the separator).
- **v072 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v072_Setup.exe` (919,552 bytes, SHA-256: `4742458b46021db9fecddb8a648f771f6758257f292a0616e697be773e0212e2`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v072_Setup.exe` (purged `v071`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v072_Setup.exe` (purged `v070`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v071 (2026-12-14)
- **Wallpaper Categories Refinement (`Horses`, Merged `Ocean + Underwater`, New `Aurora`)**:
  - Renamed `CatDarkHorse` (`"darkhorse"`) from "Тёмная лошадка (Таинственное)" to **"🐎 Лошади"** (`🐎 Horses` / `🐎 Koně`) with general horse queries (`horses`, `wild horses`, `stallion horse`, `horse`).
  - Merged `CatOcean` and `CatUnderwater` into **"🌊 Океан, море и подводный мир"** (`🌊 Ocean, Sea & Underwater` / `🌊 Oceán, moře a podmořský svět`) with underwater queries included (keeping `"underwater"` alias compatibility).
  - Replaced the freed `CatUnderwater` slot with **"🌌 Северное сияние"** (`🌌 Aurora & Northern Lights` / `🌌 Polární záře`, key `"aurora"`, queries: `aurora borealis`, `northern lights`, `aurora night sky`, `aurora`).
- **v071 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v071_Setup.exe` (916,480 bytes, SHA-256: `35d128f07be73ef1388107c68877728e57af6cab23a3cc5103da861b04b93133`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v071_Setup.exe` (purged `v070`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v071_Setup.exe` (purged `v069`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v070 (2026-12-14)
- **Replaced Duplicate Wallpaper Category (`Architecture & Cities`) with `Mountains & Peaks`**:
  - `CatCity` and `CatArchitecture` both referenced "Cities & Architecture" in EN/RU/CS. Replaced `CatArchitecture` (`"architecture"`) in the UI, I18n (`🏔️ Mountains & Peaks` / `🏔️ Горы и Вершины` / `🏔️ Hory a vrcholy`), and query mapping with `"mountains"` (`"mountain peaks"`, `"snowy mountains"`, `"alpine landscape"`, `"mountains"`), while keeping `"architecture"` alias compatibility in `GetQueriesForCategory`.
- **v070 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v070_Setup.exe` (916,480 bytes, SHA-256: `b8738c5fefccb48fdfc140e71550f318c5ac99a2f23dce7b04b5da4a569f5a16`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v070_Setup.exe` (purged `v069`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v070_Setup.exe` (purged `v068`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v069 (2026-12-14)
- **Fixed Dock Right-Click Context Menu Disappearing on Mouse Move**:
  - **Root Cause:** `ShowMainMenu` opened `ContextMenuStrip` at `(0, anchor.Height + 2)` instead of `Cursor.Position`, and moving the mouse down across folder buttons on the dock triggered `OpenFolderDropDown()` (`MouseEnter`/`MouseMove`/timer), which called `CloseActiveDropDown()` and immediately closed the context menu; additionally, the dock auto-hide timer could hide the dock while the menu was open.
  - **Fix:** Added `_isContextMenuOpen` guard in `DockBarForm` (set in `ShowMainMenu`, cleared in `menu.Closed`), paused dock auto-hide and folder hover dropdowns while `_isContextMenuOpen` (or a visible `ContextMenuStrip`) is active, and positioned the menu at `Cursor.Position`.
- **v069 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v069_Setup.exe` (916,480 bytes, SHA-256: `61dd1e871cb47e58793b875fc8b1963402df9deeacf3d03ca5815ae147aa4745`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v069_Setup.exe` (purged `v068`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v069_Setup.exe` (purged `v067`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v068 (2026-12-14)
- **App Title & Version Cleanup (`GIN Dock Wallpaper` ➔ `GIN-Desktop`)**:
  - Updated all remaining legacy `GIN Dock Wallpaper` and `v059` strings in `GIN-Desktop.cs` (I18n `AppTitle` & `AboutTitle` across EN/RU/CS, `SettingsForm` title, `About` label, `MessageBox` dialogs, and `User-Agent` headers) to `GIN-Desktop` / `v068`.
- **Fixed Double Wallpaper Change on Apply**:
  - **Root Cause:** `CommitSettings(true)` called `_wallpaperEngine.SetEnabled(_config.EnableWallpaper)` (which unconditionally called `TriggerNextWallpaperAsync()`) and then immediately called `_wallpaperEngine.TriggerNextWallpaperAsync()` a second time, queuing a second download via `_queuedRequest` and changing the wallpaper twice in ~1 second.
  - **Fix:** Updated `WallpaperEngine.SetEnabled(bool enable, bool triggerImmediately = true)` to only auto-trigger on a `false -> true` transition when `triggerImmediately` is true, and updated `CommitSettings` to pass `triggerImmediately: false` and trigger `TriggerNextWallpaperAsync` strictly once.
- **Persistent 350-Item Per-Category History & Round-Robin Category Rotation**:
  - **Root Cause:** `DownloadWallpaperImage()` used narrow multi-word Wallhaven queries, only read the first `"path":"..."` result on page 1, used `new Random()` per call, and had no history tracking—causing 4–5 images (e.g., in Cars/Trucks) to loop repeatedly.
  - **Fix:** Added persistent `wallpaper_history.txt` in `Config.AppDataDir` storing up to **350** seen URLs per category (and 1,200 globally). Updated `DownloadWallpaperImage()` to rotate strictly round-robin through selected categories (`GetNextCategory()`), use expanded per-category query pools (`GetQueriesForCategory`), parse all 24 Wallhaven results per page, paginate across `last_page` when candidates are exhausted, and filter out all previously seen URLs across Tiers 1–3 using a single thread-safe `_rng`.
- **v068 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v068_Setup.exe` (915,456 bytes, SHA-256: `d5e62a41d8585f3b9be9659ed3315732c6d716939002fca969605449eb188ae8`).
  - Delivered via `mega-put` (via `de222`) to `/MEGA/DOCS/desktop/GIN-Desktop_v068_Setup.exe` and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v068_Setup.exe` (purged `v066`).
  - Mirrored to `Windows_scripts/GIN-Desktop/` and `Windows_Public/GIN-Desktop/`.

## Update: v067 (2026-12-12)
- **Weather HUD Single-Line Auto-Fit & GDI+ Emoji Normalization**:
  - **Root Cause 1 (Tofu `[]` Boxes in Weather Badge):** Both `wttr.in` (`%c`) and `Open-Meteo` (`GetWeatherIcon` codes `<= 67` and `<= 82`) returned supplementary-plane emojis (`🌧` `U+1F327`, `🌦` `U+1F326`, `🌨` `U+1F328`, `🌩` `U+1F329`, `🌫` `U+1F32B`, etc.). Windows GDI+ `Graphics.DrawString` with `Segoe UI` fails to font-link SMP surrogate pairs and renders `[]`.
  - **Fix 1:** Updated `WeatherService.SanitizeWeatherString` to map all SMP weather emojis (`🌧`, `🌦`, `🌨`, `🌩`, `🌤`, `🌥`, `🌫`, `🌬`, `💨`, `💧`, `🌙`, `⛈`, `☃`, `⛄`) to reliable GDI+ BMP weather symbols (`☀`, `⛅`, `☁`, `☔`, `❄`, `⚡`, `☾`) and strip any remaining surrogate characters (`char.IsSurrogate`). Updated `GetWeatherIcon` to return `\u2614` (`☔`) instead of SMP rain emojis.
  - **Root Cause 2 (Weather Text Wrapping & Overflow):** Fixed font formula `Math.Max(9.0f, cardW * 0.042f)` with `FontStyle.Bold` was too large for long localized strings (e.g., `Краснодар: ☔ +0°C (Слабый дождь, гололёд)`), causing 2-line wrapping inside the `32 * scale` px badge and clipping at the bottom edge.
  - **Fix 2:** Reduced base font size to `Math.Max(7.5f, Math.Min(11.5f, cardW * 0.032f))` (`FontStyle.Regular`) and added a `MeasureString` auto-shrink loop (down to `6.5f`) with `StringFormatFlags.NoWrap` and `StringTrimming.EllipsisCharacter` so weather text always fits cleanly on a single centered line.
- **v067 Release Build & Cloud Delivery**:
  - Compiled `GIN-Desktop_v067_Setup.exe` (903,168 bytes, SHA-256: `61e2b30aa69e45605bcb0f8c95fbf9772063cbd643eb65074fe065717ab01e58`).
  - Delivered via `mega-put` to `/MEGA/DOCS/desktop/GIN-Desktop_v067_Setup.exe` (purged `v066`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v067_Setup.exe` (purged `v065`).
  - Mirrored to `GIN-Desktop/` and `projects/GIN-Wallpaper/`.

## Update: v062 (2026-11-30)
- **Enchanting Hypnotic Wheel (HypnoHUD) & Synchronized Tray Icon Animation**:
  - **Task Context:** Vladimir requested: "When I double-click the bottom-right tray icon with the left mouse button, and the desktop wallpaper and calendar change with sound, while the image is downloading and the desktop is updating, there needs to be something animated down where the icon is—like some spinning magic wheel that, you know, mesmerizes you like when they do hypnosis."
  - **Floating Overlay HypnoHUD (`HypnoWheelForm`) Implementation**:
    - Created a dedicated transparent, non-focus-stealing window (`HypnoWheelForm`, 110x110 px) positioned in the bottom-right corner of the desktop directly above the Windows notification area (system tray) (`Screen.PrimaryScreen.WorkingArea`).
    - Applied `WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE | WS_EX_TRANSPARENT | WS_EX_TOPMOST` flags — the window is completely click-through for mouse events, never steals system focus, and never interrupts user work in other applications.
    - Implemented a smooth optical illusion of a hypnotic wheel (Hypnotic Vortex): 8 curved spiral blades with a mathematical twist degree `twist = 1.95 * (r/R)^1.25`, rotating at 50 FPS. While spinning, the spiral creates a mesmerizing optical effect drawing the gaze into an infinite center.
    - Design: translucent dark glass backdrop (`Color.FromArgb(205, 15, 23, 42)`), shimmering neon blades with a gradient from electric cyan to mystic violet (`#38BDF8` ➔ `#A855F7`), a rhythmically pulsating central crystal (`sin(phase)`), and an outer glowing magic ring with 12 orbiting starlight pearls.
    - Smooth fade-in when wallpaper download starts and graceful fade-out upon completion.
  - **Synchronized Hypnotic Spiral in Tray Icon**:
    - Instead of the previous dim pulsing dot, the tray icon now transforms into an active spinning 32x32 hypnotic vortex with a glowing core (~28 FPS) during wallpaper downloads.
    - Implemented strict handle disposal control via `NativeMethods.DestroyIcon(_lastTrayHIcon)` on every timer tick, completely eliminating GDI/User handle leaks in Windows.
  - **Instant Sound Feedback on Double-Click**:
    - Double-clicking the tray icon with the left mouse button now immediately plays a pleasant system confirmation sound (`SystemSounds.Asterisk.Play()`), followed by wallpaper download, hypnotic wheel rotation, and calendar update.
    - Switched the call to `TriggerNextWallpaperAsync(true)` with guaranteed reset of `_suppressFirstChime = false`, ensuring the soft bell chime (`GentleSound.PlayWallpaperChime()`) reliably plays when the wallpaper is applied.
- **v062 Release Build & Cloud Delivery**:
  - Compiled installer `GIN-Desktop_v062_Setup.exe` (893,440 bytes, SHA-256: `bc019dfa35dafcbcf6410fef79c8dc916fc8479afcc9770973569289ed160418`).
  - Delivered via `mega-put` to `D:\MEGA\DOCS\desktop\` (strictly 1 active version: v062; previous v061 removed).
  - Delivered to Flash: `D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics\` (strictly 2 versions: v061 and v062; obsolete v060 removed).
  - Synchronized repository mirrors in `GIN-Desktop` and `projects/GIN-Wallpaper`.

## Update: v061 (2026-11-29)
- **Eliminating White Squares Instead of Icons for Local Shortcuts (.lnk)**:
  - Root cause identified: in `ResolveLnk`, environment variables (e.g., `%SystemRoot%\System32\shell32.dll`) were not expanded, causing `File.Exists` to return `false`. Additionally, in `v060`, due to the defensive `SHGFI_USEFILEATTRIBUTES` flag for `.lnk` without directly querying the local file, Windows Shell returned the standard white blank `.lnk` extension placeholder.
  - Implemented environment variable expansion (`Environment.ExpandEnvironmentVariables`) and automatic lookup of system DLLs in `Environment.SystemDirectory`.
  - Added support for negative resource IDs in `ExtractIconEx` (`Math.Abs(customIconIndex)`).
  - In step 4 of `GetIconImage`, added a direct `SHGetFileInfo(path)` call for existing local shortcut files: Windows Shell immediately extracts the authentic system icon (red power-off button, restart, logoff, etc.) directly from the shortcut file.
- **Symmetrical Margins & Eliminating Vertical Dock Overflow (Dock Margin & Height Fitting)**:
  - Root cause identified: when the dock was positioned vertically (Right/Left), button height was calculated with a hardcoded `+ 20px` padding (`zoomedIconSz + 20`), and the gap between buttons was hardcoded to `+ 4px`. As a result, changing the `DockPadding` setting ("Tight 2px", "Compact 4px") only altered the horizontal shelf width while vertical height remained bloated (~52px per item), causing 22 items to stretch to 1144px and overflow the screen height.
  - Switched vertical dock button height to compact calculation: `btn.Height = iconSz + pad * 2` (for a 24px icon and Tight 2px padding, height is only 28px instead of 52px).
  - Made inter-item gap dynamic: `gap = Math.Max(1, pad / 2)` (1px for Tight, 2px for Compact).
  - Top and bottom `_itemsPanel` margins scale proportionally: `Math.Max(2, pad)`.
  - Buttons are horizontally centered inside `_itemsPanel` (`centerX = (_itemsPanel.Width - c.Width) / 2`).
  - Result: 22 items occupy only ~640px in height (instead of 1144px) and fit comfortably on any monitor with ample headroom.
- **v061 Release Build & Cloud Delivery**:
  - Compiled installer `GIN-Desktop_v061_Setup.exe` (882,176 bytes).
  - Delivered via `mega-put` to `D:\MEGA\DOCS\desktop\` (1 active version: v061).
  - Backup to Flash: `D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics\` (2 versions: v060 and v061).
  - Mirrored to `GIN-Desktop` and `projects/GIN-Wallpaper` repositories.

## Update: v060 (2026-11-29)
- **Eliminating Severe 20–40 Second Dock Hang on Folder Hover (Instant Folder Hover)**:
  - Root cause identified: hovering over a folder triggered a synchronous deep recursive traversal of all subfolders (`PopulateFolderMenu`), and for every `.lnk` shortcut in the folder, `SHGetFileInfo(path)` was called without `SHGFI_USEFILEATTRIBUTES`. When a broken or network shortcut was present, Windows Shell initiated network path resolution with a system timeout of up to 30 seconds PER broken shortcut, completely freezing the UI thread for 20–40 seconds.
  - Implemented lazy loading of subfolders: opening a top-level folder menu scans only the current directory, while submenus are created with a placeholder and populated on the fly during the `DropDownOpening` event.
  - Added `IsSafeLocalPath` check: network paths (`\\...`) and disconnected drives do not block the synchronous UI thread.
  - Implemented instant `SHGFI_USEFILEATTRIBUTES` for broken shortcuts and missing targets: Windows returns a clean standard icon in 0.0001 ms without attempting disk or network scans.
  - Eliminated hang in `ResolveLnkTarget`: removed the slow secondary `Shell.Application` call.
- **Folder Shortcuts (.lnk) Open as Regular Shortcuts in a Separate Explorer Window**:
  - Updated folder detection logic in `DockItem.FromPath`: `IsFolder = true` is assigned exclusively to ACTUAL physical folders on disk.
  - Shortcuts (`.lnk`) pointing to folders now remain regular shortcuts (`IsFolder = false`): they do not open a dock dropdown menu on hover, and clicking them opens the folder in a separate Windows Explorer window (`Process.Start`).
- **Fixed "Show Item Labels" Checkbox Overlap with Skin Buttons in Settings**:
  - Located and removed the duplicate `_chkShowLabels` checkbox at coordinates `Point(25, 350)` on the "Dock Bar" tab, which visually overlapped the 4th row of visual skin buttons (`RocketDock 3D` and `Emerald Jade`).
  - Placed the checkbox neatly in the RocketDock effects section at coordinates `Point(25, 494)`.
- **Added Manual Sort & Drag-and-Drop Reordering**:
  - Added `SortManual` ("Manual order (move up/down)") sorting mode to the `_cmbSort` dropdown.
  - Implemented interactive Drag & Drop directly on the dock bar: holding a left mouse click on an icon and dragging more than 6 pixels dynamically swaps icons on the fly. On mouse release, the order is automatically saved to `CustomItemOrder` in `config.json`, and the mode switches to Manual.
  - Added an "📋 Icon Order..." (`BtnConfigureOrder`) button next to the sort dropdown, opening the `ReorderDialog` modal with an item list, "▲ Up", "▼ Down", and "✔ Apply" buttons.
- **v060 Release Build & Publication**:
  - Compiled installer `GIN-Desktop_v060_Setup.exe` (881,152 bytes) with Win32 PE metadata (`VladiMIR+AI`, `0.60.0.0`).
  - Uploaded via `mega-put` to `D:\MEGA\DOCS\desktop\` (strictly 1 active version) and `D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics\` (strictly 2 versions: v059 and v060).
  - Mirrored to `projects/GIN-Wallpaper` and `GIN-Desktop/` repositories.

## Update: v059 (2026-11-29)
- **Always-Show Dock / Auto-Hide Mode (`Always Show Dock` & Context Menu Toggle)**:
  - Added the "📌 Always show panel (disable auto-hide)" (`DockAlwaysVisible`) checkbox to `SettingsForm` (Dock Bar tab).
  - Added an interactive "📌 Always show" menu item with a dynamic checkmark to the dock right-click background context menu. Clicking it toggles the mode immediately without opening Settings.
  - Added a visibility lock in `WatchdogTimer_Tick`: when enabled, the dock stays visible on screen even when the mouse leaves.
- **Padding Settings & Compact Geometry for 32px Icons (Dock Margin & Padding)**:
  - Fixed the issue of oversized empty margins along the edges when 32px icon size is selected.
  - Added `DockPadding` setting with 4 modes: "Tight 2px", "Compact 4px", "Standard 8px", "Spacious 12px".
  - Shelf height and width are now dynamically calculated proportionally to icon size and padding: height was reduced from 69px to a compact ~48px (with 32px icons), creating a neat, snug bar matching RocketDock/macOS Dock.
- **3x Expansion of Visual Skins (18 RocketDock Styles Instead of 6)**:
  - Built the `DockStyleDefinition` architecture with 18 signature visual styles:
    1. `AeroGlass` (Glossy Smoky Glass RocketDock Vista)
    2. `MacFrosted` (Frosted Acrylic macOS Big Sur)
    3. `DarkStealth` (Deep Carbon Matte Obsidian)
    4. `CrystalClear` (Floating Crystal Dock)
    5. `ClassicMetal` (3D Brushed Metal Bevel Shelf)
    6. `NeonCyber` (Cyberpunk with Neon Glow)
    7. `DaylightSky` (Soft Pastel Sky Blue)
    8. `SoftMint` (Spring Mint Pastel)
    9. `LavenderMist` (Lavender Mist)
    10. `RocketBevel` (Original RocketDock 3D Embossed Shelf)
    11. `GlossyWhite` (Pearl White)
    12. `GoldenAmber` (Warm Honey-Amber Gloss)
    13. `EmeraldJade` (Emerald Jade with Gold Trim)
    14. `RoyalSapphire` (Royal Velvet Sapphire)
    15. `RubyCrimson` (Ruby Velvet)
    16. `TitaniumDark` (Gunmetal Graphite Titanium)
    17. `NordicAurora` (Northern Lights Indigo-Teal)
    18. `CyberViolet` (Neon Violet Cyber)
  - `DrawShelfBackground` rendering engine: both the `DockBarForm` shelf and `DockButton` controls are painted with a unified matching gradient featuring a top lens highlight, 3D bevel, and stylized hover capsule pills, completely eliminating the "flat gray/black boxes" effect.
- **Soft Pastel Daytime Color Scheme (Daylight Light Mode)**:
  - Redesigned the `DaylightLight` theme in `ThemeManager`: replaced dark brown-orange tones with a soft pastel sky-blue palette (Soft Sky Blue `#388ed4` / `#4096e0`), gentle graphite text, and light aquamarine borders that do not strain the eyes during daytime use.
- **Eliminating Icon Static Noise & Filtering GIN-Dock Self-Launch**:
  - Root cause of shortcut icon noise: in `ShellHelper`, `Icon.ToBitmap()` invoked a buggy GDI+ `GdipCreateBitmapFromHICON` call that filled pixels with random RAM garbage (multicolored static noise) when premultiplied alpha was absent. Implemented `CleanIconToBitmap` using `DrawIconEx` onto a clean 32bpp ARGB canvas.
  - Added automatic self-launch filtering in `LoadItems`: shortcuts targeting `GIN-Desktop`, `GIN-Dock`, `GIN-Dock-Wallpaper`, or the current executable are excluded from the dock.
- **Compilation & MEGA Cloud Delivery (Rule 15)**:
  - Compiled `Uninstall.exe` (49,152 bytes), `GIN-Desktop.exe` (213,504 bytes), and unified installer `GIN-Desktop_v059_Setup.exe` (860,672 bytes, SHA-256: `202b8984f41af30ad2b41ea0a9eb205728a9c7772fc2f9e198aa85f525bea04c`).
  - Delivered to Vladimir's Desktop: `/MEGA/DOCS/desktop/GIN-Desktop_v059_Setup.exe` (purged v058, strictly 1 active version).
  - Delivered to Flash Drive: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v059_Setup.exe` (purged v057, retained v058 and v059).
  - Synchronized mirrors in `projects/GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v058 (2026-11-28)
- **Eliminating Visual Interference, Noise & Artifacts on Dock Icons (Zero Noise / Ghosting Fix)**:
  - **Root Cause Analysis**: In the `DockButton` control, double-buffering styles `ControlStyles.AllPaintingInWmPaint | ControlStyles.OptimizedDoubleBuffer | ControlStyles.UserPaint` were enabled while `this.BackColor` was set to `Color.Transparent`. Because `base.OnPaint` was skipped and the background was not painted in `OnPaint` for unfocused shortcuts (`_isHovered == false && _isFolder == false`), the GDI buffer remained uninitialized. This caused random VRAM/RAM noise (multicolored static noise, "confetti") around icons and transparent bleed-through of elements from windows lying beneath the dock (e.g., the "Apply" button from the GIN-Desktop Settings window).
  - **Solid Opaque Buffer Implementation (`DockButton.OnPaint`)**:
    - Assigned `ControlStyles.Opaque, true` to `DockButton`.
    - At the start of `OnPaint`, the entire client area of the button is reliably filled with the 100% opaque background of the selected dock shelf style (`GetShelfBackgroundColor`).
    - Hover capsule pills (`Hover Pill`) now blend smoothly and seamlessly with the solid shelf background without halos or graininess.
  - **Background Alignment (`DockBarForm` & `_itemsPanel`)**:
    - In the constructor and during UI rebuild (`BuildDockUI`), the `DockBarForm` form and `_itemsPanel` container explicitly receive the unified opaque background color of the selected visual skin.
    - In `DockBarForm.OnPaint`, shelf filling uses the clean style color while preserving signature top reflection highlights and borders.
  - **Resilient Fallback Icon Rendering (`ShellHelper.GetIconImage`)**:
    - Replaced the crude brown square fill (`Color.FromArgb(140, 95, 45)`) with an antialiased rounded frosted application placeholder with an outline for cases where a shortcut icon cannot be extracted.
- **Compilation & MEGA Cloud Delivery (Rule 15)**:
  - Compiled `Uninstall.exe` (49,152 bytes), `GIN-Desktop.exe` (201,728 bytes), and unified installer `GIN-Desktop_v058_Setup.exe` (828,928 bytes, SHA-256: `7dbe19f038aca624160c5adef1b0b9922485f3897d8331c1605773439141ef81`).
  - Delivered to Vladimir's Desktop: `/MEGA/DOCS/desktop/GIN-Desktop_v058_Setup.exe` (purged v057, strictly 1 active version).
  - Delivered to Flash Drive: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v058_Setup.exe` (purged v056, retained v057 and v058).
  - Synchronized mirrors in `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v057 (2026-11-28)
- **Configurable Dock Screen Placement (Top, Left, Right)**:
  - Restored and enhanced interactive Dock Placement buttons on the Dock tab: "Top" (`Top`), "Left" (`Left`), "Right" (`Right`).
  - Active position button is highlighted with the current theme accent color.
  - Seamless orientation switching: Horizontal bar when placed at the Top; sleek vertical bar when placed on the Left or Right edge of the screen.
- **Directional Folder Popup Menus (`OpenFolderDropDown`)**:
  - Top position: Folder stack menus expand downwards directly onto the desktop.
  - Left position: Folder stack menus expand cleanly to the right into the monitor viewport.
  - Right position: Folder stack menus expand cleanly to the left into the monitor viewport.
- **Position-Aware Edge Activation & Flicker Prevention (`WatchdogTimer_Tick`)**:
  - Dynamically activates when the cursor reaches the respective screen edge or corner:
    - Top: Top-left hot corner and upper screen edge.
    - Left: Left screen edge and top-left hot corner.
    - Right: Right screen edge and top-right hot corner.
  - `keepVisible` detection adapts to the active edge, completely preventing any show/hide blinking.
- **Dual-Target Delivery & Version Rotation**:
  - Compiled and packaged `GIN-Desktop_v057_Setup.exe` (826,368 bytes, SHA-256: `5dbe6f39d9519381cc255d8deccfe994fb3524a5606c52b5ec63754baa6c2f01`).
  - Deployed to Vladimir's Desktop via MEGA: `/MEGA/DOCS/desktop/GIN-Desktop_v057_Setup.exe` (purged `v056`, strictly 1 active latest version).
  - Deployed to Flash Drive via MEGA: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v057_Setup.exe` (purged `v055`, strictly 2 versions: `v056` and `v057`).
  - Mirrored release artifacts to `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v056 (2026-11-28)
- **Native Windows Shell Context Menu on Right-Click**:
  - Implemented `ShellMenuHelper` with native Windows Shell COM interfaces (`IContextMenu`, `IContextMenu2`, `IContextMenu3`, `IShellFolder`) and `TrackPopupMenuEx`.
  - Right-clicking any dock icon (folder or shortcut) immediately invokes the standard Windows Explorer shell menu (Properties, Rename, Send to, Run as administrator, Open file location, Cut/Copy, Delete).
  - Submenu message pump: Custom `NativeWindow` hooks handle `WM_INITMENUPOPUP`, `WM_DRAWITEM`, `WM_MEASUREITEM`, and `WM_MENUCHAR` to support cascading submenus (Send to, Open with, etc.).
  - Watchdog guard: `_isShellMenuOpen` lock prevents the dock bar from auto-hiding while the user is interacting with the Windows context menu.
  - Dock background right-click remains assigned to `ShowMainMenu` for instant access to GIN-Desktop Settings, Reload, and Exit.
- **Dual-Target Delivery & Version Rotation**:
  - Compiled and packaged `GIN-Desktop_v056_Setup.exe` (819,712 bytes, SHA-256: `e1c389a6cd5fefe859feb9ce217cb1da5653cec9b8da6c9b09a39336585ba21c`).
  - Deployed to Vladimir's Desktop via MEGA: `/MEGA/DOCS/desktop/GIN-Desktop_v056_Setup.exe` (purged `v055`, strictly 1 active latest version).
  - Deployed to Flash Drive via MEGA: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v056_Setup.exe` (purged `v054`, strictly 2 versions: `v055` and `v056`).
  - Mirrored release artifacts to `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v055 (2026-11-28)
- **6 Signature Dock Visual Styles (RocketDock Parity Skins)**:
  - Added support for 6 visual dock shelf skins selectable directly in Settings -> Dock Bar (`TabDock`):
    1. **Aero Glass**: Translucent smoky glass shelf (`Color.FromArgb(220, 18, 20, 26)`) with crisp 1.5px top white reflection line and subtle 3D border.
    2. **macOS Frosted**: Translucent frosted light glass shelf (`Color.FromArgb(220, 238, 242, 248)`) with high-contrast text and glossy top reflection line.
    3. **Dark Stealth**: Deep OLED matte black shelf (`Color.FromArgb(245, 12, 13, 16)`) with subtle graphite border and minimalist styling.
    4. **Crystal Clear**: Ultra-transparent floating dock shelf (`Color.FromArgb(50, 10, 12, 18)`) for pure floating icon aesthetics.
    5. **Classic Metal**: Classic RocketDock 3D brushed metallic shelf with vertical linear gradient, top bevel highlight, and bottom shadow.
    6. **Neon Cyber**: Deep night violet shelf (`Color.FromArgb(235, 14, 10, 26)`) with neon cyan top line and magenta accent border.
- **RocketDock Hover Magnification & Smooth Icon Zoom (`DockButton`)**:
  - Implemented high-performance double-buffered `DockButton : Button` control replacing standard WinForms buttons.
  - Smooth dynamic icon magnification on hover: Icons expand seamlessly to 1.2x, 1.35x (default), or 1.5x with a 15ms animation timer interpolating scales across 4-5 frames.
  - High-Quality Bicubic rendering (`InterpolationMode.HighQualityBicubic` and `PixelOffsetMode.HighQuality`) ensures razor-sharp icons at all magnification levels.
  - Style-aware hover capsule pills: Each style features custom rounded hover indicators (frosted white capsule for macOS, glass glow for Aero, dark slate pill for Stealth, embossed 3D bevel for Classic Metal, neon cyan glow for Cyberpunk).
  - Clean state reset on dock hide: When the dock auto-hides or loses focus, all icon zoom scales reset cleanly to 1.0x.
- **Settings Form Enhancements (`SettingsForm`)**:
  - Added visual Dock Style selector card buttons on the Dock tab.
  - Added toggleable checkbox: "Magnify icons on hover (RocketDock effect)" (`EnableDockZoom`).
  - Added 3 zoom factor buttons: 1.2x, 1.35x, 1.5x (`DockZoomFactor`).
  - Full dynamic localization across English, Russian, and Czech.
- **Dual-Target Delivery & Version Rotation**:
  - Compiled and packaged `GIN-Desktop_v055_Setup.exe` (807,424 bytes, SHA-256: `a45b868ad0c5e70797c55cb3dfc83f37366752078f91cb722c9cc186be0cd38a`).
  - Deployed to Vladimir's Desktop via MEGA: `/MEGA/DOCS/desktop/GIN-Desktop_v055_Setup.exe` (purged `v054`, strictly 1 active latest version).
  - Deployed to Flash Drive via MEGA: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v055_Setup.exe` (purged `v053`, strictly 2 versions: `v054` and `v055`).
  - Mirrored release artifacts to `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v054 (2026-11-28)
- **Removed Left Dock Brand Button**:
  - Removed `_brandBtn` from `DockBarForm`, eliminating the redundant left icon button.
  - The dock bar now floats strictly with shortcuts and folders on the dark glass shelf, symmetrically centered with 12px margins.
  - Added right-click context menu handlers on `DockBarForm` and `_itemsPanel` (`ShowMainMenu`), providing instant menu access anywhere on the dock.
- **Removed Brand Button Icon Selector in Settings**:
  - Cleaned up `SettingsForm` (Dock tab): removed `_lblBrandIconTitle` and the 20 emoji buttons, as well as `UpdateBrandIconStyles`.
- **Eliminated Windows Shortcut Arrow Badge from Icons**:
  - Diagnosed that `SHGetFileInfo` on `.lnk` files caused the Windows Shell to overlay the shortcut arrow in the bottom-left corner.
  - Implemented multi-tier clean icon extraction in `ShellHelper`: resolved shortcut targets and custom icon locations via `WScript.Shell`/`Shell.Application`, extracting pristine PE icons directly via `Icon.ExtractAssociatedIcon(targetPath)` and `ExtractIconEx`.
  - Result: 100% clean, crisp icons with zero shortcut overlay arrows.
- **Dual-Target Delivery & Version Rotation**:
  - Compiled and packaged `GIN-Desktop_v054_Setup.exe` (778,752 bytes, SHA-256: `0a237474e46610c687b43a64a29daf7119a3b2c79eabecc82e4990f243832028`).
  - Deployed to Vladimir's Desktop via MEGA: `/MEGA/DOCS/desktop/GIN-Desktop_v054_Setup.exe` (purged `v053`, strictly 1 latest version).
  - Deployed to Flash Drive via MEGA: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v054_Setup.exe` (purged `v052`, strictly 2 versions: `v053` and `v054`).
  - Mirrored release artifacts to `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v053 (2026-11-28)
- **Eliminated Dock Blinking & Show-Hide Loop (`WatchdogTimer_Tick`)**:
  - Diagnosed root cause: In v052, horizontal centering (`screen.Bounds.Left + (screen.Bounds.Width - width) / 2`) decoupled the dock's position from the top-left hot corner. When activated from the corner, subsequent 50ms watchdog ticks found the cursor outside `this.Bounds`, initiating an auto-hide countdown and restarting an infinite Show-Hide cycle.
  - Implemented persistent visibility lock: `bool keepVisible = overDock || overDropDown || inHotCorner;` resetting `_outOfBoundsTicks = 0` whenever the cursor is inside the hot corner or top activation strip, completely preventing flicker.
  - Expanded top activation strip across the entire top edge of the centered dock shelf.
- **Toggleable Icon-Only RocketDock Mode (`ShowItemLabels`)**:
  - Added boolean property `ShowItemLabels` to `DockConfig` with JSON serialization.
  - Added `ShowItemLabels` checkbox to `SettingsForm` (Dock Tab) with localized labels (`ShowItemLabels` in EN, RU, CS).
  - When disabled, folder and shortcut button titles are hidden (`Text = ""`), rendering compact square floating icons (like classic RocketDock) with tooltip popups on mouse hover.
- **Dual-Target Delivery & Version Rotation**:
  - Compiled `GIN-Desktop.exe` (181,760 bytes), `Uninstall.exe` (49,152 bytes), and packaged `GIN-Desktop_v053_Setup.exe` (775,680 bytes, SHA-256: `240f1ac5b5bf6087194735ba8ba605a17ca75007f6d0149bec15ff3a174340f7`).
  - Deployed to Vladimir's Desktop via MEGA: `/MEGA/DOCS/desktop/GIN-Desktop_v053_Setup.exe` (purged `v052`, strictly 1 latest version).
  - Deployed to Flash Drive via MEGA: `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v053_Setup.exe` (purged `v051`, strictly 2 versions: `v052` and `v053`).
  - Mirrored release artifacts to `GIN-Wallpaper` and `Windows_scripts/GIN-Desktop`.

## Update: v052 (2026-11-28)
- **RocketDock Visual Parity & Downward Folder Dropdown Stack**:
  - Centered top dock bar geometry across all multi-monitor configurations.
  - Implemented Win32 `CreateRoundRectRgn` capsule rounded corners (20px radius).
  - Custom GDI+ `OnPaint` drawing translucent dark glass shelf (`Color.FromArgb(220, 18, 20, 26)`) with subtle 1.2px top white light reflection.
  - Pure floating transparent icon buttons with hover zoom.
  - Downward dropdown stack menus for folder shortcuts using custom `ModernDarkMenuRenderer`.
- **Windows .NET 4.0 Native Compilation**:
  - Replaced C# 7 syntax (`is Type var`, `out var`) with C# 5 syntax for 100% native compilation via Windows `csc.exe`.
- **Dual Target Deployment**:
  - Compiled and packaged `GIN-Desktop_v052_Setup.exe`.
  - Deployed to `D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics\GIN-Desktop_v052_Setup.exe`.
  - Deployed to `D:\MEGA\DOCS\desktop\GIN-Desktop_v052_Setup.exe`.
  - Purged obsolete `v050`, retaining strictly `v051` and `v052`.

## Update: v051 (2026-11-21)
- **Full Multi-Language Dynamic Localization & Weather HUD UI Fix**:
  - Fixed dynamic translation switching across all UI controls including Weather HUD (`Weather:`, `Enable Weather`, `City:`), Hardware Monitor, and SettingsForm title bar.
  - Promoted local variables to form fields in `SettingsForm` for full dynamic reactivity in `ApplyLocalization()`.
  - Added missing dictionary keys (`Weather`, `EnableWeather`, `WeatherCity`, `Hardware`, `Enable`, `SoundOn`, `SoundOff`, `EmptyFolder`, `OpenInExplorer`) to EN, RU, CS dictionaries.
  - Resolved UI control overlap between the weather toggle checkbox and the source selection dropdown.
  - Compiled and packaged `GIN-Desktop_v051_Setup.exe`, automatically synced to Vladimir's Desktop via MEGA.

## Update: v050 (2026-11-21)
- **Critical Windows .NET Framework Installer Launch Fix**:
  - Diagnosed and resolved the root cause of `GIN-Desktop_vXXX_Setup.exe` failing to launch or install silently on clean Windows workstations (`KK-02`, laptops):
  - In Mono's C# compiler (`mcs`), calling `arg.Substring(8).Trim('\"')` and `BaseDirectory.TrimEnd('\\')` with single character arguments generated IL `callvirt instance string [mscorlib]System.String::Trim(char)` and `TrimEnd(char)`.
  - While single `char` overloads exist in .NET Core / .NET Standard 2.1 / Mono, Windows .NET Framework 4.0/4.5/4.8 only supports `Trim(params char[])` and `TrimEnd(params char[])`. On Windows, the CLR threw `System.MissingMethodException: Method not found: 'System.String System.String.Trim(Char)'` during JIT compilation of `Program.Main`, silently aborting execution before any window could open.
  - Replaced all calls with explicit character array overloads: `Trim(new char[] { '\"', ' ' })` and `TrimEnd(new char[] { '\\', '/' })`.
  - Verified with `ikdasm` that the generated binary strictly targets `System.String::Trim(char[])`.
  - Verified live turnkey execution on Windows workstation (`VladiMIR-E14`), confirming clean installation and process startup.
- **Assembly Manifest Purification**:
  - Removed obsolete `[assembly: AssemblyCulture("")]` attribute from executables, conforming strictly to ECMA-335 / .NET standards.
- **Compiled and Packaged v050**:
  - Compiled binaries `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v050_Setup.exe`.
  - Deployed `GIN-Desktop_v050_Setup.exe` to Vladimir's Desktop in MEGA (`/MEGA/DOCS/desktop/`), retaining strictly one installer version.

## Update: v049 (2026-11-21)
- **Single Clean Start Menu Shortcut**:
  - Configured `installer_setup.cs` to create strictly ONE direct shortcut `GIN Desktop.lnk` in the Windows Start Menu Programs root (`Environment.SpecialFolder.Programs`).
  - Completely eliminated the subfolder `Programs\GIN Desktop\` and removed the redundant `Uninstall GIN Desktop.lnk` from Start Menu.
  - Automatically cleans up any legacy Start Menu folders (`GIN Desktop` and `GIN Dock Wallpaper`) during install and update.
- **Direct Program Folder Quick Access**:
  - Added `📁 Open Program Folder` (with localized Russian/Czech equivalents) directly into both the Tray context menu and Dock brand menu for 1-click access to the application directory and `Uninstall.exe`.
- **Uninstaller Start Menu Cleanup**:
  - Updated `Uninstall.cs` to cleanly purge the single `GIN Desktop.lnk` shortcut from `Programs` root and common programs.
- **Compiled and Packaged v049**:
  - Compiled binaries `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v049_Setup.exe`.
  - Deployed `GIN-Desktop_v049_Setup.exe` to Vladimir's Desktop in MEGA (`/MEGA/DOCS/desktop/`), retaining strictly one installer version.

## Update: v048 (2026-11-21)
- **Restoration of GIN-Wallpaper Celestial Shimmer Chime**:
  - Re-introduced the signature celestial shimmer chime (F#4, A#4, C#5, F5 notes with 40ms attack and warm exponential decay) from `GIN-Wallpaper`.
  - Added chime playback on every wallpaper transition in `WallpaperEngine.TriggerNextWallpaperAsync()` when sound is enabled.
  - Startup suppression ensures that the initial wallpaper load on launch remains silent, playing on all subsequent wallpaper cycles.
- **Explicit Localized Sound Toggle Button in Settings Form**:
  - Upgraded the top header sound button to display explicit localized status: `🔊 Se zvukem` / `🔇 Bez zvuku` (CS), `🔊 Sound ON` / `🔇 Sound OFF` (EN), and localized Russian equivalents.
  - Toggling sound to ON immediately triggers the celestial chime as audible feedback.
- **Asynchronous Audio Stability**:
  - Resolved premature disposal bug in .NET `SoundPlayer` by utilizing `sp.PlaySync()` within background `ThreadPool` tasks.
  - Upgraded button click feedback to use pure-sine in-memory wave generation (`GentleSound.PlayNotice()`), eliminating reliance on external Windows system sound schemes.
- **Compiled and Packaged v048**:
  - Compiled binaries `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v048_Setup.exe`.
  - Deployed `GIN-Desktop_v048_Setup.exe` to Vladimir's Desktop in MEGA (`/MEGA/DOCS/desktop/`), retaining strictly one installer version.

## Update: v047 (2026-11-21)
- **Hardware Monitor Under Weather Badge**:
  - Moved hardware metrics rendering from Dock Bar to desktop wallpaper HUD, directly underneath the Weather badge.
  - Implemented `RefreshActiveWallpaperHUD()` to re-render HUD instantly (~50ms) on settings changes using `_lastDownloadedPath` without redownloading wallpaper.
  - Added 30-second background timer in `WallpaperEngine` to keep live hardware metrics refreshed continuously.
- **Top-Left Dock Bar Hot-Corner Activation Overhaul**:
  - Expanded hot-corner detection threshold for high-DPI screens and top edge zones (`Math.Max(80, HotCornerWidth * 4)` and `Math.Max(40, HotCornerHeight * 2)` or `cursor.Y <= bounds.Top + 3 && cursor.X <= bounds.Left + 200`).
  - Added relative coordinate offsets (`screen.Bounds.Left`, `screen.Bounds.Top`) to support multi-monitor setups properly.
  - Watchdog timer starts permanently in `DockBarForm` constructor so enabling Dock in Settings takes effect immediately without restart.
  - Enforced Topmost Z-order via `NativeMethods.SetWindowPos`.
- **Settings Form UI Spacing Polish**:
  - Moved Hardware Monitor settings to Wallpaper tab and fixed vertical overlap on Dock tab slider/labels.
- **Compiled and Packaged v047**:
  - Compiled binaries `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v047_Setup.exe`.
  - Deployed `GIN-Desktop_v047_Setup.exe` to Vladimir's Desktop in MEGA (`/MEGA/DOCS/desktop/`), retaining strictly one installer version.

## Update: v046 (2026-11-21)
- **City Display in Weather HUD**:
  - Enhanced `WeatherService.GetCurrentWeather()` to format weather with the localized city name prefix: `{resolvedCity}: {icon} {sign}{temp}°C · {desc}`.
  - Implemented multilingual city name lookup for Open-Meteo (`language=ru/cs/en`) converting English/search city names into native localized equivalents (`Praha` / `Prague` and localized Russian equivalent).
  - Added clean location parsing for `wttr.in` (`%l:` format) with automated stripping of extraneous region and country codes after commas.
  - Provided graceful localized offline fallback strings with city names.
- **Settings Form UI Ergonomics**:
  - Inserted explicit `📍 Město:` / `📍 City:` (and localized Russian equivalent) label directly preceding `txtWeatherCity` in the Wallpaper settings tab.
- **Compiled and Packaged v046**:
  - Compiled binaries `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v046_Setup.exe`.
  - Deployed `GIN-Desktop_v046_Setup.exe` to Vladimir's Desktop in MEGA (`/MEGA/DOCS/desktop/`), retaining strictly one installer version.

## Update: v045 (2026-11-21)
- **Silent Tray HUD Auto-Updater**:
  - Implemented `TrayNotificationHUD` borderless, non-activating form (`WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE | WS_EX_TOPMOST`) positioned near system tray.
  - Eliminated all modal MessageBox prompts for updates.
  - Configured 3-second auto-dismiss for up-to-date checks and 6-second auto-dismiss for version transition announcements.
- **Pure Mathematical Sine Audio Engine (GIN-Voice Audio Signature)**:
  - Added `GentleSound` synthesizing in-memory WAV buffers:
    - Soft notice blip: 350 Hz, 110ms, volume 0.14.
    - Gentle confirmation chime: 620 Hz, 90ms, volume 0.15.
- **Background Silent Update & Service Watchdog**:
  - Automatically downloads the update package in background.
  - Halts active service (`sc stop GIN-Desktop`) and kills running processes.
  - Launches setup in `/update` mode, replaces binaries, and restarts with `--updated`.
  - Displays post-update completion banner with gentle chime upon launch.
- **Clean Desktop Layout Preservation**:
  - Updated `installer_setup.cs` to check for `/update` flag: strictly skips recreating desktop shortcuts during automatic updates.
- **Single Versioned Setup on MEGA Desktop**:
  - Configured `sync_mega_desktop.sh` with `MAX_KEEP=1` for `GIN-Desktop`.
  - Automatically uploads `GIN-Desktop_v045_Setup.exe` to `/MEGA/DOCS/desktop/` and purges any older versions.
- **Compiled and Packaged v045**: Produced `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v045_Setup.exe`.

## Update: v044 (2026-11-21)
- **UI Height Calibration & Form Sizing**: Expanded SettingsForm ClientSize to `760x780` and TabControl to `736x680`.
- **Font Preview Grid Redesign**: Resized font preview buttons to `165x29` with `4px` vertical padding, `8.0f–9.0f` font sizing, centered text alignment, and zero border clipping for all 24 curated typefaces (specifically Gabriola, Impact, Sitka Banner, Palatino Linotype).
- **Single-Row Interval Controls**: Condensed Wallpaper Interval into a single horizontal row (`1 hr`, `3 hrs`, `6 hrs`, `12 hrs`, `24 hrs`) aligned symmetrically with Calendar scale buttons.
- **Sleek Dividers**: Inserted 5 theme-aware horizontal separator lines between categories, interval, calendar, font grid, actions, and weather HUD.
- **Weather HUD Margin Overhaul**: Positioned weather controls with 16px bottom breathing room.
- **Unicode Glyph Sanitation**: Purged Variation Selectors `\uFE0F`/`\uFE0E`/`\u200D` causing square tofu box glyphs in GDI+ DrawString; switched to universal weather symbols.
- **Multilingual Wallpaper & Weather Engine**:
  - Implemented `WeatherService.InvalidateCache()`.
  - Added language propagation to wttr.in (`&lang=`) and Open-Meteo description.
  - Localized Calendar month and weekday headers to active language (`ru-RU`, `cs-CZ`, `en-US`).
  - Added instant desktop wallpaper regeneration on language switch.
- **Compiled and Packaged v044**: Produced `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v044_Setup.exe`. Deployed to Vladimir Desktop in MEGA.

## Update: v043 (2026-11-20)
- **Rebranded Product to GIN Desktop**: Migrated project directory, solution names, binaries, shortcuts, and installers from `GIN-Dock-Wallpaper` to `GIN-Desktop`.
- **Top-Only Position & Top-Left Hot Corner**: Streamlined dock architecture to Top position with top-left corner hover activation (`cursor.X <= 15 && cursor.Y <= 15`), removing cluttered side dock modes.
- **Customizable Shortcuts Directory**: Defaulted `RootFolder` to `D:\UTIL\GIN-Desktop\` with interactive `[Browse...]` dialog and direct clipboard text editing.
- **Hardware Monitoring HUD**: Added lightweight native sampling for CPU %, RAM %, GPU %, and GPU Temp (°C) displayed on the right edge of the Dock Bar.
- **Weather HUD Integration**: Integrated `WeatherService` querying Open-Meteo and wttr.in, rendering a weather pill below the desktop Calendar HUD.
- **Midnight Wallpaper & Calendar Synchronization**: Added 25-second watchdog timer triggering wallpaper swap and calendar refresh at 00:03 daily.
- **Cache Management**: Implemented `CleanupCache()` enforcing 7-day expiration and 100 MB disk limit.
- **Portable Configuration Standard**: Read and write `config.json` directly in application folder, preventing registry pollution.
- **Security & Update Hardening**: SHA-256 checksum calculation and verification in auto-updater.
- **Compiled and Packaged v043**: Produced `GIN-Desktop.exe`, `Uninstall.exe`, and standalone installer `GIN-Desktop_v043_Setup.exe`.

# 📝 WORKLOG — GIN-Dock-Wallpaper Development

## Session: 2026-11-20
- **Requirement Analysis**: Analyzed request from Vladimir Bulantsev (@GinCz) to merge GIN-Dock and GIN-Wallpaper into a unified open-source utility `GIN-Dock-Wallpaper`.
- **Icon Engineering**: Designed multi-resolution Windows icon (`app.ico` and `icon_256.png`) featuring warm sand tones and modern ivory 'G' emblem.
- **Dock UI Enhancement**: Removed static left arrow icon next to the brand logo; implemented smooth mouse wheel scrolling for overflow handling.
- **Core Engine Development**:
  - Unified C# WinAPI / GDI+ architecture targeting .NET Framework 4.5+ (AnyCPU).
  - Built Wallhaven 4K wallpaper downloader and live calendar overlay HUD renderer.
  - Implemented 12 color themes and 12 multilingual localizations.
  - Added separate font size sliders for folders and shortcuts.
  - Added dock placement support (Top / Left).
  - Added sorting choices with alphabetical as default.
  - Added independent feature toggles for Dock and Wallpaper.
- **Installer & Uninstaller Construction**:
  - Built self-contained uninstaller `Uninstall.exe` and `uninstall.cmd`.
  - Built standalone installer `GIN-Dock-Wallpaper_v032_Setup.exe` with base64 payload embedding.
  - Built hybrid polyglot script installer `GIN-Dock-Wallpaper_Setup_v032.cmd`.
- **Public Repository Setup**: Created comprehensive documentation, build scripts (`build.cmd`, `build.sh`), and `version.json` in `Windows_scripts/GIN-Dock-Wallpaper`.

## Update: v033 (2026-11-20)
- Redesigned Settings dialog architecture with 4 dedicated tabs: Main, Wallpaper & Calendar, Dock Bar, and About.
- Integrated all 14 Wallpaper categories from legacy GIN-Wallpaper into dedicated checkboxes.
- Implemented vertical Font Accordion with 12 curated fonts and independent font size / family controls for folders and items.
- Added icon size configuration (16px to 64px) for the dock.
- Fixed language switching reactivity: real-time re-localization of all UI elements and context menu on dropdown change.
- Added Apply button to allow testing changes without closing settings.
- Uploaded v033 installers to MEGA Desktop and Flash drive; purged obsolete v002 files.

## Update: v034 (2026-11-20)
- Re-architected Auto-Update mechanism: eliminated browser redirect; implemented background download to `%TEMP%`, update confirmation prompt, installer execution, and silent app restart.
- Implemented double-click on system tray icon to immediately fetch a fresh 4K wallpaper and update the calendar HUD.
- Implemented master "All" checkbox logic across wallpaper categories with bi-directional synchronization.
- Wired "Apply" button to immediately trigger new wallpaper download, calendar HUD rendering, and dock update on click.
- Added "Off" dock placement state alongside "Top" and "Left".
- Formatted signature footer `VladiMIR+AI  |||  v034` with interactive link and auto-update trigger.
- Enforced strict Rule 15 and user rule: deleted unversioned files from MEGA Desktop; strictly retained only 2 latest versioned installers (`v033` and `v034`).

## Update: v042 (2026-11-20)
- **Resolved Wallpaper Generation & Startup Sync**: Fixed defect where wallpaper engine only ran after timer elapsed; added automatic startup trigger (`TriggerNextWallpaperAsync`) 800ms after launch so desktop refreshes immediately.
- **Configured TLS 1.2 / TLS 1.3 Security Protocols**: Set `ServicePointManager.SecurityProtocol` to guarantee HTTPS connectivity with Cloudflare-protected Wallhaven API, Unsplash, and Picsum endpoints.
- **Multi-Tier Resilient 4K Downloader**: Engineered 6-tier fallback pipeline (Wallhaven Search with random candidate selection -> Lorem Picsum UHD CDN -> Curated Unsplash 4K pool -> Local Cache -> Existing Windows wallpaper -> Dark Gradient) with custom `TimeoutWebClient` (8-10s timeout).
- **Screen-Calibrated Wallpaper & HUD Rendering**: Wallpapers are dynamically scaled and cropped to the primary display resolution before overlaying the Calendar HUD, preventing clipping or distortion from Windows Fill scaling.
- **Dual Alternating Desktop Slots**: Replaced static file path with alternating slots (`active_desktop_hud_A.jpg` and `active_desktop_hud_B.jpg`), preventing GDI+ file lock exceptions and forcing Windows to immediately repaint the desktop.
- **Automated Cache Purge**: Added cleanup logic to limit cached wallpapers and purge stale temporary files.
- **Legacy GIN-Wallpaper Cleaner**: Installer terminates legacy processes (`GIN-Wallpaper-Calend`, `GIN-Wallpaper`), removes obsolete autostart registry entries, and cleans old desktop shortcuts.
- **Standalone Installer Build**: Compiled standalone `GIN-Dock-Wallpaper_v042_Setup.exe` (700KB), updated mirrors, and synced to MEGA Desktop (retaining strictly v041 and v042).

## Update: v041 (2026-11-20)
- **Eliminated Tab Scrollbars**: Disabled `AutoScroll` across all tab pages to completely remove the vertical scrollbar.
- **Compacted Tab 2 Vertical Rhythm**: Reduced spacing across categories, intervals, calendar scale, and font selection grid; all controls end at `Y=508px`, fitting comfortably within the 530px TabPage client height.
- **Button Width Calibration**: Expanded `Save Current Wallpaper to Pictures` to 350px width at `Point(355, 480)`.
- **Standalone Installer Build**: Compiled standalone `GIN-Dock-Wallpaper_v041_Setup.exe` (666KB), updated mirrors, and synced to MEGA Desktop (retaining v040 and v041).

## Update: v040 (2026-11-20)
- **Settings Form Height Recalibration**: Resolved issue where bottom footer bar containing `Apply`, `Save & Close`, `Cancel`, and `VladiMIR+AI ||| v040` was positioned below form boundaries (Y=715 vs height 670).
- **Exact ClientSize Standard**: Set `this.ClientSize = new Size(760, 656)` (outer window ~694px) to ensure perfect fit across 1080p, 1080p@125% DPI, and 1366x768 laptop displays.
- **Compact Spacing on Tab 2 & Tab 3**: Compacted vertical intervals for categories, interval buttons, calendar scale, font selector, and dock settings, ensuring all controls are visible without clipping.
- **AutoScroll Resilience**: Added `AutoScroll = true` to all TabPages as defensive insurance against extreme Windows display scaling (150%+).
- **Category Localization Fix**: Reconciled `ApplyLocalization()` dictionary to cover all 20 categories.
- **Standalone Installer Build**: Compiled standalone `GIN-Dock-Wallpaper_v040_Setup.exe` (666KB), updated mirrors, and synced to MEGA Desktop (retaining v039 and v040).

## Update: v039 (2026-11-20)
- **Zero-CMD Distribution**: Eliminated all `.cmd` hybrid installers per user directive; distributed strictly as 660KB single-file binary installer `GIN-Dock-Wallpaper_v039_Setup.exe`.
- **24 Curated Fonts**: Expanded fonts palette from 12 to 24 curated typefaces, integrating expressive calligraphic and display typography (`Gabriola`, `Ink Free`, `Impact`, `Comic Sans MS`, `Sitka Banner`, `Palatino Linotype`, `Garamond`, etc.).
- **Calendar HUD 5-Button Scale & Deactivation**:
  - Simplified label to `Calendar:`.
  - Added `[ Off ]` button to turn off calendar HUD without losing chosen font or scale settings.
  - Stretched buttons evenly across dialog width to eliminate text cutoff.
- **Dock Brand Button Customization**:
  - Removed `GIN` text from the dock button.
  - Implemented 20 selectable icons (`⊞`, `🚀`, `⚡`, `💎`, `🌟`, `🏠`, `⚙️`, etc.) in Tab 3.
- **Pulsing Cyan Download Animation**:
  - Added `DownloadStateChanged` event in `WallpaperEngine`.
  - Implemented 75ms pulsing cyan halo animation on the System Tray icon and Dock bar button while new 4K wallpapers are being downloaded and processed.
- **2-Column Wallpaper Themes & Dark Horse Expansion**:
  - Restructured category checkboxes into 2 wide 330px columns, resolving column overlap.
  - Added `🐴 Dark Horse`, `🔍 Macro`, `🏛️ Architecture`, `✈️ Aviation`, `🌴 Retrowave`, `🐉 Fantasy`, `🐬 Underwater World`.
- **Top-Left Placement**: Window opens with ~75px (~2 cm) top and left margin.
- **Auto-Update Engine Hardening**: Added integer version parsing and cache-busting ticks.
- **Cloud & Repo Mirroring**: Mirrored release artifacts, purged obsolete `.cmd` files and `v037`, retaining strictly `v038` and `v039`.

## Update: v038 (2026-11-20)
- **Relocated Font Palette to Wallpaper & Calendar Tab**:
  - Moved the 12 curated font buttons (`Segoe UI`, `Tahoma`, `Arial`, `Verdana`, `Georgia`, `Corbel`, `Consolas`, `Trebuchet MS`, `Cambria`, `Century Gothic`, `Candara`, `Calibri`) from Tab 1 to Tab 2 (`_tabWall`).
  - Returned Tab 1 (Main) to a clean, focused control center for main toggles and the 10 theme presets.
- **Direct Wallpaper & Calendar Generation on Font Click**:
  - Clicking a font button no longer alters GUI fonts of the settings dialog.
  - Updates `CalendarFontFamily`, saves configuration, updates button active highlight, and immediately calls `TriggerNextWallpaperAsync()` to generate a fresh 4K wallpaper with the calendar HUD rendered in the chosen typeface.
- **4-Button Responsive Calendar Scale**:
  - Replaced trackbar with 4 responsive toggle buttons: `Small` (0.75x), `Medium` (1.0x), `Large` (1.3x), `Extra Large` (1.6x).
  - Clicking any scale button immediately saves the scale and triggers `TriggerNextWallpaperAsync()` to generate a new wallpaper and redraw the calendar at the requested scale.
- **Defensive Queueing in WallpaperEngine**:
  - Added `_queuedRequest` in `WallpaperEngine` so rapid clicks between fonts and scales are never dropped while a download is in progress.
  - Added fallback to `_lastDownloadedPath` if an image download fails or experiences network lag, ensuring the calendar HUD is always redrawn immediately.
- **Build & Cloud Deployment**:
  - Compiled `Uninstall.exe`, `GIN-Dock-Wallpaper.exe`, `GIN-Dock-Wallpaper_v038_Setup.exe`, and `GIN-Dock-Wallpaper_Setup_v038.cmd`.
  - Mirrored release artifacts to `Windows_scripts/GIN-Dock-Wallpaper/` and `Windows_scripts/GIN-Wallpaper/`.
  - Purged obsolete `v036` releases across local mirrors and MEGA storage; strictly retained the 2 latest versions (`v037` and `v038`).

## Update: v037 (2026-11-20)
- **Implemented Real-Time Settings Font Re-Styling**: Created `ApplyFontToForm(string fontName)` with recursive control styling preserving bold/regular styles, updating dialog controls immediately upon clicking any of the 12 font buttons on Tab 1.
- **Fixed Dock Folder Flicker**: Diagnosed cause of dropdown blinking (interaction between ToolTip window, `AutoClose = true`, and mouse coordinate re-checks). Set `AutoClose = false`, removed tooltip on folder buttons, and created `IsCursorOverDropDownHierarchy` for stable hover navigation.
- **Completed Tab 2 & Tab 4 Localization**: Connected all 13 wallpaper category checkboxes and the About tab controls to reactive dictionary lookups in `ApplyLocalization()`.
- **Compiled & Published v037**: Produced binaries and setup scripts; updated MEGA cloud mirrors; purged obsolete `v035` keeping strictly `v036` and `v037`.

## Update: v036 (2026-11-20)
- **Resolved WinForms Variable Font Bug**: Replaced `Bahnschrift` with `Tahoma` across the 12 font presets and stabilized dialog fonts on `Segoe UI` (9pt / 9.5pt), eliminating wide character gaps and overlapping letters.
- **Fixed Theme Engine**: Corrected `ThemeManager.GetTheme` logic to prioritize explicit theme IDs before falling back to time-of-day modes, enabling immediate theme color changes when clicking theme buttons.
- **Relocated Font Engine**: Moved the 12 live preview font buttons from Tab 2 to Tab 1 (Main), streamlining configuration.
- **Live Real-Time Dock Resizing**: Added dynamic callback on icon size button clicks (`16`, `24`, `32`, `48`, `64` px) that clears shell icon cache and updates the dock instantly.
- **Hover-To-Open Dock Folders**: Implemented cursor tracking and `_folderMap` inspection in `DockBarForm` to display folder dropdowns automatically on hover without mouse clicks.
- **Localization Polish**: Verified and fixed dock position translations (`⬆ Top`, `⬅ Left` in Russian).
- **Compiled & Released v036**: Produced `GIN-Dock-Wallpaper.exe`, `Uninstall.exe`, `GIN-Dock-Wallpaper_v036_Setup.exe`, and `GIN-Dock-Wallpaper_Setup_v036.cmd`. Synchronized to `GIN-Wallpaper` and MEGA cloud, purging obsolete `v034`.

## Update: v035 (2026-11-20)
- Transformed SettingsForm to GIN-VPN visual design language:
  - Top header bar with Day (`☼`), Evening (`☁`), Night (`☾`) mode buttons, Language (`EN`, `RU`, `CS`), and Sound (`♪`) toggle.
  - Replaced dropdowns with responsive toggle buttons: Dock placement (Top, Left), Wallpaper interval (1h, 3h, 6h, 24h), and 10 Theme buttons.
  - Implemented 12 curated Font buttons with typography preview that immediately style the whole Settings form live on click.
  - Fixed dock icon scaling: implemented 5 icon size buttons (16, 24, 32, 48, 64 px) with true un-clamped folder and shortcut icon rendering and dynamic dock bar height resizing.
  - Repositioned brand footer to bottom-right: `VladiMIR+AI ||| v035` in clean amber/gold typography without underline, matching GIN-VPN.
  - Guaranteed zero browser redirects during update checking: strictly downloads to `%TEMP%` and executes installer.
  - Purged v033 from deployment targets; retained strictly v034 and v035.

## Milestone: v060 Roadmap Specification (2026-11-28)
- **RocketDock Parity & Folder Stacks Architecture**: Formulated comprehensive architectural plan to upgrade DockBarForm into a modern 64-bit RocketDock replacement.
- **Visual Engine**: Defined specifications for parabolic magnification wave (Gaussian cosine curve), dynamic glass shelf reflections with linear alpha gradients, and 32-bit ARGB layered window rendering (UpdateLayeredWindow) to eliminate DWM repaint stalls.
- **Interactive Folder Dropdowns**: Standardized cascading dropdown menus for folder items with high-res icon extraction, subfolder traversal, and Drag & Drop registration.
- **Published Documentation**: Created `ROADMAP_ROCKETDOCK_PARITY_V060.md` and updated README.md.

---

## [2026-12-11] Release `v063` — Unified Config Persistence & Instant Settings Save

- **Root Cause Fixed:**
  - `AppDataDir` previously checked if `AppDomain.CurrentDomain.BaseDirectory` was writable at runtime; when installed under `Program Files\GIN-Desktop\`, elevated runs (post-setup / Run as Admin) wrote `config.json` into `Program Files`, while normal user runs fell back to `%AppData%\GIN-Desktop\config.json` (resetting all settings to defaults).
  - In `SettingsForm`, interval buttons (`intClick`) and wallpaper category checkboxes (`MasterCategory_CheckedChanged`, `ChildCategory_CheckedChanged`) updated in-memory state without calling `_config.Save()`, losing changes if the user did not explicitly click `Save`/`Apply`.
- **Changes in `GIN-Desktop.cs` (`v063`):**
  - Added `IsUnderProgramFiles()` and cached `_cachedAppDataDir` in `AppDataDir`: installations under `Program Files` / `Program Files (x86)` always use `%AppData%\GIN-Desktop\config.json` regardless of elevation, with automatic one-time migration of legacy `Program Files\GIN-Desktop\config.json` if present.
  - Added `SaveCategoriesFromUI()` and immediate `_config.Save()` on category checkboxes, wallpaper interval buttons, and Day/Evening/Night mode buttons.
- **Build & Delivery:**
  - Compiled `GIN-Desktop_v063_Setup.exe` (`894464` bytes, SHA-256 `a34ebc5ee1d7f0ffa6eaa0cc67dcc806d9e65b8d8919e6d61e1dd6a0e6121722`).
  - Deployed to `/MEGA/DOCS/desktop/` (purged `v062`) and `/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/` (purged `v061`), mirrored to `GIN-Desktop/` and `GIN-Wallpaper/`.

## [2026-12-11] Release `v064` — Windows settings migration and setup elevation

- On E14--HOME (Windows 10), invoking the v062 update handler fetched and installed v063. The previous report of a CDN delay did not establish the cause of the original tray failure. The installed v063 binary independently reproduced a `MissingMethodException` for `String.TrimEnd(Char)`, which prevented config migration.
- Use the .NET Framework `TrimEnd(Char[])` overload, match complete Program Files path components, and compile all release executables against Mono's .NET 4.5 reference assemblies on DE-222. Setup now preserves the quoted update target when relaunching with elevation and stops if elevation fails.
- Tested the v064 installer in `/update` mode on E14--HOME. The installed process restarted from `C:\Program Files\GIN-Desktop`, reported `0.64.0.0`, and migrated `ShowWeather: true` and `WallpaperIntervalMinutes: 360` to the current user's roaming profile. Also checked that a similarly named portable path does not match Program Files.
- Installer: 894,976 bytes, SHA-256 `c13a91abc4e8fa52a3ccafc5b71006453958d7bbe3dd306f624e73059b16b744`. For rollback, v063 remains in the release directory and the E14--HOME pre-update installation and config were saved locally.
- Verified the settings after restarting v064 with a standard user token. Verified the installer hash from GitHub and the synced MEGA desktop, and confirmed the MEGA flash copy. GitHub now names the repository `Windows_Public`; its raw manifest exposed v064 while the legacy `Windows_scripts` raw URL embedded in v062 still served cached v063 during the check.

## [2026-12-11] Release `v065` — Clean-install settings

- New profiles default to English, with the dock and Windows autostart off. Wallpaper rotation uses only Animals, Nature, and Ocean every six hours. The medium calendar uses Palatino Linotype, with weather enabled.
- Existing profiles retain saved choices and historical fallbacks for missing keys. The updater now uses the canonical `Windows_Public` repository URL.
- Built on DE-222 and checked the release binary's config loader and Settings form on E14--HOME with isolated empty, saved, and partial profiles. The clean form selected exactly the three requested categories. The existing installation was not used for the test.
- Installer: 896,000 bytes, SHA-256 `100002cfda70a2b0e6ad65a44a1c7f88edb460245037ad3dc7f0c60d7465815b`. v064 is retained as a rollback installer.

## [2026-12-11] Release `v066` — Responsive startup and settings

- Startup and settings updates performed synchronous folder scans and Windows shell icon lookups, including when the dock was disabled. The UI also waited for finalizers when hiding the dock, at startup, and on reload.
- Dock directory enumeration, shortcut resolution, icon loading, and watcher startup now run on a background STA thread. Disabled docks do not scan or watch the folder. Settings changes reuse the current dock contents unless the folder or icon size changes. Removed forced GC/finalizer waits and dispatched tray animation updates to WinForms' UI thread. Weather requests use existing network timeouts.
- Verified with 121 local shortcuts on E14--HOME: loading ran while the settings form was created in 98 ms, checkbox changes saved in 7 ms, and a theme change saved and applied in 15 ms. The background loader supplied icons, the watcher added the 122nd shortcut, and turning the dock off stopped the watcher.
- Installed v066 over the running version on E14--HOME and verified the restarted process and unchanged profile hash. Pre-update installation and profile backed up locally.
- Setup: 900,096 bytes, SHA-256 `47dd80db79fe53977e5dc56252a0fbcd30d3dfb285473ffd4e5a16e69bd95d5f`. v065 is retained for rollback.
- Deployment verified: the public update manifest advertises v066, the GitHub download and synced MEGA desktop copy match the setup hash, and the MEGA flash copy is present. E14--HOME was updated by explicitly running setup during verification.

### Update check behavior

- With `CheckUpdatesOnStartup` enabled (the default, also confirmed on E14--HOME), GIN-Desktop checks once during a normal launch. It skips that check on the immediate post-update launch and has no periodic update timer while running.
- A manual check is available from the tray and Settings. The check fetches the small `version.json` manifest on a background thread; setup is downloaded and run only when the manifest advertises a newer version.

## 2026-12-27 — v074 Dock Context Menu Fix
- Replaced `Open Program Folder` (`OpenAppFolder`) with `Open Dock Folder` (`OpenFolder`) in `ShowMainMenu` (the right-click context menu on dock icons/bar), opening `_config.RootFolder` directly in Windows Explorer so icons/shortcuts can be copied quickly into the dock folder.
- Left `Open Program Folder` intact in the system tray context menu.
- Bumped version from `v073` (`0.73.0.0`) to `v074` (`0.74.0.0`) in `GIN-Desktop.cs`, `Uninstall.cs`, `installer_setup.cs`, `build_release.py`, and `version.json`.
- Built `GIN-Desktop_v074_Setup.exe` (919,552 bytes, SHA-256 `0ab37d772888b3796ed33d0cd3db22cefd8322dc907210d18b5574eab9c364e0`).
- Deployed to MEGA Desktop (`/MEGA/DOCS/desktop/GIN-Desktop_v074_Setup.exe`) and MEGA Flash (`/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_v074_Setup.exe`), mirrored to `Windows_Public/GIN-Desktop/`, `Windows_scripts/GIN-Desktop/`, and `projects/GIN-Wallpaper/`, retaining `v073` and `v074`.
