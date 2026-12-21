# 📄 GIN-PDF-RW — High-Performance Zen PDF Reader & Editor (`v035`)

<div align="center">

[![Latest Version](https://img.shields.io/badge/Version-v035%20(Latest)-89B4FA?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/GIN-PDF-RW)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011%20(x64%20%7C%20x86%20%7C%20ARM64)-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/GIN-PDF-RW)
[![License](https://img.shields.io/badge/License-MIT-F9E2AF?style=for-the-badge)](docs/LICENSE)
[![Author](https://img.shields.io/badge/Author-Vladimir%20Bulantsev%20(@GinCz)-CBA6F7?style=for-the-badge&logo=github)](https://github.com/GinCz)

<br/>

> **Fast, distraction-free Open Source PDF Reader & Interactive Editor engineered in pure C# / WPF with hardware WinRT vector rendering, instant `Escape` exit, fullscreen text selection, AcroForms fill-in, cryptographic PAdES X.509 digital signatures, and dynamic Hi-DPI sub-pixel typography.**

<br/>

[![Download GIN-PDF-RW v035](https://img.shields.io/badge/📥%20Download%20Latest-GIN--PDF--RW%20v035%20Setup.exe-00C853?style=for-the-badge&logo=windows&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/GIN-PDF-RW/releases/GIN-PDF-RW_v035_Setup.exe)

</div>

---

## ⚡ Direct 1-Click Download

| Release Package | Type | Target Architecture | Direct Link |
| :--- | :--- | :--- | :--- |
| **`GIN-PDF-RW_v035_Setup.exe`** | Standalone Native GUI Installer | Windows 10 / 11 (x64, x86, ARM64) | [📥 Download `v035` Installer](https://raw.githubusercontent.com/GinCz/Windows_Public/main/GIN-PDF-RW/releases/GIN-PDF-RW_v035_Setup.exe) |

---

## 📸 Interface Preview

<div align="center">
  <img src="assets/preview.png" alt="GIN-PDF-RW v035 Interface" width="760" />
  <p><em>Clean, high-legibility Reader &amp; Editor interface with 4-language UI (EN / RU / UK / CS), larger welcome screen with recent changes, instant fullscreen toggle, and built-in silent auto-updater.</em></p>
</div>

---

## 🎯 Key Capabilities & Highlights (`v035`)

### 🔍 Dynamic Hi-DPI Vector Re-Rendering on Zoom
Unlike conventional viewers that stretch static pre-rendered raster images, **GIN-PDF-RW** dynamically interfaces with the native Windows WinRT hardware rendering engine (`Windows.Data.Pdf.PdfDocument`).
- As you zoom in using `Ctrl + Mouse Wheel` or `+` / `-` keys, document vector curves, fonts, and complex illustrations are dynamically re-rasterized at native display sub-pixel resolution.
- Enjoy 100% crystal-clear typography without blur or fuzzy scaling.

### 📋 Fullscreen & Reader Text Selection (`Ctrl+C` / `Ctrl+A`)
- Zero-dependency pure C# PDF text & glyph-box extraction (`TextExtract.cs`, supporting `FlateDecode`, `/ObjStm`, `/ToUnicode` CMap, `WinAnsi`/`Differences`, and `Form` XObjects).
- Drag-select text, **double-click** to select whole words and long numbers, **triple-click** to select a full line, press `Ctrl+A`, and copy with `Ctrl+C` or right-click `Copy (Ctrl+C)` directly in fullscreen without entering edit mode.
- Hardened against Tagged PDF tokenizer hangs, CMap/WinRT freezes, and supports emoji & full Czech diacritics.

### 🚪 Instant Escape Close (Zen Mode) & Tight Window Wrapping
- Opening a PDF automatically launches into full-screen distraction-free reading mode.
- Pressing `Escape` at any time immediately exits and closes the application in a fraction of a millisecond.
- Exiting fullscreen via **Middle Mouse Click** switches to a compact windowed mode sized and centered tightly around the PDF sheet's aspect ratio.

### 🖱️ 16pt Right-Click Quick Actions Context Menu
Right-click anywhere on the document viewport to trigger a responsive, high-contrast context menu:
- `Copy (Ctrl+C)`
- `↷ Rotate Right 90°` / `↶ Rotate Left 90°` / `↻ Rotate 180°`
- `⇆ Flip Horizontal` / `⇅ Flip Vertical`
- `🖨️ Print Document` / `❌ Close Application`

### 📝 Interactive AcroForms, Text Editing & Image Stamps
- **AcroForms:** Fill checkboxes (`✓`), date fields, and custom text inputs in-place.
- **Edit Text:** Click any line of real PDF text to edit it in-place.
- **Stamp / Image:** Insert PNG/JPG images, drag to move, resize from any of the **4 corner handles** with locked aspect ratio, and Undo/Redo (`Ctrl+Z` / `Ctrl+Y`).

### 🔏 Cryptographic X.509 PAdES Digital Signatures
- Sign PDF contracts, invoices, and documents locally with the Windows Personal Certificate Store or custom PKCS#12 (`.pfx`) digital certificates.
- Zero cloud uploads: complete on-device cryptographic security.

### 🔄 Silent Auto-Update & On-Demand Check
- Automatically checks for updates **2 seconds after launch** in the background and provides the `v035 (Update)` toolbar button for 1-click silent self-updating directly from `GinCz/Windows_Public`.

---

## 🚀 Installation & System Requirements

- **Supported OS:** Windows 10 / Windows 11 (x64, x86, ARM64).
- **Prerequisites:** .NET Framework 4.8 (pre-installed by default on Windows 10 and 11).
- **Zero Dependencies:** Pure standalone installer — download and run **`GIN-PDF-RW_v035_Setup.exe`**.

---

## ⌨️ Keyboard & Mouse Shortcuts

| Key / Gesture | Function |
| :--- | :--- |
| `Escape` | Instant application exit (in fullscreen reading mode) |
| `Ctrl + Mouse Wheel` / `+` / `-` | Smooth zoom in / zoom out with dynamic sub-pixel re-rendering |
| `Enter` / `Middle Mouse Click` | Toggle Fullscreen / Tight Sheet-Wrapping Windowed view |
| `Double-Click` / `Triple-Click` | Select whole word or number / Select entire line |
| `Ctrl + C` / `Ctrl + A` | Copy selected text / Select all text on page |
| `Right Mouse Click` | Open 16pt Quick Transform, Copy & Print Menu |
| `PageUp` / `PageDown` | Open previous / next PDF document in directory |
| `Ctrl + O` / `Ctrl + S` / `Ctrl + Shift + S` | Open / Save / Save As |
| `Ctrl + P` | Print document |

---

## 📋 Version History

| Version | Highlights |
| :--- | :--- |
| **`v035`** | Fixed spurious spaces inside copied words (e.g. when pasting into Stormware POHODA): continuous `TJ` kerning assembly, indirect `/W` CIDFont width lookup, wider fragment merging, and gap-aware clipboard joining. |
| **`v033`** | Larger, high-legibility welcome screen displaying the last 5 versions changelog; automatic update check 2s after launch; CMap/WinRT hang protection; emoji & full Czech diacritics support; updated encoding & self-update reliability. |
| **`v031`** | Double-click selects whole words and long numbers instead of a single character. |
| **`v030`** | Fixed infinite loop and freeze in PDF content tokenizer (`TextExtract.cs`) when opening Excel-generated Tagged PDFs. |
| **`v029`** | Full mouse text selection in Reader & Fullscreen mode, triple-click line select, `Ctrl+C` / `Ctrl+A`, and tight sheet-wrapping windowed mode on middle click. |
| **`v028`** | 100% silent self-update matching `GIN-VPN` / `GIN-Desktop` (`--auto` hidden install + automatic relaunch). |
| **`v027`** | Fixed `.gitignore` so release `.exe` installers are tracked in `GinCz/Windows_Public`; added `NoCacheNoStore` cache-buster on update checks. |
| **`v026`** | Creates a single user desktop shortcut and removes duplicate All-Users (`CommonDesktopDirectory`) shortcuts. |
| **`v025`** | Enabled 1-click `--auto --lang` silent self-update and automatic closing of running instances before binary replacement. |
| **`v024`** | Added 4-corner aspect-locked resize handles (`Top-Left`, `Top-Right`, `Bottom-Left`, `Bottom-Right`) for inserted images and signatures. |
| **`v023`** | Public Zero-Cache auto-update via `GinCz/Windows_Public`; fixed delayed `0xc0000005` exit crash on legacy AMD GPU drivers (`SoftwareOnly` render mode + clean `TerminateProcess`). |
| **`v021`** | Added Edit Text tool, ImageBox insertion, and on-demand GitHub version checker. |
| **`v020`** | Added Undo/Redo (`Ctrl+Z`/`Ctrl+Y`), Save, Save As, Save & Exit, and Cancel in Editor mode. |

---

## 🏷️ Tags & Topics
`#pdf-reader` `#pdf-editor` `#wpf` `#csharp` `#winrt` `#hi-dpi` `#open-source` `#acroforms` `#digital-signature` `#pades` `#windows11` `#lightweight` `#zen-mode`

---

## 📄 License
Licensed under the [MIT License](docs/LICENSE).  
Copyright © 2026 Vladimir Bulantsev ([@GinCz](https://github.com/GinCz)). All rights reserved.
