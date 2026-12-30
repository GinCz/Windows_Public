# 🎙️ GIN-Voice — Instant Multilingual Voice Typing & AI Dictation (`v073`)

<div align="center">

[![Latest Version](https://img.shields.io/badge/Version-v073%20(Latest)-89B4FA?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%2F%2011%20(x64)-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)
[![Engine](https://img.shields.io/badge/Engine-Go%20Win32%20%2B%20Groq%20Whisper%20v3-00ADD8?style=for-the-badge&logo=go&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)
[![Author](https://img.shields.io/badge/Author-Vladimir%20Bulantsev%20(@GinCz)-CBA6F7?style=for-the-badge&logo=github)](https://github.com/GinCz)

<br/>

> **Ultra-fast, zero-bloat native Win32 voice-to-text assistant for Windows 10/11. Press `F4` anywhere to dictate in 18 languages with Groq `whisper-large-v3`, 3-key automatic failover, multilingual code-switching repair, custom HUD typography, and instant cursor-level text insertion.**

<br/>

[![Download GIN-Voice v073](https://img.shields.io/badge/📥%20Download%20Latest-GIN--Voice%20v073%20Setup.exe-00C853?style=for-the-badge&logo=windows&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-Voice/GIN-Voice_Setup_v073.exe)

</div>

---

## ⚡ Direct 1-Click Download

| Release Package | Type | Target Architecture | Direct Link |
| :--- | :--- | :--- | :--- |
| **`GIN-Voice_Setup_v073.exe`** | Standalone Self-Installing Executable | Windows 10 / 11 (x64) | [📥 Download `v073` Installer](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-Voice/GIN-Voice_Setup_v073.exe) |
| **`GIN-Voice.exe`** | Portable Single-File Binary | Windows 10 / 11 (x64) | [📥 Download `v073` Portable](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-Voice/GIN-Voice.exe) |

---

## 📸 Interface Preview

<div align="center">
  <img src="assets/preview.png" alt="GIN-Voice v072 Settings & Control Center" width="893" />
  <p><em>GIN-Voice v072 Settings &amp; Control Center: 3 Groq Whisper API keys with individual Test Key checks, customizable F4 hotkey, live HUD font selector, Linked Knowledge Auto-Dictionary, 18 recognition languages, local UTF-8 dictation log, and built-in updater.</em></p>
</div>

---

## 🎯 Key Capabilities & Highlights (`v073`)

### 🔑 3-Key Quality-Only Smart Failover (`v071`–`v072`)
- Configure up to **3 independent Groq API keys** (`1:`, `2:`, `3:`) in Settings, each with its own **Test Key** button.
- Strictly uses the highest-quality **`whisper-large-v3`** model across keys `1 ➔ 2 ➔ 3`.
- When a key hits `HTTP 429` rate limits, `GIN-Voice` places that key on a **1-hour cooldown**, seamlessly fails over to the next key, and automatically returns to Key `#1` after 1 hour.

### ⚡ Instant Hardware-Level `F4` Dictation (`0.15–0.30s`)
- Captures 16 kHz PCM audio directly in RAM via Win32 Multimedia API (`waveInOpen`, `CALLBACK_EVENT`) with **zero temporary disk writes**.
- Press **`F4`** (or your custom hotkey) to start recording, press again to transcribe via Groq LPU and paste directly at the active text cursor in any app (terminals, IDEs, browsers, messengers).

### 🌍 18 Languages & Multilingual Code-Switching
- Supports **18 Whisper AI languages** (`EN`, `CS`, `RU`, `DE`, `UK`, `ES`, `FR`, `IT`, `PL`, `ZH`, `JA`, `KO`, `AR`, `HE`, `TR`, `PT`, `NL`, `SV`) with bilingual EN/RU UI.
- Built-in AI post-processor repairs mixed-language sentences (e.g. Czech/English/Russian code-switching) without phonetic transliteration errors.

### 📝 Local UTF-8 Dictation Log (`v068`)
- Optional local `dictation.txt` log with configurable retention (**7 days**, **30 days**, **3 months**, **6 months**, **12 months**) and a 1-click **Open dictation log** button in Settings.

### 🧠 Linked Knowledge Auto-Dictionary & Customizable HUD
- Point **Linked Knowledge / Project Folder** (e.g. `D:\AI\GitHub`) to automatically learn project names, server aliases, and technical terms into `dictionary.json`.
- Floating Slate Gray HUD overlay with selectable Windows fonts (`Comfortaa`, `Segoe UI`, `Consolas`, etc.) and live status indicator.
- Lock-free Win32 tray engine (`atomic.Bool`, `runtime.LockOSThread()`), 60s continuous recording watchdog, VAD speech chunking, and YouTube/social outro hallucination filtering.

---

## 🚀 Quick Start

1. **Download & Run** [`GIN-Voice_Setup_v073.exe`](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-Voice/GIN-Voice_Setup_v073.exe) (self-installs to `%LOCALAPPDATA%\GIN-Voice\` with desktop shortcut).
2. **Add 1–3 Free Groq Keys** via the **Get Free Key at Groq.com** button and click **Test Key**.
3. **Select Languages & Hotkey** (default `F4`), then click **Save Apply**.
4. **Dictate Anywhere:** Press `F4` to speak, press `F4` again to insert transcribed text at your cursor.

---

## 📋 Version History

| Version | Highlights |
| :--- | :--- |
| **`v073`** | Bulletproof auto-paste: replaced `keybd_event` with atomic `SendInput` (`VK_LCONTROL` + `'V'`), added clipboard-lock wait (`cbdhsvc` / listeners), modifier cleanup (`Shift`/`Alt`/`Win`), and `AttachThreadInput` target window focus restoration. |
| **`v072`** | Quality-only 3-key failover (`1 ➔ 2 ➔ 3`) strictly using `whisper-large-v3` with 1-hour per-key cooldown and automatic recovery to Key `#1`. |
| **`v071`** | Added 3 independent Groq API key fields in Settings (`groq_api_key`, `groq_api_key_2`, `groq_api_key_3`), individual **Test Key** buttons, and `/openai/v1/models` quota vs invalid-key check. |
| **`v070`** | Sticky 1-hour Groq model failover on `HTTP 429` with status display in **Test Key** and unit-tested recovery. |
| **`v069`** | Fixed tray **Exit** menu ID collision (`IDM_OPEN_APP_DIR` moved to `1015`), removed segment-drop threshold when speech is confirmed, and hardened `OpenClipboard` retry logic. |
| **`v068`** | Added local UTF-8 `dictation.txt` log with configurable retention (7d / 30d / 3m / 6m / 12m) and **Open dictation log** button. |
| **`v067`** | Automatic Groq `HTTP 429` fallback and explicit rate-limit reporting for split recordings and Settings connection test. |
| **`v066`** | Fixed silent `F4` dictation drops, improved clipboard paste retries, and added version display in tray menu. |
| **`v065`** | Improved multi-chunk VAD assembly, hallucination filtering, and Settings UI responsiveness. |

Full historical changelog: [CHANGELOG.md](CHANGELOG.md)

---

## 🏷️ Tags & Topics
`#voice-to-text` `#speech-to-text` `#whisper-ai` `#groq` `#windows11` `#windows10` `#golang` `#win32` `#dictation` `#multilingual` `#code-switching` `#productivity` `#sysadmin` `#open-source`

---

## 📄 Author & License
Copyright © 2026 **Vladimir Bulantsev** ([@GinCz](https://github.com/GinCz)). All rights reserved.
