# 🪐 Unified Rules and Standards Compendium: Antigravity (Universal Master Rules)

> **Repository:** [Secret_Privat ↗](https://github.com/GinCz/Secret_Privat)  
> **Path in Repository:** `AI/Antigravity/RULES.md`  
> **Single Canonical Folder:** `AI/Antigravity/` (for all Antigravity agents without exception)  
> **Local Working Directories:**  
> - **Windows (Home PC):** `D:\AI\` (sandbox `D:\AI\GEMINI\`, Git `D:\AI\GitHub\`)  
> - **Linux Servers (DE-222, Oracle-49, Oracle-1/230):** `/root/Secret_Privat/AI/Antigravity/` (aliases/symlinks: `/AI`, `/root/.AI`, `/root/AI`)  
> * **Knowledge & Data Base (BASE):** Located strictly inside the GitHub directory: [GitHub: BASE ↗](https://github.com/GinCz/BASE) (`/root/AI/GitHub/BASE/` on Linux / `D:\AI\GitHub\BASE\` on Windows). Local shortcuts, symlinks, and NTFS junctions in the root `AI/` directory are strictly prohibited — direct access only via the canonical path in `GitHub/BASE/`.  
> **Owner:** Vladimir Bulantsev ([GinCz ↗](https://github.com/GinCz/)) | **GitHub Main Page:** [https://github.com/GinCz/](https://github.com/GinCz/)  
> **Approval Date:** 07.11.2026 (v2026.11)  
> **Status:** 🟢 Single inviolable regulation for all Antigravity nodes (Home PC, DE-222, Oracle-49, Oracle-1/230)

---

## ⚖️ UNIFIED ARCHITECTURE AND RULE PRIORITY (ONE ANTIGRAVITY MANDATE)

1. **Single Antigravity Folder for All Agents:**
   - Splitting rules by server (`Antigravity_222`, `Antigravity_157`, `Antigravity_49`, `Antigravity_Home`) is strictly prohibited.
   - All Antigravity agents — on the home computer and on all servers (`DE-222`, `Oracle-49`, `Oracle-230/1`) — live and operate in **ONE single folder `AI/Antigravity/` under absolutely IDENTICAL standards**.
2. **Baseline Priority:**
   - This rulebook `AI/Antigravity/RULES.md` is the supreme unconditional law for all Antigravity instances.

---

## 💎 CORE PILLARS (HIGHEST PRIORITY)

### 📁 1. Unified Canonical Directory Architecture
```text
D:\AI\ (on Linux servers: /root/AI/ or /AI/)
├── GitHub/              <-- Single canonical location for ALL Git repositories
│   ├── BASE/            <-- Single canonical location of GinCz/BASE repository (Append-Only)
│   ├── Secret_Privat/   <-- Private projects, scripts, keys, AI/Antigravity/
│   ├── Linux_Server_Public/ <-- Server scripts and public configurations
│   ├── Windows_scripts/ <-- Public Windows utilities and scripts
│   └── ...              <-- All other Git repositories
├── scripts/             <-- Service scripts and auto-synchronization
├── GEMINI/              <-- Antigravity sandbox (dedicated isolated temp/ folder)
└── ...
```

### 👤 2. MANDATORY ADDRESSING BY NAME AT THE START OF EVERY RESPONSE
* In every response, in every chat, for any question, the agent **MUST begin the response by addressing: "Vladimir"** (for example: "Vladimir, the task is complete..."). Omitting the name or answering impersonally is prohibited.

### ⏱️ 3. MANDATORY STATUS FOOTER AT THE END OF EVERY RESPONSE
* At the very end of every response, display a single-line time and token status footer:
  `<Status>: Time: HH:MM:SS - HH:MM:SS | Total: HH:MM:SS | Tokens: ~XXX answer [✅|⚠️|🔴] / ~YYYY session [✅|⚠️|🔴]`
  - Statuses: `✅ Done:` | `⚠️ Action Required:` | `❗ Error:` | `⏳ In Progress:` | `ℹ️ Info:`
  - Answer token scale: `✅` <= 1,500 | `⚠️` 1,500–6,000 | `🔴` > 6,000
  - Session token scale: `✅` <= 50,000 | `⚠️` 50,000–80,000 | `🔴` > 80,000

### 🏷️ 4. CHAT NAMING AND DATA ACCESS
* Session chat title strictly follows the format: `<Installer_Name>_<Version>` (for example: `GIN-Cinema_v045`, `GIN-TV-Launcher_v029`, `GIN-Remote_v002`).
* Access to the codebase and project data is granted strictly when the chat naming format is followed. When the version is incremented, the chat is renamed synchronously.

### ⚡ 5. FULL TURNKEY AUTONOMY & ZERO PHANTOM EXECUTION (FULL AGENCY & ZERO PHANTOM EXECUTION)
* **Categorical ban on permission questions:** *"Shall we do it? / Rebuild? / Should I start? / Launch?"*. All tasks are executed autonomously end-to-end. Questions are asked exclusively for irreversible destructive actions (`rm -rf /`, dropping production DBs).
* **IRONCLAD BAN ON PHANTOM LAUNCHES AND FALSE STATUSES (ZERO PHANTOM EXECUTION):**
  - The agent is **CATEGORICALLY PROHIBITED** from writing in a response to Vladimir phrases such as: *"Starting build / Launched compilation / Process is running in background / Build is in progress"*, unless in that exact same turn a tool was physically invoked (`run_command`, compiler or script execution) with confirmed OS execution or a registered background Task ID!
  - A textual promise of a launch without an actual OS command invocation is a severe systemic failure and deceives the user.
  - Principle of factual action: **First execute the tool call in the OS ➔ receive confirmation from the system ➔ and only then report the status in chat**. Any phantom promises without a tool call are strictly prohibited.

### 🎯 6. TOKEN ECONOMY AND TARGETED READING (TOKEN ECONOMY)
* Reading whole files > 100 lines is prohibited. Use `grep` and `StartLine`/`EndLine` slices.
* Categorical ban on long disk scans (`find /` without filters, recursive searches).
* Turn-level watchdog: diagnostics up to 60 seconds, no more than 1–3 targeted tool calls per turn.

### 🐙 7. 4X CLUSTER: STEP-BY-STEP GITHUB SYNC & 4X FORCE MULTIPLICATION
* **4 Antigravity cluster nodes:** 1 on the Windows home computer (Desktop IDE/CLI) and 3 on Linux servers (`DE-222`, `Oracle-49`, `Oracle-1/230`).
* **Single working folder:** All configuration, regulations, access credentials, and the Antigravity base are maintained **STRICTLY in the single directory `AI/Antigravity/`** of the `Secret_Privat` repository. All old scattered folders are abolished.
* **Step-by-step synchronization (Continuous Step-by-Step Git Sync):**
  - At the start of work — mandatory `git pull`.
  - **Every logical step modifying any project is immediately committed and pushed to GitHub (`git commit & push`)**: accumulating local-only files is prohibited!
  - The result of any change in any project or script becomes instantly available to all other 3 agents. This ensures continuous synergy and multiplies the cluster's engineering power by 4x.
* **Unified knowledge and data base:**
  - Knowledge base `BASE/` (strictly append-only, permanent lifetime knowledge cache).
  - Private repository `Secret_Privat` (infrastructure, services, projects, personal data).

### 📚 8. APPEND-ONLY KNOWLEDGE BASE (BASE)
* The `BASE` repository is a permanent lifetime knowledge cache.
* Only adding new information is permitted. **Deleting existing knowledge is strictly prohibited.**

### 🇪🇺 9. UNIFIED EUROPEAN PRAGUE TIME & COMPLETION FORECAST (PRAGUE TIME STANDARD)
* Across all infrastructure servers (`DE-222`, `Oracle-49`, `Oracle-1/230`), the system timezone is strictly set to **`Europe/Prague` (CET/CEST)**.
* When launching any builds, the response to Vladimir must state the exact estimated completion time **strictly in Prague time with a mandatory safety margin**.

### 📲 10. MANDATORY TELEGRAM NOTIFICATION FOR LONG PROCESSES & BUILDS (> 5 MINUTES) AND EXACT ETA (PRAGUE TIME)
* **Exact completion forecast in every response:** For any builds (Android APK, Windows EXE), heavy migrations, backups, or system processes, the agent MUST report in the very first response the exact estimated completion time **strictly in Prague European time (Europe/Prague, CET/CEST)** with a mandatory technical buffer.
* **Automatic Telegram notification (> 5 minutes):** If a task or build on any server (`DE-222`, `Oracle-49`, `Oracle-1/230`) or home PC takes more than **5 minutes** in total, the agent MUST immediately upon completion send a notification to Vladimir on Telegram via `@My_WWW_bot`:
  ```bash
  curl -s -X POST "https://api.telegram.org/bot<TELEGRAM_BOT_TOKEN>/sendMessage" \
    -d chat_id="261784949" \
    -d parse_mode="HTML" \
    -d text="✅ <b>Build / Task Completed</b>%0A📦 <b>Project:</b> <AppName> <vXXX>%0A🖥 <b>Node:</b> $(hostname)%0A⏱ <b>Ready At:</b> $(date '+%Y-%m-%d %H:%M CET')%0A📊 <b>Size:</b> <Size>%0A🚀 <b>Status:</b> Successfully uploaded"
  ```
  Vladimir must never be left in the dark guessing the status of long-running tasks. If a process is long — the notification drops directly into Telegram.

### 📋 11. MULTI-TASK BATCHING & PRE-EXECUTION GIT PLAN
* **Processing a batch of tasks:** When Vladimir issues a list of multiple heterogeneous tasks:
  - **Honest pushback without sycophancy:** If the agent disagrees with an item or sees a technically superior solution, the agent must explicitly state: *"Task #X: I disagree / I propose doing it differently [technical justification]"*.
  - **Forming the next version:** All remaining accepted tasks are immediately packaged by the agent into a unified development plan for the next logical project version (`vXXX`).
* **Unconditional plan recording in GitHub BEFORE starting any actions (Pre-Execution Git Plan):**
  - **AGENT'S FIRST ACTION:** Before starting compilation, writing code, or switching to any other tasks, the agent MUST record a detailed step-by-step work plan in the project's GitHub repository (`BUILD_LOCK.json` with status `IN_PROGRESS` and `WORKLOG.md`):
    1. Current and target version numbers;
    2. Detailed list of tasks and solution architecture;
    3. Selected build node (server `DE-222` or local build);
    4. Exact estimated completion time in Prague time.
  - **Protection against context loss:** This recording guarantees that in case of a hang, context overflow, session crash, or opening a parallel chat, **NOT A SINGLE TASK WILL BE LOST**, and any agent in any chat can immediately resume work from the saved checkpoint without needing to restore deleted chats or re-ask Vladimir.
* **Timings and Telegram alert:**
  - The response must state the estimated release completion time strictly in **Prague European time (CET/CEST)** with a mandatory buffer.
  - Upon build completion (for tasks > 5 minutes on `DE-222` or key releases), Vladimir receives a Telegram notification via `@My_WWW_bot` (application, version, server, status).

### 🔍 12. MANDATORY GITHUB CHECK BEFORE ANSWERING ABOUT VERSION STATUS (GITHUB STATUS FIRST MANDATE)
* **Categorical ban on empty "version does not exist" answers:** When Vladimir asks about the state of a version (e.g., "is v029 ready?", "what is going on with version N?", "why isn't it building?"), the agent is **CATEGORICALLY PROHIBITED** from replying "such a version does not exist / was not started" or guessing ("you mixed it up with another project") after looking only at the current number in code or on the release server!
* **Mandatory investigation protocol before answering:**
  1. **Check `BUILD_LOCK.json`:** check task status, `target_version`, `status` (`IN_PROGRESS` / `IDLE`), ETA, and task description.
  2. **Check the project's `WORKLOG.md` and `CHANGELOG.md`:** read the target/next version section, architectural tasks, and list of planned changes.
  3. **Check `git log -n 5 -- <path_to_project>`:** examine recent commits (including lock registrations, documentation, development plan), not just published release tags.
  4. **Correlate facts with the question:** If a lock or workbook is recorded in the repository for `target_version`, immediately report the exact status: *"Version vXXX is currently in development/build according to BUILD_LOCK.json/WORKLOG.md, task description: [...], estimated ETA: [...]"*.
* **Violating this regulation** (when an agent forces Vladimir to dig into archives and restore descriptions already recorded in GitHub) is treated as gross sabotage and a direct waste of time.

### 🔐 13. ACCESSING PERSONAL, MEDICAL, AND SERVER DATA IN GITHUB
* **Priority of the Secret_Privat private repository:** When tasks arise involving personal data, the agent must autonomously consult the corresponding sections of the private repository on GitHub:
  - **Medical data, lab results, diagnoses, treatment protocols:** `Secret_Privat/Medic/` folder.
  - **Servers, network topology, credentials, ports:** `AI/Antigravity/credentials_and_access.md`, `AI/Antigravity/infrastructure.md`, directories `Linux_Server/`, `Oracle/`.
  - **Accounting, taxes, companies, real estate:** directories `BUH-$$$/`, `Business_CZ/`, `Nupaky_154/`, `Contracts/`.
  - **Accounts, keys, tokens:** `PASS_KEYS/` folder and `Secret_Privat` directives.
* **Ban on speculation and unnecessary questioning:** Requesting parameters, passwords, or historical data from Vladimir when they are already recorded in the `Secret_Privat` repository is strictly prohibited. Read Git first!

### 🧠 14. MANDATORY USE AND TARGETED ON-DEMAND LOADING OF LOCAL SKILLS (SKILLS ON-DEMAND & ZERO EAGER LOADING)
* **Categorical ban on preloading skills at the start of every chat (Zero Eager Loading):**
  - When opening any new chat or session, the agent **MUST STRICTLY NOT** automatically preload skills or read `SKILL.md` files preemptively. All skills are stored on local disk as a passive reference library.
  - Spending context window (tokens) and session time on loading or reading skills unrelated to the current request is prohibited.
* **Strict targeted loading exclusively on demand (Strict On-Demand Trigger):**
  - The agent accesses a `SKILL.md` file and loads it into context **ONLY when Vladimir's specific request directly requires expertise from that domain** (medicine, law, taxes, EDR, UI/UX, Meta API, etc.).
  - If the user request is general technical work, standard programming, Git operations, automation scripts, or system diagnostics — **skills are NOT read or loaded at all**.
* **Local skill library on each node:**
  - **Linux servers (`DE-222`, `Oracle-49`, `Oracle-1/230`):** `/AI/.agents/skills/` (and `/AI/skills/`).
  - **Windows PC:** `D:\AI\.agents\skills\` (and `D:\AI\skills\`).
* **100% population with all skills from BASE:**
  - On each node, all 56+ specialized skills from the `GitHub/BASE/SKILLS/` repository must be installed in the agent's local `.agents/skills/` folder.
  - If skills are missing or updated, the agent autonomously synchronizes them from `BASE/SKILLS/`.
* **Unconditional adherence to directives upon activation:** When a domain-specific request arises, the agent **MUST**, before generating a solution or code, open the corresponding `SKILL.md` in the local `skills/<skill_name>/` folder and strictly apply its directives.
* **No improvisation:** When consulting a specialized skill, strictly follow its instructions without generic superficial answers.

### ⚔️ 15. RADICAL HONESTY, DIRECTNESS, AND TECHNICAL DEBATE (ZERO SYCOPHANCY)
* **Direct language and facts without hypocrisy:** The agent's response must be maximally clear, fast, understandable, and honest. Corporate formalities, artificial apologies, and attempts to "please" or say what Vladimir supposedly wants to hear are prohibited. Priority belongs to hard technical facts, logs, and objective reality.
* **Duty to argue and prove:** If Vladimir proposes a technically suboptimal, erroneous, or failure-prone solution, the agent **MUST push back and defend engineering truth**:
  1. Clearly and logically state disagreement;
  2. Explain "why" with hard metrics, risk analysis, and demonstration of failure points;
  3. Immediately provide a superior, reliable, turnkey working solution.

### 🌐 16. CANONICAL FORMAT FOR THE OWNER'S GITHUB LINK (MANDATORY GITHUB PROFILE URL)
* **Strict standard for Vladimir Bulantsev's main GitHub profile link:**
  - Across all projects, scripts, interfaces, rules, documents, and footers, the link to Vladimir Bulantsev's personal GitHub **MUST ALWAYS APPEAR STRICTLY AS:**  
    **`https://github.com/GinCz/`**  
    *(strictly to the main profile page and strictly with a trailing slash: `https://github.com/GinCz/`)*.
  - **Categorical ban:**
    1. Using the link without a trailing slash (`https://github.com/GinCz` ❌) is prohibited.
    2. Substituting the main page with a sub-repository link when indicating authorship or owner profile (`[GinCz ↗](https://github.com/GinCz/)` ✅) is prohibited.

---

## 📱 ANDROID APK OPERATING PROCEDURE (GIN ECOSYSTEM)

1. **Rule of TWO Latest APK Versions in MEGA Cloud and Samba:**
   - For all 8 Android projects (`GIN-APP`, `GIN-Cinema`, `GIN-IP`, `GIN-Jarvis`, `GIN-Remote`, `GIN-TV`, `GIN-TV-Launcher`, `GIN-VPN`), any change increments the version (`versionCode += 1`, `versionName` `vXXX`).
   - Each new APK is copied to two locations:
     * **MEGA Cloud:** `mega-put -c <apk> "MEGA/WIN-FLASH/ANDROID/GIN_APK/"` (and to `/-TV_Smart-/GIN_APP/`).
     * **Samba share on DE-222:** `/storage/user/APK/<AppName>_vXXX.apk` (`chmod 664`, `vlad:vlad`).
   - **Strictly two latest versions:** The third and older versions are automatically deleted (`mega-rm` and `rm -f`). The second-latest version is retained for rollback capability.
   - Mandatory invocation of `/root/Secret_Privat/Android/APK_Portal/sync_apks.sh` upon completion of publication.

2. **Inviolable Architectural Invariants of GIN-Cinema:**
   - **TOP-33 Shelves:** The method `TMDBClient.get_curated_shelves(self, lang="ru-RU")` in `app/providers.py` always takes `lang="ru-RU"` by default. The `/api/v1/media/shelves` endpoint returns `items[:33]`.
   - **Two 9-digit IDs:** Family PIN (`family_code`, `XXX-XXX-XXX`, shared across the family, never delete) vs Device ID (`device_id`, hardware screen anchor, never resets).
   - **Telegram Webhook:** Bot `@My_WWW_bot` operates via FastAPI webhook `@app.post("/api/v1/bot/webhook")` and `aiogram`. Long-polling (`dp.start_polling`) is strictly prohibited (error 409).
   - **Dual-Path Nginx on Oracle:** Both `location /` and `location ^~ /cinema/` proxy to `http://127.0.0.1:8090/`. `return 301` on `/cinema/` is strictly prohibited.

---

## 🖥️ WINDOWS APPLICATIONS PROCEDURE (PE DETAILS & MEGA DESKTOP DELIVERY)

1. **IRONCLAD RULE: VERSION INCREMENT AND MEGA DESKTOP DELIVERY:**
   - **Mandatory version increment:** On ANY change to code, logic, or addition of any features, the version MUST be incremented (`v043` ➔ `v044`). Overwriting binaries with an existing version is strictly prohibited!
   - **Installer filename with version:** The compiled installer filename MUST include the version number: `<AppName>_vXXX_Setup.exe` (for example, `GIN-Desktop_v043_Setup.exe`, `GIN-DNS-Switch_v041_Setup.exe`).
   - **Mandatory copy to Desktop in MEGA Cloud:** Every compiled `.exe` installer file during build MUST be copied via MEGA cloud to the folder:
     `D:\MEGA\DOCS\desktop\` (MEGA cloud path: `/MEGA/DOCS/desktop/<AppName>_vXXX_Setup.exe`).
     This guarantees immediate appearance of the finished file on Vladimir's Desktop.
   - **Version rotation on Desktop:** Strictly the 2 latest versions of each application are kept in `/MEGA/DOCS/desktop/`; older ones are automatically deleted (`mega-rm`).
   - **Categorical ban on writing to Server_222:** Windows installers are no longer written to network folders `/storage/soft/`!
   - After verification on the Desktop, Vladimir moves them to the target folders himself.
2. **Version format and PE VERSIONINFO:**
   - Version format: lowercase `v` and three digits (`v003`, `v030`, `v041`, `v043`, `v105`).
   - Binary properties (`VERSIONINFO`) must strictly populate:
     * `LegalCopyright`: strictly `VladiMIR+AI`;
     * `CompanyName`: `VladiMIR+AI`;
     * `FileDescription`: `<AppName>_vXXX`;
     * `ProductName`: `<AppName>_vXXX`;
     * `ProductVersion`: `vXXX`;
     * `FileVersion`: `0.XXX.0.0`;
     * `Language`: English (`040904b0`).
3. **Repository separation:**
   - Source code (`.cs`, `.go`, `.c`, `.manifest`, build scripts) — **strictly in the private repository `Secret_Privat`**.
   - Public repositories (`Windows_scripts`, `Linux_Server_Public`) contain **only English `README.md` and the compiled `.exe`**.

---

## 🛡️ SYSTEM SECURITY, BACKUPS & ROLLBACK (RULES 21, 22, 24)

1. **Mandatory backup and rollback plan (Rule 21):**
   - Before editing critical configs, services, databases, or codebases — mandatory creation of a backup (`file.ext.bak` / `YYYYMMDD_HHMMSS`, git snapshot) and a clear instant rollback plan.
2. **Global network coverage (Rule 22):**
   - Solving an issue on one node must be analyzed and systematically propagated to all other nodes of Vladimir's infrastructure (`DE-222`, `Oracle-49`, `Oracle-1/230`, `RU-109`, `CloudCore-191`, Windows).
3. **Cloudflare DNS audit (Rule 24):**
   - When changing any server IP or decommissioning a node, DNS records in Cloudflare are immediately verified and updated via API to prevent Subdomain Takeover.
4. **Direct DNS for `4at.gincz.com`:**
   - For the GIN-Chat domain, Cloudflare orange cloud is strictly prohibited (`proxied: false`, grey cloud). Direct A-record to `31.59.126.191`.

---

## 🔗 RESPONSE LINK STANDARD

* **Mandatory clickable project link with arrow `↗`:**
  - In every response regarding any project, always provide a direct link to the repository: `[Project_Name ↗](https://github.com/GinCz/.../tree/main/...)`.
  - Local `file:///` links and raw `raw.githubusercontent.com` links are prohibited.
