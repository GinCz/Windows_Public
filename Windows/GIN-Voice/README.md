# 🎙️ GIN-Voice: High-Speed Native Voice Typing & AI Speech Engine

<div align="center">

[![Platform](https://img.shields.io/badge/Platform-Windows%2010%20%7C%2011%20(64--bit)-0078D4?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![Language](https://img.shields.io/badge/Language-Go%201.22%2B%20Native%20WinAPI-00ADD8?style=for-the-badge&logo=go&logoColor=white)](https://go.dev/)
[![Speech Engine](https://img.shields.io/badge/Engine-Groq%20Whisper%20Large%20v3-F55036?style=for-the-badge&logo=openai&logoColor=white)](https://groq.com/)
[![AI Normalizer](https://img.shields.io/badge/Normalizer-Qwen%2027B%20LPU-8E24AA?style=for-the-badge)](https://groq.com/)
[![CPU Usage](https://img.shields.io/badge/Idle%20CPU-0.0%25-00E676?style=for-the-badge&logo=speedtest&logoColor=white)](https://github.com/GinCz/Windows_Public)
[![License](https://img.shields.io/badge/License-Freeware-blue?style=for-the-badge)](LICENSE)

<br/>

### ⚡ Ultra-Fast Background Dictation & Intelligent Multilingual Code-Switching for Windows
**0.15s Latency • Hardware Global F4 Hotkey • In-Memory Audio Streaming • Zero Electron Bloat • Trilingual Translation Repair**

<br/>

[![Download GIN-Voice](https://img.shields.io/badge/🚀%20Download-GIN--Voice.exe-00E676?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-Voice/GIN-Voice.exe)
[![Direct Mirror](https://img.shields.io/badge/📥%20Download-GIN--Voice_Setup.exe-0284C7?style=for-the-badge&logo=github&logoColor=white)](https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-Voice/GIN-Voice_Setup.exe)
[![GitHub Repository](https://img.shields.io/badge/💻%20GitHub-Windows_Public%2FGIN--Voice-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)

---

`#GINVoice` `#SpeechToText` `#VoiceTyping` `#WhisperAI` `#GroqLPU` `#CodeSwitching` `#GoLang` `#Win32API` `#Windows11` `#Windows10` `#SysAdmin` `#DevOps` `#Productivity` `#ZeroLatency` `#OpenSource` `#VladiMIR_AI` `#GinCz`

</div>

---

## ⚡ 1-Click PowerShell Launch & Download

Copy and paste into Windows PowerShell to download and run immediately:

```powershell
Invoke-WebRequest -Uri "https://github.com/GinCz/Windows_Public/raw/main/Windows/GIN-Voice/GIN-Voice.exe" -OutFile "$env:USERPROFILE\Downloads\GIN-Voice.exe"; Start-Process "$env:USERPROFILE\Downloads\GIN-Voice.exe"
```

---

## 💡 Overview & Architecture

**GIN-Voice** is an ultra-fast, native Win32 background voice-typing companion engineered in **Go (1.22+)** for system administrators, DevOps engineers, software developers, and multilingual translators.

The application intercepts the global **`[ F4 ]`** hardware hotkey at the Win32 kernel level. Pressing `F4` starts recording from your active microphone and displays a sleek HUD badge at the top of your screen. Pressing `F4` again instantly streams the recorded audio buffer in-memory to Groq LPU hardware (~0.2–0.3s transcription latency) and automatically **types the transcribed text directly at the exact position of your active cursor** (terminal consoles, browsers, IDEs, code editors, chat messengers, etc.).

---

## 🛠️ Technology Stack & Open Source Architecture

| Component | Technology | Technical Architecture & Implementation |
| :--- | :--- | :--- |
| **Core Language** | **Go (GoLang 1.22+)** | Native compilation via Go toolchain producing a standalone 64-bit Windows PE binary (`GIN-Voice.exe`). |
| **GUI Framework** | **Native Win32 API & GDI** | Pure Win32 windowing with double-buffered floating HUD window, thread-pinned via `runtime.LockOSThread()`. Zero Electron. |
| **Hardware Interception** | **Low-Level Win32 Hooks** | Global keyboard hook (`RegisterHotKey`) capturing `[ F4 ]` keypresses with zero OS latency. |
| **Audio Capture** | **Windows Multimedia API** | Direct PCM audio streaming (`winmm.dll` / `waveInOpen`) at 16 kHz in-memory with zero disk I/O. |
| **AI Transcription** | **Groq Whisper Large v3 + Qwen 27B** | Sub-second speech recognition (~0.2s) coupled with LPU LLM post-processing for real-time multilingual code-switching (EN/CS/RU). |
| **Keystroke Synthesis** | **Win32 `SendInput` API** | Programmatic instant typing of normalized text directly into active terminal, browser, or code editor cursors. |
| **Open Source** | **MIT License** | 100% Free & Open Source for developers, translators, and sysadmins. |

---

## 🌟 Key Features

1. **⚡ Sub-Second Dictation (0.15–0.30s Response Time):**
   - Direct audio capture using the native Windows Multimedia API (`waveInOpen`, `CALLBACK_EVENT`).
   - In-memory 16 kHz PCM buffering with zero intermediate disk writes (Zero Disk I/O).
2. **🌐 Intelligent Multilingual Code-Switching (CS / EN / RU):**
   - Resolves Whisper's core limitation where mixed-language sentences get forced into a single phonetic transliteration.
   - Powered by an ultra-fast post-processing LLM normalizer on Groq LPU, restoring native Latin diacritics for Czech and English while preserving Russian text with 100% spelling precision.
3. **🛡️ Lock-Free Anti-Deadlock Engine:**
   - Thread affinity via `runtime.LockOSThread()` preventing Win32 window message queue glitches during Go goroutine switches.
   - Non-blocking atomic state flags ensuring instant right-click context menu responsiveness in the system tray under all workloads.
4. **🎨 Customizable HUD Window:**
   - Compact floating status pill with sound level metering, recording indicators, and customizable font scaling.
5. **📦 100% Standalone & Zero Dependencies:**
   - Single portable executable requiring no external frameworks, runtimes, or background services.

---

## 👤 Author & Architecture

* **Author & Lead Architect:** **Vladimir Bulantsev** ([@GinCz](https://github.com/GinCz)) & **VladiMIR+AI**
* **GitHub Profile:** [https://github.com/GinCz ↗](https://github.com/GinCz)
* **LinkedIn:** [https://www.linkedin.com/in/gincz/ ↗](https://www.linkedin.com/in/gincz/)
* **Repository:** [https://github.com/GinCz/Windows_Public ↗](https://github.com/GinCz/Windows_Public)
* **License:** Freeware. Free for personal and commercial productivity.

---

<div align="center">

`#GINVoice` `#SpeechToText` `#VoiceTyping` `#WhisperAI` `#GroqLPU` `#CodeSwitching` `#GoLang` `#Win32API` `#Windows11` `#Windows10` `#SysAdmin` `#DevOps` `#Productivity` `#ZeroLatency` `#OpenSource` `#VladiMIR_AI` `#GinCz`

</div>


---

## 🛠️ Build Server & Toolchain (`DE-222`)
- **Build Server:** `DE-222` (`152.53.182.222`, Ubuntu 24.04 x64).
- **Pre-installed Tools on `DE-222`:** `go 1.22.2` (`CGO_ENABLED=0 GOOS=windows GOARCH=amd64`), `x86_64-w64-mingw32-windres`, `makensis v3.09-4`, `mega-put`.
- **Policy:** Do **NOT** install Go, MinGW, or NSIS locally on Vladimir's Windows PC. Always cross-compile on `DE-222` and deliver via `mega-put` to `/MEGA/DOCS/desktop/`.
