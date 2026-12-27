#!/usr/bin/env python3
import os
import sys
import base64
import re
import hashlib
import json
import shutil
import subprocess

SCRIPT_DIR = os.path.abspath(os.path.dirname(__file__))
ROOT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
VERSION = "v074"
PREVIOUS_VERSION = "v073"
IS_WINDOWS = (os.name == 'nt')

if IS_WINDOWS:
    CSC_PATH = r"C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
    COMPILER = [CSC_PATH]
else:
    COMPILER = ["mcs", "-sdk:4.5"]

APP_EXE = os.path.join(SCRIPT_DIR, "GIN-Desktop.exe")
UNINST_EXE = os.path.join(SCRIPT_DIR, "Uninstall.exe")
ICO_FILE = os.path.join(SCRIPT_DIR, "app.ico")
SETUP_EXE = os.path.join(ROOT_DIR, f"GIN-Desktop_{VERSION}_Setup.exe")
INSTALLER_SRC = os.path.join(SCRIPT_DIR, "installer_setup.cs")
APP_SRC = os.path.join(SCRIPT_DIR, "GIN-Desktop.cs")
UNINST_SRC = os.path.join(SCRIPT_DIR, "Uninstall.cs")
VERSION_JSON = os.path.join(ROOT_DIR, "version.json")

print(f"=== Building GIN-Desktop {VERSION} ===")

# Step 1: Bump version in installer_setup.cs and Uninstall.cs
print("==> Bumping version strings in installer_setup.cs and Uninstall.cs...")
with open(INSTALLER_SRC, "r", encoding="utf-8") as f:
    inst_txt = f.read()

old_assembly_version = f"0.{int(PREVIOUS_VERSION[1:])}.0.0"
new_assembly_version = f"0.{int(VERSION[1:])}.0.0"
inst_txt = inst_txt.replace(PREVIOUS_VERSION, VERSION).replace(old_assembly_version, new_assembly_version)

with open(INSTALLER_SRC, "w", encoding="utf-8") as f:
    f.write(inst_txt)

with open(UNINST_SRC, "r", encoding="utf-8") as f:
    uninst_txt = f.read()

uninst_txt = uninst_txt.replace(PREVIOUS_VERSION, VERSION).replace(old_assembly_version, new_assembly_version)

with open(UNINST_SRC, "w", encoding="utf-8") as f:
    f.write(uninst_txt)

print(f"    Version strings updated to {VERSION}.")

# Step 2: Compile Uninstall.exe
print("==> [1/4] Compiling Uninstall.exe...")
cmd1 = COMPILER + [
    "/nologo" if IS_WINDOWS else "-nologo",
    "/target:winexe", "/optimize+", "/platform:anycpu",
    f"-win32icon:{ICO_FILE}",
    "-r:System.dll,System.Windows.Forms.dll",
    f"-out:{UNINST_EXE}",
    UNINST_SRC
]
res1 = subprocess.run(cmd1, capture_output=True, text=False)
if res1.returncode != 0:
    err_msg = res1.stderr.decode('cp866' if IS_WINDOWS else 'utf-8', errors='replace')
    print("Error compiling Uninstall.cs:\n", err_msg)
    sys.exit(1)
print(f"    Compiled Uninstall.exe ({os.path.getsize(UNINST_EXE)} bytes)")

# Step 3: Compile GIN-Desktop.exe
print("==> [2/4] Compiling GIN-Desktop.exe...")
cmd2 = COMPILER + [
    "/nologo" if IS_WINDOWS else "-nologo",
    "/target:winexe", "/optimize+", "/platform:anycpu",
    f"-win32icon:{ICO_FILE}",
    "-r:System.dll,System.Drawing.dll,System.Windows.Forms.dll,System.Core.dll,Microsoft.CSharp.dll",
    f"-out:{APP_EXE}",
    APP_SRC
]
res2 = subprocess.run(cmd2, capture_output=True, text=False)
if res2.returncode != 0:
    err_msg = res2.stderr.decode('cp866' if IS_WINDOWS else 'utf-8', errors='replace')
    print("Error compiling GIN-Desktop.cs:\n", err_msg)
    sys.exit(1)
print(f"    Compiled GIN-Desktop.exe ({os.path.getsize(APP_EXE)} bytes)")

# Step 4: Inject Base64
print("==> [3/4] Injecting base64 payload into installer_setup.cs...")
with open(APP_EXE, "rb") as f:
    app_b64 = base64.b64encode(f.read()).decode("ascii")
with open(UNINST_EXE, "rb") as f:
    uninst_b64 = base64.b64encode(f.read()).decode("ascii")
with open(ICO_FILE, "rb") as f:
    ico_b64 = base64.b64encode(f.read()).decode("ascii")

with open(INSTALLER_SRC, "r", encoding="utf-8") as f:
    inst_code = f.read()

inst_code = re.sub(
    r'private static readonly string AppExeB64 = "[^"]+";',
    f'private static readonly string AppExeB64 = "{app_b64}";',
    inst_code
)
inst_code = re.sub(
    r'private static readonly string UninstExeB64 = "[^"]+";',
    f'private static readonly string UninstExeB64 = "{uninst_b64}";',
    inst_code
)
inst_code = re.sub(
    r'private static readonly string IcoB64 = "[^"]+";',
    f'private static readonly string IcoB64 = "{ico_b64}";',
    inst_code
)

with open(INSTALLER_SRC, "w", encoding="utf-8") as f:
    f.write(inst_code)
print(f"    Injected base64 payload into {INSTALLER_SRC}")

# Step 5: Compile the setup executable
print(f"==> [4/4] Compiling {SETUP_EXE}...")
cmd3 = COMPILER + [
    "/nologo" if IS_WINDOWS else "-nologo",
    "/target:winexe", "/optimize+", "/platform:anycpu",
    f"-win32icon:{ICO_FILE}",
    "-r:System.dll,System.Windows.Forms.dll,Microsoft.CSharp.dll,System.Core.dll",
    f"-out:{SETUP_EXE}",
    INSTALLER_SRC
]
res3 = subprocess.run(cmd3, capture_output=True, text=False)
if res3.returncode != 0:
    err_msg = res3.stderr.decode('cp866' if IS_WINDOWS else 'utf-8', errors='replace')
    print("Error compiling installer_setup.cs:\n", err_msg)
    sys.exit(1)

setup_size = os.path.getsize(SETUP_EXE)
with open(SETUP_EXE, "rb") as f:
    setup_sha256 = hashlib.sha256(f.read()).hexdigest()

print(f"==> Setup compiled successfully: {SETUP_EXE} ({setup_size} bytes)")
print(f"    SHA-256: {setup_sha256}")

# Update version.json
v_data = {
    "version": VERSION,
    "name": "GIN-Desktop",
    "installer": f"GIN-Desktop_{VERSION}_Setup.exe",
    "description": "Unified Windows Desktop Companion: RocketDock Parity Dock Bar with 18 Signature Visual Skins, Always-Show / Auto-Hide Modes, Enchanting Hypnotic Magic Wheel Overlay (HypnoHUD), Animated Spinning Tray Vortex, 4K Wallpaper Engine, Calendar HUD, Hardware Monitor & Real-Time Weather",
    "author": "GinCz / Vladimir Bulantsev & Antigravity",
    "github": "https://github.com/GinCz/Windows_Public/tree/main/GIN-Desktop",
    "date": "2026-12-27",
    "sha256": setup_sha256,
    "download_url": f"https://raw.githubusercontent.com/GinCz/Windows_Public/main/GIN-Desktop/GIN-Desktop_{VERSION}_Setup.exe",
    "features": [
        "Replaced 'Open Program Folder' with 'Open Dock Folder' in the dock right-click context menu for fast direct access to copy icons/shortcuts into the dock directory (Open Program Folder remains available in the system tray menu)",
        "Disabled large floating HypnoHUD overlay during wallpaper transitions, keeping strictly the animated spinning hypnotic vortex directly inside the system tray icon",
        "Split Retro into 3 separate categories: Retro 80s (Synthwave), Retro 90s (Vaporwave), and Retro 2000s (Y2K / Нулевые) in a clean 3-column category grid",
        "Renamed 'Dark Horse' category to 'Horses' (🐎 Лошади), merged 'Ocean' and 'Underwater' into 'Ocean, Sea & Underwater', and added 'Aurora & Northern Lights' (🌌 Северное сияние)",
        "Replaced duplicate 'Architecture & Cities' wallpaper category with 'Mountains & Peaks' (🏔️ Горы и Вершины)",
        "Fixed dock right-click context menu closing immediately when moving the mouse down onto it (added _isContextMenuOpen guard against auto-hide and folder hover, and positioned menu at Cursor.Position)",
        "Renamed remaining legacy 'GIN Dock Wallpaper' titles, message boxes, and About labels to 'GIN-Desktop v068'",
        "Fixed double wallpaper change on Apply (CommitSettings no longer triggers WallpaperEngine twice via SetEnabled + TriggerNextWallpaperAsync)",
        "Added persistent 350-item per-category wallpaper history (wallpaper_history.txt), multi-result Wallhaven parsing with pagination, expanded category queries, and strict round-robin rotation across selected categories",
        "Weather HUD single-line auto-fit font and GDI+ BMP emoji normalization (fixes tofu [] boxes from wttr.in/Open-Meteo and prevents multi-line text overflow)",
        "Responsive settings and startup: dock directory and shell icon loading run off the UI thread, with no background dock scan while disabled",
        "Clean-install defaults: dock and Windows startup off, Animals/Nature/Ocean wallpapers every six hours, medium Palatino Linotype calendar, weather enabled, English interface",
        "Windows .NET Framework compatibility for settings migration and preservation of the update target when setup requests elevation",
        "Enchanting Hypnotic Magic Wheel Overlay (HypnoHUD) & Animated Spinning Tray Vortex: Implemented mesmerizing optical-illusion hypnotic wheel animation when downloading wallpapers and generating desktop calendar HUD upon tray double-click. Features a smooth 50 FPS Archimedean spiral vortex with alternating glowing cyan/violet blades, pulsating mystic core, rotating starlight outer ring, and synchronized 32x32 tray icon spin with zero GDI handle leaks (NativeMethods.DestroyIcon cleanup)",
        "Double-Click Instant Sound Acknowledgment & Sync: Added immediate acoustic confirmation on tray double-click and guaranteed gentle completion chime playback when desktop wallpaper and calendar are fully applied",
        "Local Shortcut (.lnk) Full Shell Icon Extraction (Zero White Squares): Fixed icon rendering for Windows shortcuts (e.g., PC - Off, PC - Restart, PLANY) by expanding environment variables (%SystemRoot%), resolving system DLLs (shell32.dll/imageres.dll), and querying the local shortcut directly via SHGetFileInfo, eliminating fallback white square boxes",
        "Symmetrical Dock Margin & Vertical Height Fitting: Dynamic height calculation for Left/Right vertical dock modes now directly respects chosen margin padding (Tight 2px, Compact 4px, Standard 8px, Spacious 12px) without bloated +20px text padding, perfectly fitting 22+ icons on screen and centering items horizontally",
        "Instant Folder Hover & Zero UI Freeze (20-40s Hang Fix): Replaced recursive directory pre-traversal with lazy-loaded on-demand submenus and eliminated blocking shell link resolution searches via SHGFI_USEFILEATTRIBUTES fallback and IsSafeLocalPath validation, guaranteeing instant 0ms folder opening even with broken or offline shortcuts",
        "Shortcuts to Folders Treated as Regular Explorer Launchers: Reconfigured .lnk shortcuts pointing to directories to behave strictly as standalone shortcut icons that launch the destination folder in a separate Windows Explorer window upon click, rather than generating dock flyout submenus",
        "Manual Reorder Mode & Direct Dock Drag-and-Drop: Added 'Manual Order' sorting mode with real-time mouse drag-and-drop reordering directly on the dock, persistent custom item sequence saving, and a dedicated 'Reorder Icons...' modal dialog with Up/Down adjustment buttons in Settings",
        "Always-Show Dock & Instant Context Menu Toggle: Added option in Settings (Dock Bar) and direct right-click context menu item 'Always Show Dock' allowing the dock to remain permanently visible or auto-hide seamlessly on mouse departure",
        "Adjustable Dock Padding & Snug Sizing for Compact Icons: Configurable dock margin padding (Tight 2px, Compact 4px, Standard 8px, Spacious 12px) eliminating excessive gaps and oversized shelves around 32px icons",
        "18 Signature RocketDock Visual Skins: Expanded visual styles to 18 diverse themes featuring smooth vertical shelf gradients, glossy lens reflections, 3D bevels, and custom-styled hover pills",
        "Soft Pastel Sky Blue Daytime Theme: Redesigned daylight color palette with gentle, eye-friendly pastel sky blue accents, badges, tabs, and borders",
        "RocketDock Parity Hover Zoom: Smooth magnification scaling (1.2x, 1.35x, 1.5x) on hover with dynamic animated scaling and style-specific glow capsule pills",
        "Native Windows Shell Context Menu: Full IContextMenu right-click support on dock items with Properties, Open with, Run as Administrator, and submenu actions",
        "Configurable Screen Placement: Seamless switching between Top (slide down), Left, and Right screen edges",
        "Dual-Target Cloud Delivery: Automated packaging and verified release deployment to MEGA Desktop and Graphics Flash repositories"
    ]
}

with open(VERSION_JSON, "w", encoding="utf-8") as f:
    json.dump(v_data, f, indent=2, ensure_ascii=False)
print(f"==> Updated {VERSION_JSON}")

if sys.argv[1:] == ["--build-only"]:
    sys.exit(0)

allowed_versions = [PREVIOUS_VERSION, VERSION]

# Step 6: Deploy to Target 1 (Flash) and Target 2 (Desktop)
if IS_WINDOWS:
    flash_dir = r"D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics"
    os.makedirs(flash_dir, exist_ok=True)
    flash_target = os.path.join(flash_dir, f"GIN-Desktop_{VERSION}_Setup.exe")
    shutil.copy2(SETUP_EXE, flash_target)
    print(f"==> [Target 1: Flash] Deployed to: {flash_target}")

    desktop_dir = r"D:\MEGA\DOCS\desktop"
    os.makedirs(desktop_dir, exist_ok=True)
    desktop_target = os.path.join(desktop_dir, f"GIN-Desktop_{VERSION}_Setup.exe")
    shutil.copy2(SETUP_EXE, desktop_target)
    print(f"==> [Target 2: Desktop] Deployed to: {desktop_target}")

    for target_folder, desc in [(ROOT_DIR, "Project Root"), (flash_dir, "Flash Graphics")]:
        if os.path.exists(target_folder):
            for fname in os.listdir(target_folder):
                if fname.startswith("GIN-Desktop_") and fname.endswith("_Setup.exe"):
                    ver_match = re.search(r"v\d{3}", fname)
                    if ver_match and ver_match.group(0) not in allowed_versions:
                        try:
                            os.remove(os.path.join(target_folder, fname))
                            print(f"    [{desc}] Purged obsolete release: {fname}")
                        except Exception as e:
                            print(f"    [{desc}] Error purging {fname}: {e}")

    # Desktop: strictly 1 active latest version
    if os.path.exists(desktop_dir):
        for fname in os.listdir(desktop_dir):
            if fname.startswith("GIN-Desktop_") and fname.endswith("_Setup.exe"):
                if fname != f"GIN-Desktop_{VERSION}_Setup.exe":
                    try:
                        os.remove(os.path.join(desktop_dir, fname))
                        print(f"    [Desktop] Purged older release: {fname}")
                    except Exception as e:
                        print(f"    [Desktop] Error purging {fname}: {e}")
else:
    # Linux mega CLI deployment
    print("==> [Target 1: Flash] Uploading via mega-put to /MEGA/WIN-FLASH/Util-WINDOWS/Graphics/...")
    subprocess.run(["mega-put", "-c", SETUP_EXE, "/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/"], check=True)
    print("==> [Target 2: Desktop] Uploading via mega-put to /MEGA/DOCS/desktop/...")
    subprocess.run(["mega-put", "-c", SETUP_EXE, "/MEGA/DOCS/desktop/"], check=True)

    # Keep one release on Desktop and two on Flash.
    obsolete_version = f"v{int(PREVIOUS_VERSION[1:]) - 1:03}"
    try:
        subprocess.run(["mega-rm", f"/MEGA/DOCS/desktop/GIN-Desktop_{PREVIOUS_VERSION}_Setup.exe"], check=True, capture_output=True)
        print(f"    [Desktop] Purged older release {PREVIOUS_VERSION}")
    except Exception as e:
        print("    [Desktop] mega-rm:", e)

    try:
        subprocess.run(["mega-rm", f"/MEGA/WIN-FLASH/Util-WINDOWS/Graphics/GIN-Desktop_{obsolete_version}_Setup.exe"], check=True, capture_output=True)
        print(f"    [Flash] Purged obsolete release {obsolete_version}")
    except Exception as e:
        print("    [Flash] mega-rm:", e)

    # Purge obsolete local files in ROOT_DIR
    for fname in os.listdir(ROOT_DIR):
        if fname.startswith("GIN-Desktop_") and fname.endswith("_Setup.exe"):
            ver_match = re.search(r"v\d{3}", fname)
            if ver_match and ver_match.group(0) not in allowed_versions:
                try:
                    os.remove(os.path.join(ROOT_DIR, fname))
                    print(f"    [Project Root] Purged obsolete release: {fname}")
                except Exception as e:
                    print(f"    [Project Root] Error purging {fname}: {e}")

# Mirror to GIN-Wallpaper and Windows_scripts/GIN-Desktop
repo_root = os.path.abspath(os.path.join(ROOT_DIR, "..", ".."))
mirrors = [
    os.path.join(os.path.dirname(ROOT_DIR), "GIN-Wallpaper"),
    os.path.join(repo_root, "GIN-Desktop")
]

for mirror in mirrors:
    if os.path.exists(mirror):
        dest_setup = os.path.join(mirror, f"GIN-Desktop_{VERSION}_Setup.exe")
        shutil.copy2(SETUP_EXE, dest_setup)
        with open(os.path.join(mirror, "version.json"), "w", encoding="utf-8") as f:
            json.dump(v_data, f, indent=2, ensure_ascii=False)
        for fname in os.listdir(mirror):
            if fname.startswith("GIN-Desktop_") and fname.endswith("_Setup.exe"):
                ver_match = re.search(r"v\d{3}", fname)
                if ver_match and ver_match.group(0) not in allowed_versions:
                    try:
                        os.remove(os.path.join(mirror, fname))
                        print(f"    [Mirror {os.path.basename(mirror)}] Purged obsolete release: {fname}")
                    except Exception:
                        pass
        print(f"==> Mirrored to {mirror}")

print(f"DONE! GIN-Desktop {VERSION} build and dual-target deployment completed.")
