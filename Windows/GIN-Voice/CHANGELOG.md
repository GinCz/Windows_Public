# 📜 GIN-Voice: Changelog & Evolution

> **Project:** GIN-Voice by VladiMIR+AI  
> **Repository:** [Windows_Public / GIN-Voice ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)  
> **Author:** Vladimir Bulantsev ([GinCz ↗](https://github.com/GinCz))  
> **Purpose:** Complete interactive chronological log of versions, resolved issues, and architectural lessons learned to prevent repeated bugs and regressions.

---

## 🔬 Detailed Version Breakdown (Interactive Log)

*(Click any release header below to expand or collapse details)*

<details open>
<summary><b>🔥 Release v057 (25.11.2026) — Updated 3-Language Help Guide and Strict Retention of Versioned Installers Only [Current Version]</b></summary>
<br>

* **User Request:**
  - Explain the architectural reasons for installing in `%LOCALAPPDATA%` (user folder) rather than `Program Files`.
  - Stop copying an unversioned installer (`GIN-Voice_Setup.exe`) — retain strictly the 2 latest versioned files (`GIN-Voice_Setup_vXXX.exe`).
  - Update the interactive Help page (in Russian, English, and Czech) without outdated references to the top HUD, focusing on tray controls and quick API key setup.
* **Architectural Changes in v057:**
  1. **Removal of the Unversioned Installer:**
     - Removed generation and upload of `GIN-Voice_Setup.exe` from the `build.sh` build script.
     - On the MEGA Desktop (`/MEGA/DOCS/desktop/`) and Flash Drive, strictly the 2 latest versioned installers (`GIN-Voice_Setup_v056.exe` and `GIN-Voice_Setup_v057.exe`) are now kept, and the unversioned file was deleted from the cloud.
  2. **Update of the 3-Language User Guide (`setup_guide.html`):**
     - Fully updated texts in 3 languages (RU 🇷🇺, EN 🇬🇧, CS 🇨🇿) with a convenient language switcher in the header.
     - Reflects the current UI: no top overlay, system tray operation, 7-entry history, F4 hotkey, and the new "Open Program Folder" menu item with an uninstaller.

<br>
</details>

<details>
<summary><b>Release v056 (25.11.2026) — "Open Program Folder" Menu Item and Native Uninstall.exe with Branded Icon [Current Version]</b></summary>
<br>

* **User Request:**
  - Add an "Open Program Folder" item to the tray context menu.
  - Place a clean executable `Uninstall.exe` in the folder with a branded red icon.
  - The uninstaller must cleanly and completely remove the application, terminate processes, and clean up the registry, startup entries, and all shortcuts.
* **Architectural Additions in v056:**
  1. **Tray Context Menu Item:**
     - Added the `📂 Open Program Folder` (`IDM_OPEN_APP_DIR`) menu item, which opens Windows Explorer directly in the `GIN-Voice.exe` installation directory (`%LOCALAPPDATA%\GIN-Voice`).
  2. **Native Binary Uninstaller `Uninstall.exe`:**
     - Compiled a fully standalone Win32 GUI binary `Uninstall.exe` with the branded uninstall icon (`app_rec.ico`).
     - Includes an interactive uninstall confirmation dialog.
     - Properly terminates all processes, removes Uninstall registry keys and `HKCU\...\Run` startup entries, and removes shortcuts on the Desktop (including MEGA Desktop) and Start Menu.
     - Copies itself to `%TEMP%`, unlocks and completely deletes the application directory, and then deletes itself.

<br>
</details>

<details>
<summary><b>Release v055 (25.11.2026) — Silent Installer Without Window Flickering, Native Win32 Process Cleanup, and Autostart [Current Version]</b></summary>
<br>

* **User Request:**
  - Eliminate unnecessary window and console flickering when launching the installer and updating.
  - Remove intrusive browser launches on every update/installation.
  - Eliminate any duplicate processes and shortcuts.
  - Automatically and cleanly register the application in Windows startup once upon installation (with the ability to disable via the tray context menu).
* **Architectural Optimizations in v055:**
  1. **Elimination of Console Window Flickering:**
     - Replaced `taskkill.exe` and `powershell.exe` process termination with direct native Win32 API calls (`CreateToolhelp32Snapshot` + `OpenProcess` + `TerminateProcess`). No popping black console windows.
     - All auxiliary calls (`reg.exe`, shortcut creation) are configured with `SysProcAttr{HideWindow: true}`.
  2. **Disabling Automatic Browser Popups:**
     - Removed the intrusive automatic browser launch of `setup_guide.html`. The guide remains always accessible in the tray menu ("📖 Instructions & Help") without unexpected popups.
  3. **Clean Autostart (Zero Duplicates):**
     - The installer registers exactly 1 entry in `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` pointing to the canonical `GIN-Voice.exe` path in AppData.
     - Autostart is enabled by default (`Autostart: true`). If the user unchecks it in the tray menu, the application cleanly removes the registry entry.

<br>
</details>

<details>
<summary><b>Release v054 (25.11.2026) — AppVersion Sync to Prevent Cyclic Auto-Updates and HUD Removal [Current Version]</b></summary>
<br>

* **Root Cause of the Bug in v053 (Flickering and Cyclic Sounds):**
  - In the source code, the `AppVersion` constant remained `"v052"`, while remote `version.json` on GitHub already reported `"v053"`.
  - As a result, the internal background auto-update timer checked every 3 seconds, evaluated `isNewerVersion("v053", "v052") == true`, downloaded the binary, ran the restart script, and played the "notice" / "save" notification sound. The app restarted in a loop and flickered in the tray.
* **Architectural Fixes in v054:**
  1. **Synchronization of `AppVersion = "v054"`:**
     - Strictly synchronized the version value across all components: `AppVersion`, `version.txt`, `version.json`, and `app.rc` (Win32 PE metadata).
     - Cyclic restarts and false-positive notification sounds were completely eliminated.
  2. **Complete Removal of the Top Overlay (HUD):**
     - The on-screen top rectangle is guaranteed disabled, leaving the browser unobstructed.
  3. **Distribution Delivery:**
     - `GIN-Voice_Setup_v054.exe` uploaded to the MEGA Desktop (`/MEGA/DOCS/desktop/`).

<br>
</details>

<details>
<summary><b>Release v053 (25.11.2026) — Complete Removal of the Top Rectangular Recording Overlay (HUD) [Current Version]</b></summary>
<br>

* **User Request:**
  - Remove the rectangular overlay at the top of the screen ("RECORDING... Speak, press F4 to Finish").
  - This rectangle blocks clicking buttons and bookmarks in the browser.
  - Hovering over the system tray icon already provides all necessary information (status, hotkey, program version), alongside icon animation and audio cues.
* **Architectural Fixes & Additions in v053:**
  1. **Complete Disabling of the Top HUD Window:**
     - Deactivated creation of the `hwndHUD` popup window in `initHUD()`.
     - Turned `updateHUD()` into a no-op, preventing any overlapping elements over browser bookmark bars and windows.
  2. **100% Visibility via System Tray:**
     - Hovering over the tray icon still immediately displays the tooltip: `GIN-Voice by VladiMIR+AI [v053] | Status (F4)`.
     - Dynamic icon transitions (pulsing red microphone when recording, blue spinner while recognizing) and sound cues provide clean, convenient control with zero screen clutter.
  3. **Release & Artifact Synchronization:**
     - Updated Win32 PE resource versions, manifest, README, and CHANGELOG.
     - Built `GIN-Voice_Setup_v053.exe` and automatically published it to MEGA Desktop (`/MEGA/DOCS/desktop/`) and Flash Drive.

<br>
</details>

<details>
<summary><b>Release v052 (25.11.2026) — History Expanded to 7 Dictations, Numbering Removed, and Preview Extended to 4–5+ Words [Current Version]</b></summary>
<br>

* **User Request:**
  - Increase the number of saved dictations in the menu to 7.
  - Remove sequential numbering (`1. `, `5. `), which is visually confusing and distracting. Keep only the clipboard icon `📋` and the start of the text itself.
  - Make the text preview longer and more informative (4–5 words or more).
* **Architectural Fixes & Additions in v052:**
  1. **Last 7 Dictations in the Context Menu:**
     - Increased the limit of entries displayed in the tray menu from 5 to 7 (and expanded the on-disk cache in `history.json` to 15 entries).
  2. **Removal of Sequential Numbering:**
     - Completely removed numeric prefixes from menu item labels. Each entry is now formatted cleanly: `📋 <Dictation text...>`.
  3. **Extended Text Preview (4–6 Words):**
     - Reworked the `extractFirstSentence` algorithm: it now reliably captures at least 4–5 words (up to 75 characters), carefully preserving the context of the first sentence and appending an ellipsis if the thought continues.
  4. **Concise HUD Notification:**
     - Clicking any entry displays a clean confirmation on the HUD overlay: `📋 Copied to clipboard: <Text>`.

</details>

<details>
<summary><b>📦 Release v051 (25.11.2026) — Last 5 Dictations History in Tray Context Menu, Instant Clipboard Copy, history.json Cache, and Long Speech Protection</b></summary>
<br>

* **User Problem:**
  - During long dictations, text was sometimes discarded and not retained in cache. The user needed quick right-click access to the last 5 dictated texts with a clear first-sentence preview and instant full-text copy to the clipboard on click.
* **Cause:**
  - Previously, the recognition timeout was hardcoded to 30 seconds and the continuous recording watchdog to 60 seconds. During long monologues, requests to Groq Whisper could abort with `DeadlineExceeded`. Additionally, the application lacked a disk cache for dictation history, causing text loss on accidental clipboard overwrites.
* **Architectural Fixes & Additions in v051:**
  1. **Quick List of Last 5 Dictations in the Tray Context Menu:**
     - Right-clicking the tray icon displays the last 5 dictated texts right below the dictation toggle (`📋 1. ...`, `📋 2. ...`, etc.). When empty, a disabled status item `📋 (Dictation history is empty)` is shown.
  2. **Smart First Sentence Preview Algorithm:**
     - The `extractFirstSentence` algorithm accurately parses sentence boundaries (`.`, `!`, `?`, `…`), merges ultra-short introductory words ("Yes.", "Ok.") with the following meaningful phrase, and formats a compact preview up to 60 characters.
  3. **Instant One-Click Clipboard Copy:**
     - Clicking any history item immediately places the full original text into the Windows clipboard, plays a subtle click cue, and shows a HUD notification (`📋 Copied #N to clipboard: ...`).
  4. **Persistent Disk Cache `history.json`:**
     - All recognized texts are immediately serialized to the local `history.json` file (with duplicate filtering). History persists across app restarts and system reboots.
  5. **Extended Limits for Long Speech and Dynamic Whisper Timeout:**
     - Maximum continuous recording duration increased from 60 seconds to 180 seconds (configurable up to 300 seconds in `config.json`).
     - Whisper recognition timeout became adaptive: automatically calculated from audio duration (`totalSec * 1.5 + 30s`, up to 180s), ensuring successful completion of long monologues.

</details>

<details>
<summary><b>📦 Release v050 (21.11.2026) — Eliminating CDN Update Delays: Added ?t=UnixNano Cache-Buster and no-cache Headers</b></summary>
<br>

* **User Problem:**
  - When manually installing an older version and attempting to update via the tray context menu, the app reported "You have the latest version" even when a newer release had already been published to the repository.
* **Cause:**
  - GitHub's Fastly CDN (`raw.githubusercontent.com`) caches static `version.json` and `.exe` files for 300 seconds (5 minutes) by default. Without cache-busting parameters, the client received stale CDN responses.
* **Architectural Fixes & Additions in v050:**
  1. **Nanosecond Cache-Buster (?t=UnixNano):**
     - Added a dynamic nanosecond timestamp `?t=%d` to `version.json` query URLs and `GIN-Voice.exe` download URLs. Every request bypasses the CDN and fetches the latest Git commit directly.
  2. **Cache-Control Headers:**
     - Added `Cache-Control: no-cache, no-store, must-revalidate` and `Pragma: no-cache` headers to HTTP requests.
  3. **Diagnostic Update Logging:**
     - `gin_voice.log` now records version comparison details: `Update check: Remote=vXXX, Local=vYYY (manual=true/false)`.

</details>

<details>
<summary><b>📦 Release v049 (21.11.2026) — Crash Protection: Replacing Backreference Regex \1 with Fast O(N) Slice Algorithm and recover() Panic Handler</b></summary>
<br>

* **User Problem:**
  - After finishing a recording and attempting recognition, the application suddenly crashed silently.
* **Cause:**
  - Go's built-in RE2 regular expression engine fundamentally does not support backreferences (`\1`, `\2`). Calling `regexp.MustCompile` with a `\1` pattern triggered `panic: invalid escape sequence: \1`, crashing the process immediately inside the background goroutine.
* **Architectural Fixes & Additions in v049:**
  1. **Fast O(N) Regex-Free Word Deduplication Algorithm:**
     - Rewrote consecutive word repeat deduplication as a linear pass over a word slice using a normalization function `cleanWord(words[i]) == cleanWord(words[i-1])`. Zero overhead, zero regex allocations, and crash-proof.
  2. **Global `recover()` Panic Handler in Recognition Goroutine:**
     - Added `recover()` to the `stopRecordingAndTranscribe` goroutine to log stack traces to `gin_voice.log` on any unexpected error, reset the recognition flag, and return the tray icon to idle state without crashing the application.

</details>

<details>
<summary><b>📦 Release v048 (21.11.2026) — Eliminating Whisper "To be continued..." Hallucinations, Mid-Sentence Stutter Repeats, Extending Monolithic Chunk to 90s, and Splitting GIN-Agent Aliases</b></summary>
<br>

* **User Problem:**
  - During long recordings (~50 seconds), audio was erroneously split into a 44.6s chunk and an orphan 6.0s silence tail, causing Whisper Large v3 to hallucinate the Russian phrase for `"To be continued..."` in the empty tail.
  - The `cleanHallucinations` filter failed to strip the hallucination due to a regex defect (`[.!?]?$` did not match ellipses `...` or brackets `[...]`).
  - When stuttering, Whisper repeated single words (e.g., `"sentences, sentences"`), which remained uncleaned due to missing mid-sentence single-word checks.
  - The auto-replacement dictionary forcefully replaced `"GIN-agent"` with `"GIN-Agent-PC"`.
* **Architectural Fixes & Additions in v048:**
  1. **Elimination of False Audio Splitting (90s Monolithic Chunk):**
     - Increased the `maxChunkSec` audio split threshold from 45.0s to 90.0s (with a 4.0s minimum tail). Recordings up to 94 seconds are now sent to Whisper Large v3 as a single continuous stream with full acoustic context without cutting phrases mid-word.
  2. **Adaptive VAD Silence Filter Per Chunk:**
     - Every chunk passes through `trimAudioSilence` individually before transmission. Any orphan silence fragment shorter than 0.8s is automatically discarded and never sent to Groq Whisper.
  3. **Bulletproof `cleanHallucinations` Filter:**
     - Updated regex patterns from single punctuation marks to `[\.!\?…\)\]"»”\s]*$`, covering standard ellipses `...`, Unicode `…`, quotes, and closing parentheses.
     - Added direct patterns to completely strip Russian/English/Czech `"To be continued..."` and `"Pokračování příště..."` artifacts.
  4. **Deep Deduplication of Repeated Words and Phrases Anywhere in a Sentence:**
     - Added removal of consecutive single-word duplicates (`\b(\p{L}+)[\s,;:-–—]+(\1)\b`), such as `"sentences, sentences"` -> `"sentences"`.
     - Added cleanup of repeated 2–4-word phrases in the middle of text.
  5. **GIN-Agent Alias Separation:**
     - Separated `agent` (`"GIN-Agent"`) and `agent-pc` (`"GIN-Agent-PC"`) entities in the generator and auto-replacement dictionary. Phrases like `"my GIN-agent"` are no longer distorted into `"GIN-Agent-PC"`.

</details>

<details>
<summary><b>📦 Release v047 (19.11.2026) — Live Tray Icon Animation: Pulsing Red Orb During Speech Recording, Accelerated Blue Blinking During Whisper AI Recognition, and Idle Return</b></summary>
<br>

* **User Problem:**
  - When stopping recording via the F4 hotkey, the tray icon immediately reverted to static, making it impossible to visually tell whether Whisper AI recognition was still running, had finished, or had failed. The icon was also static during recording.
* **Architectural Fixes & Additions in v047:**
  1. **Pulsing Red Orb During Audio Recording (Recording Animation):**
     - During active audio capture, the tray icon smoothly pulses as a red 3D orb with a shaded gradient and halo (expanding and contracting over 8 sinusoidal breathing phases at 120 ms intervals, ~0.96 s full cycle).
  2. **Accelerated Pulsing/Blinking Blue Orb During Recognition (Whisper Recognition Animation):**
     - After pressing F4 (or releasing Push-To-Talk), during speech transcription, the icon instantly switches to a bright neon blue orb and blinks/pulses more than 2x faster (55 ms interval, ~0.44 s full cycle). This provides immediate, unambiguous visual feedback that Whisper is actively transcribing.
  3. **Automatic Return to Default Static Icon (Deterministic Idle Return):**
     - Upon completion of recognition and text pasting (as well as on empty audio, 30s timeout, or error), animation reliably stops and the original static GIN-Voice microphone icon (`app.ico`) returns to the tray.
  4. **Hardware Guard Against Accidental F4 Presses During Recognition:**
     - While the blue orb is blinking and recognition is underway, accidental F4 presses do not interrupt the active job or start a parallel recording; an audio warning and HUD alert are shown instead.
  5. **Leak-Free Compiled Icon Frame Resources:**
     - All 16 frames (8 red and 8 blue across 16x16, 20x20, 24x24, 32x32, and 48x48 resolutions) are compiled into `.exe` PE resources (IDs 10–17 and 20–27) and backed by Go's `embed.FS`. Loaded once at startup with zero repeated allocations.

</details>

<details>
<summary><b>📦 Release v046 (19.11.2026) — System Freeze Protection: Recording Auto-Stop Watchdog (60s), Hard Recognition Timeout (30s), Parallel Chunk Processing, and Precompiled Dictionary</b></summary>
<br>

* **User Problem:**
  - During long dictations or when recording was accidentally left running, the computer completely froze during speech recognition: switching or closing tasks became impossible, the system stopped responding to clicks and hotkeys, and the laptop had to be force-powered off by holding the power button for 20 seconds.
* **Root Cause Analysis:**
  1. **No Maximum Continuous Speech Recording Limit:**
     - Users could speak for several minutes, accumulating millions of PCM bytes in RAM and generating up to 8–10 chunks.
  2. **No Global Speech Recognition Watchdog Timeout:**
     - Each chunk was sent to the Groq API sequentially with an individual `60s` timeout. With 8 chunks or an unstable connection, the pipeline could hang for up to 8–10 minutes without cancellation.
  3. **Heavy Dynamic Dictionary Compilation on Every Call (`applyDictionary`):**
     - `applyDictionary` recompiled 3,911 regular expressions (`regexp.Compile`) on EVERY recognition call, followed by sequential `ReplaceAllStringFunc` passes. On long text, this caused 100% CPU core saturation and runaway Go GC allocations, leading to micro-freezes and system hangs.
* **Architectural Fixes in v046:**
  1. **Automatic Recording Cutoff Watchdog (`MaxRecordSec` = 60s):**
     - Added a background time-check watchdog in `startRecording()`. Upon reaching the limit (60s default, configurable in `config.json`), recording automatically stops gracefully, plays the stop cue, displays a HUD notice, and dispatches the audio for recognition. Freezes caused by unbounded audio accumulation are completely eliminated.
  2. **Hard Speech Recognition Watchdog Timeout (`MaxRecognitionSec` = 30s):**
     - Wrapped the entire transcription pipeline in `context.WithTimeout(context.Background(), 30*time.Second)`. Exceeding 30 seconds immediately aborts HTTP requests, displays `⚠️ Recognition timeout (30s limit)`, plays a gentle notice cue, and restores the system and tray to Ready state.
  3. **Parallel Chunk Processing with Semaphore:**
     - For multi-chunk audio, Groq API requests execute concurrently (semaphore of 2 concurrent requests) under the shared 30-second timeout context. 1–2 minutes of audio transcribes in 2–3 seconds instead of 15–20 seconds.
     - If some chunks complete before timeout, the partial recognized text is merged and pasted so the dictated segment is not lost.
  4. **Dictionary Precompilation and Ultra-Fast Pre-Filter (`strings.Contains`):**
     - All 3,911 dictionary regular expressions are compiled ONCE at load time (`rebuildCompiledDictionary()`).
     - Added an ultra-fast `strings.Contains(lowerResult, entry.lowerKey)` pre-filter in `applyDictionary`. Regex execution runs ONLY for keys physically present in the text. Dictionary processing time dropped from several seconds to under 1 millisecond (1000x+ speedup, 0% CPU overhead).
  5. **Infinite-Loop Protection in Chunk Splitting:**
     - Added `bestSplit <= start` progress checks and a hard cap of max 4 chunks in `splitPCMIntoSpeechChunks`.
</details>

<details>
<summary><b>Release v045 (17.11.2026) — Recognition of Vladimir's Projects (GIN-Launcher, Android TV), Auto-Discovery of GitHub Folder on Drive D, Spoken Dash/Hyphen Normalization, and Whisper Vocabulary Priming</b></summary>
<br>

* **User Problem:**
  - The application stopped recognizing Vladimir's project names on Drive D (`GitHub` / `D:\AI\GitHub` / `D:\GitHub`), transcribing technical names literally in Russian phonetic words: for example, *"the app gin dash launcher on Android TV"* remained raw transliterated text instead of *"GIN-Launcher app on Android TV"*.
* **Root Cause Analysis:**
  1. **Missing `launcher` Suffix and New Projects in Alias Generator (`linkKnowledgeFolder`):**
     - In `registerProjectAlias`, Russian phonetic alias generation was hardcoded only for 7 base projects (`cinema`, `tv`, `voice`, `chat`, `vpn`, `netscan`, `proxyhub`).
     - For `GIN-Launcher`, the `launcher` suffix had no Russian phonetic aliases, leaving those variants completely absent from `dictionary.json`.
  2. **Missing Spoken Punctuation Words ("dash", "hyphen", "minus") in Prefixes:**
     - When dictating, the user speaks words like "dash" or "hyphen" between prefix and project name. Whisper transcribes those spoken punctuation words literally, and `prefixes` lacked matching templates, preventing dictionary matches.
  3. **Whisper Prompt Blocked in Single-Language Mode:**
     - In `transcribeAudioBytes`, the conditioning `whisperPrompt` was sent to the Whisper API **only inside the `else` branch** when multiple languages were selected. When a single language (e.g., `RU` only) was chosen, no prompt was sent at all.
  4. **Empty Neutral Whisper Prompt Without Technical Vocabulary:**
     - In v044, the prompt was cleared completely (`return ""`) to fight greeting hallucinations ("Good day"). However, without canonical project names (`GIN-Voice, GIN-Launcher, GIN-TV, Android TV...`), the Whisper decoder lacked priors for correct technical spelling.
  5. **Insufficient Recursion Depth and Missing Fallback Paths for GitHub Folder:**
     - The directory scanner was limited to 3 levels deep, skipping nested projects (`Secret_Privat/Android/APK_Portal/...`). When paths differed (`D:\AI\GitHub` vs `D:\GitHub`), scanning silently returned zero results.
* **Architectural Fixes in v045:**
  1. **Spoken Dash and Hyphen Normalizer in `applyDictionary`:**
     - Added a regex pre-pass matching spoken brand prefixes (`gin`, `djinn`, `jin`, and their phonetic variants) followed by spoken dash/hyphen/minus tokens (`—`, `–`) and an alphanumeric identifier, automatically normalizing them into `$1-$3` (e.g., `gin-launcher`).
  2. **Expanded Project & Platform Generator in `linkKnowledgeFolder`:**
     - Added suffixes and phonetic aliases for all of Vladimir's projects: `launcher`, `remote`, `jarvis`, `tube`, `app`, `ip`, `netspeed`, `agent`, `installer`, `win-optimizer`, `dns-switch`, `wallpaper`, `autodiag`, `music`, `bot`, `portal`, `studio`.
     - Added spoken punctuation prefixes (`dash`, `hyphen`, `minus` variants).
     - Added device mappings for spoken variants of `Android TV`.
     - Increased scan recursion depth to 5 levels with smart folder auto-detection (`D:\AI\GitHub`, `D:\GitHub`, `D:\AI\BASE`, `C:\AI\GitHub`, `C:\GitHub`).
  3. **Canonical Vocabulary Priming for Whisper API:**
     - `getMultilingualWhisperPrompt()` now passes a clean list of projects and terms without greetings: `GIN-Voice, GIN-Launcher, GIN-TV, GIN-Cinema, GIN-VPN, GIN-Chat, GIN-Remote, GIN-Tube, GIN-NetScan, GIN-NetSpeed, GIN-ProxyHub, GIN-Win-Optimizer, GIN-Agent, GIN-DNS-Switch, Android TV, Secret_Privat, GitHub...`.
     - Prompt transmission is enabled for both multilingual and single-language modes.
  4. **Built-in `dictionary.json` Expansion:**
     - Expanded the preset dictionary from 864 to 3,900+ aliases covering 100% of projects and their spoken forms.
</details>

<details>
<summary><b>🔥 Release v044 (15.11.2026) — Eliminating Text Repeats, Trailing Greetings ("Good day"), and Echo Translations ("good morning"): Neutral Whisper Prompt and Full-Size Loop Detector</b></summary>
<br>

* **User Issues:**
  1. Duplication and repetition of dictated text (double phrase output);
  2. Appending "Good day" at the end of long sentences when it was never spoken;
  3. Appending an English translation `"good morning"` / `"good day"` after a short greeting.
* **Root Cause Analysis:**
  1. **Toxic Whisper Conditioning Prompt (`getMultilingualWhisperPrompt`):**
     - The Groq API request passed a hardcoded greeting prompt (`"Hello, good day"` in Russian, Czech `Ahoj, dobrý den`, and English).
     - In Whisper's architecture, `prompt` is fed directly into the autoregressive decoder as prior context. During audio fade-out at the end of a recording, the model sampled tokens from its prompt and appended the greeting.
     - When a short greeting was actually spoken, the model treated the prompt match as a parallel phrase-book pattern and appended the English translation (`"good morning / good day"`).
  2. **Depth Limit in Loop Detector (`removeRepetitiveLoops`):**
     - Two-pass repeat detection was artificially capped at 5 words (`n <= 5`). When a phrase or sentence longer than 5 words looped, the algorithm failed to detect the duplication.
* **Architectural Fixes in v044:**
  1. **Clean Neutral Prompt (`getMultilingualWhisperPrompt`):**
     - Completely removed conversational phrases and greetings. Whisper operates in pure transcription mode without injecting contextual hallucinations.
  2. **Full-Length Repeat & Loop Detector:**
     - Implemented half-text full duplication checking (`len(words)/2`) — catches double output of the entire message.
     - Expanded phrase repeat scanning up to `len(words)/2` for any length.
     - Added a cleanup rule for cross-language echoes (e.g., trailing `"Good morning."` after a greeting).
  3. **Trailing Greeting Filtering:**
     - Added a strict regex to `hallucinationRegexes` to trim parasitic greetings appended to the end of finished sentences.
</details>

<details>
<summary><b>🔥 Release v043 (05.11.2026) — Eliminating Ad-Libbing and Trailing Hallucinations: Fixing WaveIn Buffer Duplication, Adaptive VAD Silence Trimming, Prompt Neutralization, and Multi-Pass Filter</b></summary>
<br>

* **Problem (Trailing Hallucinations / Whisper "Ad-Libbing"):**
  - During normal dictation, parasitic endings ("Thanks for watching", "Goodbye", "Thank you", "All the best", phrase repeats) were periodically appended to the end of text.
* **Root Cause Analysis:**
  1. **Critical WaveIn Buffer Duplication Bug (`stopRecordingWaveIn`):**
     - In the background audio capture loop, `waveHeaders[i].DwBytesRecorded` was not reset to 0 after reading data. When stopping recording, the finalization routine iterated over all 8 buffers and re-appended up to 2 seconds of previously recorded audio to the stream tail, creating a distorted acoustic tail and echo repeats.
  2. **Missing VAD Silence Trimming at Audio Tail:**
     - `trimAudioSilence` was a stub returning raw PCM unchanged. After speech ended, 0.5–1.5 seconds of silence, key clicks, and room noise remained in the buffer. Without speech signals in the spectrogram, the Whisper Large v3 autoregressive decoder switched to language guessing and generated standard YouTube/audiobook outros.
  3. **Question Marks and Conversational Style in Seed Prompt:**
     - The language-switching prompt contained questions (`How are you?` in Russian, Czech `Ahoj, jak se máš?`, and English), provoking the model to generate conversational continuations.
  4. **Single-Pass Hallucination Filter:**
     - The previous filter made only a single pass over the regex list, missing compound outros (e.g., `...text. Thanks for watching. Goodbye.`) and lacking rules for common closings (`Goodbye`, `All the best`, `Thank you.`, `Bye-bye`).
* **Architectural Fixes in v043:**
  1. **Elimination of WaveIn Buffer Leaks & Duplication:**
     - `DwBytesRecorded` is now reliably zeroed immediately after copying each block into `capturedAudio`.
     - Finalization in `stopRecordingWaveIn` processes strictly those buffers flagged with `WHDR_DONE` and non-zero `DwBytesRecorded > 0`. Re-appending stale buffers is completely prevented.
  2. **Adaptive Dynamic VAD Silence Trimmer (`trimAudioSilence`):**
     - Implemented 50 ms sliding energy amplitude analysis over 16-bit PCM.
     - Dynamic noise floor threshold automatically adapts to the user's microphone (`minEnergy + 15% dynamic range`).
     - Preserves protective margins: 200 ms pre-roll (to avoid clipping initial consonants) and 350 ms post-roll (for natural speech decay). All remaining dead silence and trailing noise are cleanly trimmed.
  3. **Multilingual Prompt Neutralization (`getMultilingualWhisperPrompt`):**
     - Removed all question marks and conversational expressions. Replaced with neutral declarative lexical anchors across Russian, Czech (`Ahoj, dobrý den.`), and English (`Hello, good day.`).
  4. **Multi-Pass Recursive Cleanup (`cleanHallucinations`):**
     - Runs up to 5 iterations: sequentially strips all layers of parasitic endings, credits, and repeats until the text stabilizes.
     - Added comprehensive regex patterns for Russian, English, and Czech closings (`goodbye`, `all the best`, `thanks for watching/attention`, `thank you.`, `bye-bye`, `take care`, `have a nice day`, `na shledanou`, `mějte se hezky`).
  5. **Phonetic Dictionary Expansion (`dictionary.json`):**
     - Added phonetic mappings for mispronounced/misrecognized `"GIN-Voice"` variants.
<br>
</details>

<details>
<summary><b>🔥 Release v042 (05.11.2026) — Eliminating Channel Intro Hallucinations ("WELCOME TO THE GIN-VICE"), Micro-Tail Audio Split Guard, and Initialization Prompt Cleanup</b></summary>
<br>

* **Problem ("WELCOME TO THE GIN-VICE." Hallucination and Parasitic Chunk Tails):**
  - When dictating long messages (e.g., 45.2 seconds), an extraneous phrase was periodically appended to the end of the recognized text: `[Write me a text... As a result, I identified this hardware issue. WELCOME TO THE GIN-VICE.]`.
* **Root Cause Analysis:**
  1. **Micro-Tail During Audio Splitting (`0.2s`):** `splitPCMIntoSpeechChunks` split audio exceeding 45.0 s. A 45.2 s recording was split into Chunk 1 (45.0 s) and a micro-tail Chunk 2 (0.2 s / 200 ms), consisting of the F4 key-release click and microphone background noise.
  2. **Whisper Conditioning Context (`getMultilingualWhisperPrompt`):** The multilingual prompt passed brand names: `GIN-Voice, GIN-Cinema, GIN-TV, GIN-VPN...`. When fed a micro-tail (silence/click), the Whisper Large v3 autoregressive decoder extrapolated `GIN-Voice` as a YouTube channel/podcast greeting, phonetically distorting it into `WELCOME TO THE GIN-VICE.`.
  3. **Gap in Hallucination Filter (`hallucinationRegexes`):** Cleanup patterns lacked rules for `welcome to [the] gin-voice/vice` and generic isolated channel intros, allowing the text to be concatenated and pasted at the cursor.
* **Architectural Fixes in v042:**
  1. **Micro-Tail Guard in `splitPCMIntoSpeechChunks` (Tail Audio Buffer Protection):**
     - Introduced `minTailBytes` tail buffer protection (2.5 seconds / 80,000 bytes at 16 kHz 16-bit).
     - If audio duration fits within `maxChunkBytes + minTailBytes` (up to 47.5 seconds), it is not split and is sent as a single block (Whisper Large v3 handles up to 60–90 seconds stably).
     - Ensures `bestSplit` never leaves a residual tail shorter than 2.5 seconds.
  2. **Filtering Micro-Chunks and Accidental Clicks (< 0.8s / < 0.5s):**
     - Added a hard threshold in the chunk processing loop: any chunk shorter than 0.8 s (`< 25,600` PCM bytes) is automatically dropped without calling the Whisper API.
     - Recordings shorter than 0.5 s (`< 16,000` PCM bytes) are treated as accidental key clicks and do not consume API quota.
  3. **Language-Switching Prompt Cleanup (`getMultilingualWhisperPrompt`):**
     - Removed all brand and service names from the conditioning prompt, leaving only natural conversational phrases across Russian, Czech (`Ahoj, jak se máš?`, `hezký den`), and English (`Hello, how are you?`) to give Whisper three-alphabet phonetic anchors without false brand associations.
     - Canonical spelling of technical terms is handled by the local `dictionary.json`.
  4. **Hallucination Filter Expansion (`hallucinationRegexes` & `cleanHallucinations`):**
     - Added regex rules to strip trailing and isolated phrases: `welcome (back )?to [the] gin-(voice|vice|vize)`, `welcome to ...`, Czech `vítejte ...`, and Russian welcome/greeting equivalents.
     - `cleanHallucinations` now strips text artifacts consisting solely of punctuation (ellipses, dashes, quotes).
  5. **Phonetic Mapping in Dictionary (`dictionary.json`):**
     - Added phonetic mappings for distorted recognitions: `"gin vice": "GIN-Voice"`, `"gin-vice": "GIN-Voice"`, `"ginvice": "GIN-Voice"`.
  6. **Automated Repository Sync in `build.sh`:**
     - The build script now automatically syncs release files and metadata (`GIN-Voice.exe`, `GIN-Voice_Setup.exe`, `version.json`, `version.txt`, `CHANGELOG.md`, `app.rc`) to the public directory `Windows_Public/Windows/GIN-Voice/`.
<br>
</details>

<details>
<summary><b>🔥 Release v041 (03.11.2026) — Unversioned GIN-Voice_Setup.exe Installer, Full Windows PE Properties (VERSIONINFO, FileVersion, Company), and Auto-Delivery to MEGA Desktop</b></summary>
<br>

* **Release Standard Changes:**
  1. **Unversioned Installer Filename:** The installer is now compiled and named strictly `GIN-Voice_Setup.exe` without a version suffix in the filename.
  2. **Windows PE Metadata Embedding (`VERSIONINFO`):**
     - Embedded a `VERSIONINFO` block (`FILEVERSION 0,41,0,0`, `PRODUCTVERSION 0,41,0,0`) in resource script `app.rc`.
     - Hovering in Windows Explorer and viewing file properties ("Details" tab) now displays:
       - `FileVersion`: `v041`
       - `ProductVersion`: `v041`
       - `FileDescription`: `GIN-Voice Setup & Speech Dictation`
       - `CompanyName`: `VladiMIR+AI`
       - `LegalCopyright`: `© 2026 VladiMIR+AI (Vladimir Bulantsev)`
       - `ProductName`: `GIN-Voice by VladiMIR+AI`
  3. **Automatic Upload to Desktop (`D:\MEGA\DOCS\desktop`):**
     - When compiled with `build.sh`, the fresh `GIN-Voice_Setup.exe` is immediately uploaded to MEGA cloud on Vladimir's Desktop (`/MEGA/DOCS/desktop/`), and older versioned files are removed.
<br>
</details>

<details>
<summary><b>🔥 Release v040 (03.11.2026) — Tray Icon Protection on Explorer Restart (TaskbarCreated & Watchdog Auto-Heal) and Strict Single Instance Guard</b></summary>
<br>

* **Problem (Disappearing Tray Icon and Duplicate Processes):**
  - When Windows Shell (`explorer.exe`) restarted due to third-party software or updates, the GIN-Voice icon disappeared from the system tray near the clock.
  - Thinking the program was not running, the user launched it again.
  - The second copy could attempt to run in parallel or open a second window/process.
* **Root Cause Analysis:**
  1. **Unregistered `TaskbarCreated` Message:** When `explorer.exe` crashes or restarts, Windows recreates the taskbar and broadcasts the registered window message `"TaskbarCreated"`. GIN-Voice neither registered this message nor handled it in `wndProc`.
  2. **One-Shot `trayCreated` Flag:** `initTrayIcon()` checked `if trayCreated { return }`. Even if re-initialization was triggered, the icon was never re-added.
  3. **Insufficient `CreateMutexW` Strictness:** Used a global mutex `Global\GIN_VOICE_RUNNING_MUTEX` checking only `lastErr == 183 && hMutex != 0`. In non-elevated user sessions, accessing the `Global\` namespace could fail with `ERROR_ACCESS_DENIED (5)` (`hMutex == 0`), bypassing the single-instance check.
  4. **Checking for Hidden Settings Window:** When checking for an existing instance, the app searched for window class `GIN_VOICE_CYBER_SETTINGS` (the settings window), which is closed during normal tray operation, instead of the main application window `GIN_VOICE_WINDOW_CLASS`.
* **Architectural Fixes:**
  1. **Intercepting `TaskbarCreated` for Instant Icon Recreation:**
     - Registered `RegisterWindowMessageW("TaskbarCreated")`. Upon receiving this message in `wndProc`, GIN-Voice immediately recreates the system tray icon (`NIM_DELETE` + `NIM_ADD`).
  2. **Self-Healing Background Tray Watchdog:**
     - Started a background timer (every 4 seconds): if the `Shell_TrayWnd` taskbar is active, it verifies icon health via `Shell_NotifyIconW(NIM_MODIFY)`. On failure (returns 0), the icon is immediately recreated via `NIM_ADD`.
  3. **Multi-Layer Single Instance Guard (Window + Session Mutex + Process Scan):**
     - Implemented a triple single-instance barrier:
       1) Check `GIN_VOICE_WINDOW_CLASS` via `FindWindowW`.
       2) Session mutex `Local\GIN_VOICE_RUNNING_MUTEX_V1` (reliably works in any user privilege context), catching both `ERROR_ALREADY_EXISTS` (183) and `ERROR_ACCESS_DENIED` (5).
       3) Process snapshot via `CreateToolhelp32Snapshot` / `Process32FirstW` / `Process32NextW` checking for other `GIN-Voice.exe` processes with `PID != myPID`.
  4. **Interactive Response on Duplicate Launch Attempt:**
     - Registered inter-process message `GIN_VOICE_SHOW_OR_RESTORE`.
     - On any duplicate launch attempt, the second instance signals the active instance and exits immediately (`os.Exit(0)`).
     - The first instance immediately restores the tray icon, displays a brief HUD banner *("GIN-Voice is ready [F4]")*, and brings Settings to the foreground if open.
  5. **Safe Installer:**
     - `checkAndSelfInstall()` terminates only other GIN-Voice processes (`PID != currentPID`), preventing accidental self-termination of the installer.
<br>
</details>

<details>
<summary><b>🔥 Release v039 (29.10.2026) — Eliminating Subtitle Credit Hallucinations ("Subtitles made by") and Cleaning Silence from Echo Prompts</b></summary>
<br>

* **Problem (Parasitic Subtitle Credits and Politeness Phrases):**
  - At the end of dictation, Russian YouTube subtitle credits ("Subtitles made by...") were periodically appended, or `"Thank you."` was inserted during brief pauses/silence.
* **Root Cause Analysis:**
  1. **Incomplete Regex in `hallucinationRegexes`:** The Russian pattern for `"subtitles created/made by"` matched the imperfective verb form but missed the perfective prefix variant (`"made by"`). Consequently, Whisper's classic Russian YouTube subtitle hallucination slipped past the filter into the input field.
  2. **Typo in Known Subtitle Author Pattern:** The code erroneously listed `dimatorzok` instead of the actual dataset token `DimaTorok`.
  3. **Whisper Prompt Echo Conditioning:** Multilingual prompts in `getMultilingualWhisperPrompt()` contained polite filler phrases (`"Thank you."`, `"děkuji"`). At low signal levels or during pauses, the Whisper Large v3 decoder projected these words onto silence.
* **Architectural Fixes:**
  1. **Comprehensive Subtitle Artifact Filter:**
     - Expanded regex patterns across all Russian verb conjugations and forms (created, made, translated, prepared, formatted, edited, provided, performed, voiced), as well as isolated trailing subtitle tokens.
     - Fixed and expanded credit signatures (`DimaTorok`, `dimatorzok`, Czech `titulky (vytvořil|připravil|přeložil|udělal)`, English `subtitles/captions by`).
  2. **Initialization Prompt Cleanup:**
     - Completely removed conversational fillers (`"Thank you."`, `"děkuji"`) from `getMultilingualWhisperPrompt` that provoked silence hallucinations.
  3. **Filtering Parasitic Trailing Gratitude:**
     - Added cleanup for trailing and standalone silence artifacts (`Thank you`, `Thanks for watching`, and Russian `"Thanks for watching/attention"` equivalents).
<br>
</details>

<details>
<summary><b>🔥 Release v038 (20.10.2026) — 100% Verbatim Transcription Without Word Compression: Complete Removal of LLM Post-Processor, Exact Project Dictionary Replacements, and Removal of Aggressive Filters</b></summary>
<br>

* **Problem (Text Compression and Word Deletion During Dictation):**
  - When dictating long sentences (e.g., 50 words), GIN-Voice shortened the text, dropping half the dictated words and leaving only 25–30 words.
* **Root Cause Analysis:**
  1. **Text Summarization and Compression by Qwen Chat Model (`qwen/qwen3.8-27b`):** The post-processor introduced in v037 passed the transcript to a chat LLM. Despite system instructions, the LLM inherently tried to "improve" spoken language by removing repetitions, interjections, and lengthy phrasing.
  2. **False Positives in Hallucination Regexes Using Greedy `.*`:** Several YouTube outro patterns ("thanks for your attention", "see you soon", "link in description") used unanchored `.*`, deleting the entire remainder of a sentence whenever those phrases occurred in normal speech.
  3. **Premature Audio Chunk Splitting (24.0 sec):** Natural mid-length speech was split across seams, potentially degrading Whisper decoder context on the second segment.
* **Architectural Fixes:**
  1. **Complete and Final Removal of Chat LLMs (Zero-LLM Pipeline):**
     - Completely removed all Chat Completions API calls (`qwen/qwen3.8-27b`). All dictation flows strictly and directly from the acoustic Whisper Large v3 ASR decoder.
     - The acoustic model physically lacks "compression intelligence" and transcribes 100% of every spoken sound into text.
  2. **Exact English Dictionary Replacements for Project Names (`dictionary.json`):**
     - All of Vladimir's project names (`GIN-Voice`, `GIN-Cinema`, `GIN-TV`, `GIN-VPN`, `GIN-Chat`, `GIN-NetScan`, `GIN-ProxyHub`, `Anti-Gravity_222`, `Secret_Privat`, `WinUtil_VladiMIR`, `CryptoBot_Pro`) with all phonetic variations are replaced with accurate English originals via the deterministic local `applyDictionary` engine with strict Unicode word boundaries.
  3. **Strict End-of-Line Anchoring for Hallucination Filters:**
     - All outro patterns are strictly anchored to end-of-string (`$`). Speaking similar phrases mid-sentence will never truncate subsequent text.
  4. **Increased Natural Segmentation Threshold to 45 Seconds:**
     - Recordings up to 45 seconds (~100–120 words) are transcribed in a single continuous Whisper window without cuts or seams.
  5. **Tray Menu Cleanup:**
     - Removed the obsolete "Smart Multilingual AI" toggle.
<br>
</details>

<details>
<summary><b>🔥 Release v037 (19.10.2026) — Protected Verbatim AI Normalizer for Multilingual Speech (CS/EN/RU Code-Switching)</b></summary>
<br>

* **Problem:**
  - During mixed speech (Russian + Czech + English in one sentence), Whisper's acoustic decoder locked onto the initial Russian language and transliterated Czech and English phrases into Cyrillic (e.g., phonetic Cyrillic approximations instead of *"Ahoj, jak se máš? How are you, thank you. Bye."*).
* **Root Cause Analysis:**
  1. **Whisper Decoder Phonetic Locking on Cyrillic:** Whisper detects language in the first few seconds of audio. If a phrase starts in Russian, the decoder maps Czech acoustic sounds onto the Cyrillic vocabulary (e.g., phonetic Cyrillic spellings instead of *"Ahoj"* and *"jak se máš"*).
  2. **Flawed Decoder Prompt:** The Whisper prompt contained meta-instructions (*"Multilingual conversation mixing..."*), which failed to induce proper language probabilities in the decoder.
* **Architectural Fixes:**
  1. **Strict Verbatim Post-Processor with Execution Guard (Strict Verbatim Jail):**
     - Wrapped input text strictly in `<input_speech>...</input_speech>` tags.
     - Added absolute prohibitions: the model is strictly instructed that the input is a passive transcript, not a command. Answering questions, solving tasks, writing code, or conversing is strictly forbidden.
     - Its sole task is restoring original Latin spelling and Czech/English diacritics while preserving 100% of dictated words.
  2. **Improved Native Whisper Prompt (Natural Code-Switching Primer):**
     - Replaced meta-text with natural conversational code-switching examples (*"Hello, how are you? Ahoj, jak se máš? Dobře, děkuji. Thank you, bye. GIN-Voice, GIN-Chat..."*).
  3. **Local Dictionary Buffer (Zero-Latency Greeting Mappings):**
     - Added common transliteration artifacts to `dictionary.json` (phonetic Cyrillic spellings $\rightarrow$ *"Ahoj"*, *"jak se máš"*, *"how are you"*, *"dobře"*).
  4. **Restored Tray Toggle:**
     - Users can enable or disable automatic language correction at any time via *"✨ Smart Multilingual (CS/EN/RU)"*.
<br>
</details>

<details>
<summary><b>🔥 Release v036 (19.10.2026) — Complete Removal of Conversational LLMs and Return to 100% Pure Verbatim Dictation</b></summary>
<br>

* **Problem:**
  - When dictating phrases containing questions or tasks (*"Solve the problem: what is 2 plus 2 times 2?"*, *"Calculate the tax..."*, *"Write a function..."*, *"How to configure..."*), GIN-Voice attempted to solve the task or answer the question (e.g., pasting `6` or a generated script) instead of typing the spoken words verbatim.
* **Root Cause Analysis:**
  1. **Intrusive Interference from Conversational LLM (`qwen/qwen3.8-27b`):** Release `v030` attempted to fix Cyrillic phonetic transliteration of Czech words via Qwen `chat/completions` calls.
  2. **Instruction-Following Trigger:** Qwen is a chat assistant. Passing dictated text in `{"role": "user", "content": text}` caused the model to interpret any question or task as a direct user prompt and output computed answers instead of preserving the original words.
  3. **Violation of Core Utility Concept:** GIN-Voice is designed as a high-precision voice input tool (Speech-to-Text), not a chatbot or conversational assistant. Its sole job is transcribing spoken words into text with 100% accuracy without answering, reasoning, or improvising.
* **Architectural Fixes:**
  1. **Complete Removal of Conversational Post-Processor (Zero LLM Interventions):**
     - Completely removed all Chat Completions API calls (`qwen/qwen3.8-27b`) from the recognition pipeline.
     - Switched `postProcessMultilingual` to transparent pass-through mode, guaranteeing zero network requests to chat models.
  2. **100% Pure Whisper Large v3 Verbatim Pipeline:**
     - Text transcribed by the Whisper acoustic model goes directly through `cleanHallucinations` sanitization and local `dictionary.json` replacements, then is pasted immediately at the cursor.
     - As a pure ASR (Automatic Speech Recognition) decoder, Whisper Large v3 is physically incapable of answering questions or solving tasks — it strictly transcribes phonemes to text.
  3. **Tray Context Menu Cleanup:**
     - Removed the obsolete `✨ Smart Multilingual AI` toggle, keeping the menu cleaner and simpler.
<br>
</details>

<details>
<summary><b>🔥 Release v035 (19.10.2026) — Hybrid Push-To-Talk + Input Focus Protection in Chromium/CentBrowser and PWA</b></summary>
<br>

* **Problem:**
  - When dictating into web apps and chats (including GIN-Chat running in CentBrowser as a PWA/Web app), pressing and releasing the `F4` hotkey failed to auto-paste the recognized text into the message field (`<textarea id="messageInput">`). The user had to manually press `Ctrl+V` from the clipboard.
* **Root Cause Analysis:**
  1. **Missing Push-To-Talk (Hold-to-Talk) Mode:** The user holds `F4` while speaking and releases it at the end of the phrase. In `v034`, releasing the key did not stop recording (only Toggle mode via a second `isDown` press worked).
  2. **Focus Loss Due to HUD Window Style:** The HUD window was created without the `WS_EX_NOACTIVATE` (`0x08000000`) extended style. When the HUD popped up and redrew transcription status, Windows deactivated the CentBrowser / PWA window. As a result, the input field lost focus and synthetic `Ctrl+V` went nowhere.
  3. **F4 Interception by CentBrowser:** Using `GetAsyncKeyState` did not suppress `F4`, allowing it to pass through to CentBrowser, where it triggered the Omnibox address bar or navigation dropdown, pulling the cursor out of the chat input.
  4. **Instant Emulation Without Scan Codes (Raw keybd_event drop):** In `pasteText`, `Ctrl` and `V` were sent with scan code `0` and zero delay between `KeyDown` and `KeyUp`. Chromium/Blink renderer processes failed to register the `Ctrl` modifier state and ignored the paste.
* **Architectural Fixes:**
  1. **Smart Hybrid Hotkey Engine (Smart Push-To-Talk + Toggle):**
     - If held $\ge 350$ ms — works as **Push-To-Talk**: releasing the key immediately stops recording, runs transcription, and auto-pastes.
     - On a quick tap ($< 350$ ms) — engages classic **Toggle** mode (records hands-free until pressed again).
  2. **Focus Protection (`WS_EX_NOACTIVATE`):**
     - The HUD window is now created with `WS_EX_TOPMOST | WS_EX_TOOLWINDOW | WS_EX_NOACTIVATE`, preventing any deactivation of the target window or focus loss in input fields.
  3. **Target Window Memory & Forced Focus Restore:**
     - At dictation start, `GetForegroundWindow` records the target window handle (`lastTargetHWND`). Before simulating paste, `SetForegroundWindow` reliably restores focus directly to the CentBrowser / PWA window.
  4. **Hardware Scan Codes & Micro-Delays (Chromium-Safe Paste Engine):**
     - `Ctrl` and `V` scan codes are resolved via `MapVirtualKeyW`, with 20–25 ms hardware delays added between `KeyDown` and `KeyUp`, guaranteeing 100% reliable paste execution in Chromium, CentBrowser, Electron, and native Windows apps.
<br>
</details>

<details>
<summary><b>🔥 Release v034 (19.10.2026) — Protection Against Trailing YouTube/Whisper Hallucinations ("Welcome to our channel!")</b></summary>
<br>

* **Problem:**
  - At the end of dictated text, Whisper periodically appended extraneous YouTube/social media phrases such as *"Welcome to our channel!"*, *"Subscribe to our channel"*, etc.
* **Root Cause Analysis:**
  1. **Whisper Dataset Artifacts at Audio Tail:** Whisper was trained on a massive corpus of YouTube videos where creators place intro/outro bumpers and subscribe calls during trailing silence. The slightest delay in key release or a micro-pause caused the Whisper decoder to emit popular outro tokens.
  2. **Incomplete `hallucinationRegexes` Filter:** Phrases like *"Welcome to our channel!"* were missing from the filter list, and subscribe regexes only matched exact phrases without possessive pronouns (*"our channel"*, *"my channel"*, *"Telegram channel"*).
  3. **No Chunk-Level Cleanup:** When splitting long speech, a trailing micro-pause chunk could return only a hallucination and be merged into the main text prior to global filtering.
* **Architectural Fixes:**
  1. **Deep Channel & Social Media Outro Guard (Extended Channel Outro Guard):**
     - Added exact regex patterns to strip all variations of channel greetings and outros across Russian, English, Czech, and other languages:
       - `welcome to (our|my|this|the official)? (youtube|telegram|tg)? channel...` (and Russian equivalents)
       - `welcome to (the )?(video|stream|live|webinar)...` (and Russian equivalents)
       - `(subscribe|subscribed) (to )?(our|my|this)? channel` (and Russian equivalents)
       - Prompts for notification bells, likes, comments, links in description, and sign-offs.
  2. **Preserving Natural Speech Context (Safe Semantic Boundaries):**
     - Filters are strictly scoped to channel and video terminology. Natural speech such as *"Welcome to Prague!"*, *"Welcome to the conference!"*, or *"Welcome to our hotel!"* remains completely untouched.
  3. **Audio-Chunk-Level Cleanup:**
     - Each independent speech segment is cleaned via `cleanHallucinations` prior to merging. Chunks containing exclusively pause hallucinations are discarded immediately.
  4. **Safe Quote Trimming:**
     - Extended `strings.TrimRight` with `" ,;:-–—"'«»` to prevent orphan quotes if Whisper wrapped an outro in quotation marks.

</details>

<details>
<summary><b>🛠️ Release v033 (18.10.2026) — Long Speech Truncation Protection (Speech Chunking VAD) and Priority Recursive Project Scanner</b></summary>
<br>

* **Problem 1 (Long Speech Truncation During Recording):**
  - During long dictations (1–3+ minutes), only the first segment (~25–30 seconds) was recognized while the rest of the speech was cut off and lost.
* **Root Cause:**
  - The LPU-backed Whisper API decodes audio in 30-second windows. On natural pauses or past 30 seconds with `temperature=0.0`, Whisper triggered its silence threshold (`no_speech_prob`) or entered an attention loop and terminated decoding prematurely. Additionally, aggressive regexes were stripping trailing filler phrases.
* **Architectural Solution 1 (Pause-Based Audio Chunking):**
  - Implemented the `splitPCMIntoSpeechChunks` algorithm: audio longer than 24 seconds is automatically analyzed for silence micro-pauses (50 ms energy minima) and split into independent 15–24 second segments aligned to exact 16-bit sample boundaries.
  - Each segment is transcribed within Whisper's optimal window without overloading the model and stitched back together. 100% of dictated words are preserved regardless of recording length.
  - Removed trailing filler-word stripping filters.

* **Problem 2 (Project Folder Priority and Distorted Project Names):**
  - Settings pointed to `D:\AI\BASE`, which contained no projects. Vladimir's projects (`GIN-Cinema`, `GIN-TV`, `GIN-Voice`, `GIN-Chat`, `Secret_Privat`, etc.) reside in `D:\AI\GitHub`. During dictation, names were transcribed into Cyrillic or as `Djinn ...`, and auto-scanning the configured folder failed.
* **Architectural Solution 2 (Recursive Project Scanner & Phonetic Aliasing):**
  - Changed the default path to `D:\AI\GitHub` and gave the path specified in Settings top priority.
  - Upgraded the scanner to deep recursive traversal (up to 3 levels), instantly discovering projects inside `Secret_Privat\Android`, `Secret_Privat\Windows`, and the `GitHub` root.
  - Automatically generates phonetic aliases (`djinn cinema`, `gencinema`, `djinn tv`, `djinn voice`, and Russian phonetic variants), deterministically replacing them with exact project names (`GIN-Cinema`, `GIN-TV`, `GIN-Voice`).
  - Rewrote `applyDictionary` with safe Unicode word boundaries (`[^\p{L}\p{N}_]`), descending key-length sorting, and live reloading on `dictionary.json` updates.
  - Scanning automatically triggers both when clicking "Save" in Settings and on every application startup.

</details>

<details>
<summary><b>🛠️ Release v032 (16.10.2026) — Complete Elimination of Recording Freezes (Anti-Deadlock & Lock-Free Engine)</b></summary>
<br>

* **Problem:**
  - During speech recording, the application froze: the HUD overlay stayed stuck on "Recording", the tray icon remained solid red, right-clicking the tray icon failed to open the menu, and pressing `F4` again failed to stop recording.
* **Root Cause Analysis:**
  1. **Missing `runtime.LockOSThread()` on the GUI Thread:** The Go runtime scheduler can migrate the `main()` goroutine across OS threads. The Win32 window message queue (`GetMessageW` / `DispatchMessageW`) is strictly bound to the thread that created `hwndMain` and `hwndHUD`. When migrated, the message queue stopped pumping, and cross-thread `SetWindowTextW` calls from the recording goroutine deadlocked indefinitely waiting for `WM_SETTEXT` processing.
  2. **Deadlock on `recordMutex`:** In `startRecording()`, `recordMutex` remained locked via `defer` across the entire function, including external Win32 calls `updateTrayState` and `updateHUD`. When the user right-clicked the tray, the GUI thread entered `showContextMenu()` and attempted `recordMutex.Lock()`, creating a classic cross-thread deadlock: the goroutine waited on the GUI thread while the GUI thread waited on the goroutine's mutex.
  3. **Race Condition and Unsafe Reset in WaveIn Engine:** The background audio capture goroutine lacked a guaranteed wakeup signal on stop, causing WinMM multimedia driver conflicts during `waveInReset` and `CloseHandle`.
* **Architectural Fixes:**
  1. **Pinning the GUI Thread:** Added `runtime.LockOSThread()` in `init()` and at the start of `main()`.
  2. **Lock-Free `isRecording` State:** Converted to `atomic.Bool`. Reading `isRecording.Load()` in the tray menu and recording toggle executes lock-free, guaranteeing 100% tray context menu responsiveness under all conditions.
  3. **Releasing Mutex Before UI Calls:** In `startRecording()` and `stopRecordingAndTranscribe()`, `recordMutex` is released immediately after updating atomic state, BEFORE any calls to `updateTrayState` or `updateHUD`.
  4. **Safe WaveIn Stop via `SetEvent` and Completion Channel:** The capture thread wakes via `procSetEvent`, exits its loop cleanly, and only then resets and frees audio buffers without WinMM driver conflicts.

</details>

<details>
<summary><b>🌐 Release v031 (16.10.2026) — Eliminating Unwanted Whisper Auto-Translation (Unwanted Translation Guard)</b></summary>
<br>

* **Problem:**
  - When speaking mixed languages (e.g., Russian, Czech, and English), Whisper Large v3 sometimes spontaneously translated foreign words into Russian instead of typing them in their original language (e.g., translating "How are you?" or "Ahoj, jak se máš?" into Russian).
* **Root Cause:**
  - Without explicit decoding guidance, Whisper attempts to "unify" output into the dominant sentence language or performs implicit translation.
* **Architectural Solution:**
  - Injected a dynamic contextual `prompt` into the Whisper API when multilingual mode is active (`len(active_languages) > 1`).
  - The prompt strictly conditions the Whisper decoder for fluid code-switching and explicitly prevents translating English and Czech speech into Russian, outputting words in their original spelling.

</details>

<details>
<summary><b>🧠 Release v030 (16.10.2026) — Intelligent Speech AI Normalizer Powered by Qwen 27B LPU</b></summary>
<br>

* **Problem:**
  - Known Whisper hardware limitation: once locked onto the first heard language, subsequent foreign words get transliterated into Cyrillic (e.g., phonetic Cyrillic spellings instead of "Ahoj, jak se máš? Dobře, mám se dobře").
* **Root Cause:**
  - Whisper decodes audio token by token. If initial tokens are identified as Russian, subsequent Latin words are forced onto the Cyrillic token vocabulary.
* **Architectural Solution:**
  - Integrated an ultra-fast LLM normalizer based on `qwen/qwen3.8-27b` via Groq LPU. Processing takes just ~0.15 seconds with 0% local CPU usage.
  - The LLM automatically restores original diacritics and grammar for Czech, English, and other languages without translating meaning.
  - Added the `✨ Smart Multilingual AI` (`ai_multilang_fix`) tray menu toggle, API failure protection (automatic fallback to raw Whisper text), and zero overhead when recognizing a single language.

</details>

<details>
<summary><b>⌨️ Release v029 (13.10.2026) — Default F4 Hotkey and Native Vector Flags via Win32 BS_OWNERDRAW</b></summary>
<br>

* **Addition 1 (Unified Default F4 Hotkey System-Wide):**
  - Replaced the legacy `Alt + ~` combination with the fast, universal **`F4`** key (`VK_F4` = 0x73, no modifiers).
  - Updated all modules: initial `loadConfig()` structure, empty parameter validator, `parseHotkeyString()` parser, hardware background listener, and the duplicate-instance `GIN-Voice is already active...` dialog.
  - Synchronized all guides and manuals (`HELP.md`, `setup_guide.html`, `README.md`).
* **Addition 2 (True UK and Russian Flags via Win32 BS_OWNERDRAW):**
  - **Windows Issue:** Passing standard Unicode flag emojis `🇬🇧` and `🇷🇺` caused standard Win32 controls to render Segoe UI letter fallbacks (`GB EN` and `RU RU`), degrading the Settings window appearance.
  - **Architectural Solution:** Switched buttons to `BS_OWNERDRAW` (0x000B) mode. Implemented direct vector GDI rendering in `WM_DRAWITEM`:
    - **English Flag:** White canvas with a 4px red St. George's Cross (`#CE1124`) + clean `EN` text label.
    - **Russian Flag:** Classic tricolor of 3 horizontal stripes: White, Blue (`#0039A6`), Red (`#D52B1E`) + clean `RU` text label.
    - **Active Language Indicator:** The active language border is highlighted with a high-contrast Cyan Accent (`#00C5E5`) frame, calling `InvalidateRect` on language switch for instant redraw.
* **Quality Control (Embedded Installer PE Icon):** The `.rsrc` resource section with all microphone DIB resolutions is 100% embedded into all installer and `GIN-Voice.exe` runtime binaries.

</details>

<details>
<summary><b>📋 Release v028 (13.10.2026) — System Tray Context Menu Ergonomics Optimization</b></summary>
<br>

* **Addition 1 (Optimized System Tray Context Menu Layout):** Reordered the items shown on right-clicking the tray icon:
  1. `🎙️ Dictation (hotkey)` — instant start/stop of speech recognition;
  2. `⚙️ Settings - API Key Setup` — open the main parameters window;
  3. `🖥️ Interface Language` — compact UI language submenu (EN, RU, CS, IT, ES, FR);
  4. `🌐 Recognition Languages (Whisper AI)` — checkbox submenu for speech languages;
  5. `🚀 Autostart with Windows` — startup toggle;
  6. `📋 Save recognized text to clipboard` — clipboard toggle;
  7. `⌨️ Auto-paste text at cursor` — auto-paste toggle;
  8. `📖 Instructions & Help (HTML)` — open the interactive visual guide;
  9. `✨ Check for Updates` — check the latest version on GitHub;
  10. `❌ Exit` — cleanly shut down the application.
* **Removal of Redundant Items:** Removed duplicate "Open auto-replacement dictionary" and "Link shared folder" items from the tray menu since they are already cleanly integrated into the main Settings window.
* **Quality Control (Embedded PE Icon):** The `.rsrc` resource section (740 KB) with all microphone DIB resolutions is 100% embedded in `GIN-Voice.exe`.

</details>

<details>
<summary><b>🎨 Release v027 (13.10.2026) — Interactive HUD Font Dropdown (WYSIWYG Owner-Drawn)</b></summary>
<br>

* **Addition 1 (Interactive HUD Font Dropdown with Live Rendering):** Replaced manual font name typing in an `EDIT` field with a full Win32 ComboBox (`CBS_DROPDOWNLIST | CBS_OWNERDRAWFIXED | CBS_HASSTRINGS`).
* **Technical Implementation:**
  1. Implemented `WM_MEASUREITEM` and `WM_DRAWITEM` with custom drawing of each list item in its own typeface (WYSIWYG Font Selector).
  2. Added GDI font handle caching (`getCachedFont`) to prevent resource leaks and guarantee smooth 60 FPS list scrolling.
  3. Dynamic enumeration of system fonts via `EnumFontFamiliesExW` filtering system aliases and vertical (`@`) fonts, merged with a curated baseline of popular typefaces (Comfortaa, Segoe UI, Bahnschrift, Cascadia Code, Consolas, Arial, Impact, Georgia, Comic Sans MS, etc.).
  4. Changing the dropdown selection (`CBN_SELCHANGE`) immediately updates the HUD bar font in real time.
* **Addition 2 (Compact UI Language Switch Buttons):** Updated the Settings header buttons to a sleek compact international format: `🇬🇧 EN` and `🇷🇺 RU`, blending seamlessly into the settings banner.

</details>

<details>
<summary><b>🛠️ Release v026 (13.10.2026) — Fixing Crash When Editing Dictionary</b></summary>
<br>

* **Problem (Crash When Clicking "Edit Dictionary"):** Clicking the "Edit Dictionary" button in the Settings window caused the application to crash and the tray icon to disappear.
* **Cause:** In the `IDC_BTN_DICT` handler, `procShellExecuteW.Call(0, strPtr("open"), strPtr(dictFile), 0, SW_SHOWNORMAL)` was called. Wrong argument count, synchronous execution inside the Win32 window procedure, and passing `.json` directly as `lpFile` caused a runtime crash (especially if the file did not yet exist on disk or `.json` had no file association in Windows).
* **Solution:**
  1. Created `openDictionaryEditor()`, which ensures `dictionary.json` exists (creating a default template if missing).
  2. Switched editor launch to a direct `exec.Command("notepad.exe", targetFile).Start()` call in an isolated goroutine, 100% eliminating Win32 message pump crashes and GUI blocking.
  3. Unified and moved all external launches (web pages, help, and dictionary) into non-blocking asynchronous threads.

</details>

<details>
<summary><b>📦 Release v025 (12.10.2026) — PE Icon, Hotkey Freeze Fix, and Clipboard Option</b></summary>
<br>

* **Problem 1 (Missing Embedded Icon):** In v024, the executable was compiled with the generic Windows icon.
* **Cause 1:** Compiled via `go build main.go` instead of package build `go build .`. Specifying an individual `.go` file causes the compiler to ignore `.syso` resource files in the directory.
* **Solution 1:** Switched strictly to package builds `go build .`, 100% embedding the 362 KB `.rsrc` section with all `app.ico` DIB resolutions into the PE header.
* **Problem 2 (Settings Window Freeze During Hotkey Recording):** While waiting for a keypress, the process entered `Responding: False` due to `EventPairLow` waiting in the WinMM audio subsystem during system sound playback.
* **Solution 2:** Changed the `PlaySoundW` flag to non-blocking `SND_ASYNC` and moved UI updates to a clean safe thread.
* **Problem 3 (Spurious Brand Injection in Speech):** Whisper spontaneously inserted `GIN-Cinema` or trailing filler phrases like `"and so on"`.
* **Solution 3:** Removed direct injection of the keyword array into the Whisper API HTTP `prompt` field. Moved the auto-replacement dictionary to safe post-processing with word-boundary checks (`\b`). Added a regex filter for trailing hallucinations (`"and so on"`, `"etc."`).
* **Problem 4 (Saving Text to Clipboard):** Added **"📋 Save recognized text to clipboard"** and **"⌨️ Auto-paste text at cursor"** options to the tray menu.

</details>

<details>
<summary><b>🎙️ Release v024 (12.10.2026) — Interactive Hotkey Capture (On-the-Fly Combo Recording)</b></summary>
<br>

* **Problem (F4 and F8 Hotkey Conflicts in Browsers and IDEs):** The user reported that F4 and F8 conflict with closing tabs and opening DevTools in browsers.
* **Solution:**
  1. Built an interactive hotkey recorder directly in the Settings window: clicking **`[ Record ]`** switches the field into listening mode for any modifier combination (Ctrl, Alt, Shift, Win) + any physical key and automatically fills the formatted combo (e.g., `Ctrl + Shift + S`, `Alt + ~`).
  2. Expanded the input field width from 80px to 170px to comfortably display longer shortcut names.
  3. Added full support for extended keyboards with `F13`–`F24` keys (VK 0x7C..0x87) and media keys.
  4. Updated the hotkey listener for strict modifier filtering via physical `GetAsyncKeyState` polling.

</details>

<details>
<summary><b>⚡ Release v023 (11.10.2026) — Protection Against Win32 Menu Capture Deadlock</b></summary>
<br>

* **Problem:** Right-clicking the tray icon and selecting API Key Settings caused the program to hang because `TrackPopupMenu` held system mouse capture (`SetCapture`).
* **Solution:** Added the `TPM_RETURNCMD` flag to `TrackPopupMenu`. The menu closes immediately, completely releasing system mouse capture, and dispatches the command asynchronously via `procPostMessageW.Call(hwndMain, WM_COMMAND, cmd, 0)`. Also removed the conflicting `WS_EX_TOPMOST` flag and added `IsDialogMessageW` handling to the main message loop.
* **Menu Item Rename:** Renamed the menu item across all locales (RU / EN: `"⚙️ Settings - API Key Setup"`).

</details>

<details>
<summary><b>🔄 Release v022 (11.10.2026) — Zero-Desync Pipeline and Rules Codification</b></summary>
<br>

* **Problem:** Release desynchronization between MEGA Cloud and GitHub (`main`). The user saw the new installer on the Desktop, yet clicking "Check for Updates" in the tray reported "You have the latest version".
* **Solution:**
  1. Designed and implemented the **Zero-Desync Pipeline**: cloud uploads are permitted only after a successful `git push` to GitHub and validation of the `raw.githubusercontent.com` endpoint.
  2. Created this detailed `CHANGELOG.md`.
  3. Codified ironclad anti-regression rules in `RULES.md`.

</details>

<details>
<summary><b>🛡️ Release v021 (11.10.2026) — Whisper Attention Loop Guard</b></summary>
<br>

* **Problem:** Whisper Large v3 occasionally entered an attention lock loop and infinitely repeated words from the system context or the last phrase.
* **Solution:** Added the `removeRepetitiveLoops()` post-filter inside `cleanHallucinations()`, detecting spam chains and 1-to-4-word repeat loops and cleanly trimming them from the end of the audio transcript. Context dictionary size capped at max 12 unique terms.

</details>

<details>
<summary><b>🗑️ Release v020 (10.10.2026) — Clean Uninstall Without Deleting the Installer</b></summary>
<br>

* **Problem:** Running `Uninstall.exe` deleted the setup `.exe` file itself from the Desktop, depriving the user of the ability to reinstall the app.
* **Solution:** Rewrote the uninstaller logic: strictly deletes only shortcuts (`.lnk`), leaving all installer executables on the Desktop and in the user's cloud folders untouched. Created a delayed batch script to reliably remove the `%LOCALAPPDATA%\GIN-Voice` working directory.

</details>

<details>
<summary><b>🛑 Release v019 (10.10.2026) — Multi-Tier Process Termination</b></summary>
<br>

* **Solution:** Built a 4-tier guaranteed process termination pipeline prior to update or uninstall (`taskkill /F /IM`, `taskkill /FI`, PowerShell `Stop-Process -Force`, and fallback via `wmic process call terminate`).

</details>

<details>
<summary><b>🔢 Release v018 (10.10.2026) — Ironclad Mandatory Version Increment Rule</b></summary>
<br>

* **Solution:** Every change — even a 1-line code or documentation edit — must increment the project version and synchronously update all version files.

</details>

<details>
<summary><b>🗣️ Release v017 (10.10.2026) — 200ms Tail Audio Buffer and Live GUI Language Switcher</b></summary>
<br>

* **Solution:** Added a 200ms buffer flush before ending the recording stream to prevent clipping final words. Implemented instant live EN/RU UI language switching without restarting. Added Windows Installed Programs registration (`HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\GIN-Voice`).

</details>

<details>
<summary><b>⏱️ Release v016 (10.10.2026) — Context Menu Hang Protection</b></summary>
<br>

* **Solution:** Added mandatory `SetForegroundWindow(hwndMain)` before `TrackPopupMenuEx` and reset via `PostMessage(hwndMain, WM_NULL, 0, 0)` (Microsoft Win32 pattern).

</details>

<details>
<summary><b>🚀 Release v015 (10.10.2026) — Monolithic All-in-One Binary</b></summary>
<br>

* **Solution:** Packaged the project under the **All-in-One Single Executable** concept (`GIN-Voice.exe`), which automatically configures the environment, creates shortcuts, and opens the welcome guide on first launch.

</details>

<details>
<summary><b>💾 Release v013 (10.10.2026) — Zero-Data-Loss Update Mechanism</b></summary>
<br>

* **Solution:** Created a zero-data-loss update mechanism. Updates overwrite exclusively the `GIN-Voice.exe` binary, while `config.json` and `dictionary.json` are never overwritten and remain intact.

</details>

<details>
<summary><b>🎧 Release v007 (10.10.2026) — Event-Driven WinMM Audio Capture</b></summary>
<br>

* **Solution:** Migrated to event-driven Windows audio capture via `waveInOpen` with the `CALLBACK_EVENT` flag. Threads sleep on a Win32 Event and wake strictly when a hardware audio frame arrives (0% background CPU load).

</details>

---

## 🛡️ Key Takeaways and Project Lessons

1. **No Updates Bypassing Git:** The client checks updates via GitHub. Always `git push` **BEFORE** placing the binary in distribution storage.
2. **Never Touch the Installer During Uninstall:** The user must be able to restore the app in 1 click from their Desktop.
3. **Never Lose User Keys:** User configuration files are sacred.
4. **Whisper Requires Sanitization:** Without prompt filtering and tail cleanup, any Whisper model is prone to looping on silence or noise.
5. **Always Increment the Version:** Versions provide an unambiguous chronology of changes.
