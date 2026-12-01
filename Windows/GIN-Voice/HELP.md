# 🎙️ GIN-Voice [v047] — User Guide & Personalization Help

> **Product:** GIN-Voice by VladiMIR+AI  
> **Target OS:** Windows 10 / 11 (64-bit)  
> **Engine:** Ultra-Fast Multilingual Speech AI (Whisper Large v3)  

---

## ⚡ 1. Quick Start

1. **Default Hotkey:** `[ F4 ]` (supports 2 operating modes):
   * **Push-To-Talk Mode (Hold):** Hold down `F4` and speak your message. As soon as you **release `F4`**, recording stops immediately, the speech is transcribed, and the text is pasted at your cursor!
   * **Toggle Mode (Click):** Press `F4` once — recording starts (a sound cue plays). Speak freely. Press `F4` a second time — recording stops and the text is pasted.
2. **System Tray Icon (bottom-right near the clock):**
   * **Right-click** the `GIN-Voice` microphone icon to access the Control Center, select languages, and check for updates.

---

## 🎨 2. Customizing HUD Bar Fonts (HUD Font)

In the Settings window, an interactive **🎨 HUD Font** dropdown list with live rendering is available:
* **WYSIWYG preview directly in the list:** Each font is rendered in its exact typeface and style.
* **Automatic font scanning:** The list dynamically reads all fonts installed on your Windows system (via the Win32 API) and also highlights top typefaces:
  * **Comfortaa (default)** — An elegant, rounded, light futuristic font.
  * **Segoe UI / Segoe UI Variable** — The signature smooth interface style of Windows 11.
  * **Bahnschrift / Cascadia Code / Consolas** — Crisp geometric and monospace options.
  * **Impact / Georgia / Arial / Comic Sans MS** — Expressive accent styles for every taste.
* **Instant feedback:** Selecting a font from the list immediately updates the HUD bar display!

---

## 🌐 3. Language Selection

A selection of 18 languages is available in the tray menu and Settings window:
1. **English** — enabled by default.
2. **Czech** — second in the list (check the box for Czech speech).
3. **Russian** — third in the list (check the box for Russian speech).
4. Other languages (German, French, Spanish, Ukrainian, Italian, Polish, Chinese, Japanese, etc.).

> [!TIP]
> **Multilingual Mode:** If you speak one language and insert English or Czech words, check the boxes for all languages you use! The Whisper Large v3 neural network automatically detects code-switching on the fly without errors.

---

## 📖 4. Personal Dictionary (`dictionary.json`)

GIN-Voice automatically replaces spoken terms with the exact names of your repositories and projects!

To add new words:
1. In the tray menu, click **Open Dictionary** (the `dictionary.json` file will open).
2. Add mappings in the following format:
   ```json
   {
     "jean cinema": "GinCinema",
     "jean tv": "GinTV",
     "jean netscan": "GinNetScan",
     "secret private": "Secret_Privat",
     "new word": "CorrectSpelling"
   }
   ```
3. Save the file. Changes take effect immediately!

---

## 📂 5. Linking a Knowledge Base Folder (Link AI Folder)

You can automatically populate the dictionary with the names of all your repositories and projects:
* Select **Link Shared Knowledge Base Folder...** in the tray menu or specify the path in the Settings window. The utility will scan the directories and add all project names to the neural network prompts and auto-replacement dictionary.

---

## 🔑 6. API Key Setup (Groq Whisper)

The free Groq API is used for instant speech recognition in **~0.3 seconds**:
1. Get a free API key in 1 minute: [https://console.groq.com/keys ↗](https://console.groq.com/keys)
2. Paste your key in the GIN-Voice Settings window and click **"💾 Save & Apply"**.
3. The application will confirm saving with a popup notification and a tray tooltip.

---

*GIN-Voice by VladiMIR+AI | GitHub: [Windows_Public / GIN-Voice ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-Voice)*
