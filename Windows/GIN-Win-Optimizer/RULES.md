# ⚡ IRONCLAD RULES AND LAWS OF GIN-WIN-OPTIMIZER (`RULES.md`)

> **Author:** Vladimir Bulantsev ([@GinCz](https://github.com/GinCz)) & AI [VladiMIR + AI]  
> **Project:** GIN-Win-Optimizer (Windows 7 / 8 / 10 / 11 Ultimate Optimizer)  
> **Status:** Mandatory for strict compliance by all AI agents, models, and developers.

---

## 1️⃣ LAW OF DELIVERY: MANDATORY UPLOAD TO MEGA (DESKTOP AND FLASH DRIVE)

> 🛑 **CATEGORICAL BAN ON THIRD-PARTY FOLDERS AND LEAVING FILES ONLY IN GIT:**  
> It is forbidden to leave newly created or updated files only on the server or in a Git repository.  
> Any Windows release file (`.cmd`) immediately after creation **MUST BE AUTONOMOUSLY UPLOADED TO MEGA CLOUD**:

1. **Vladimir's Desktop (primary channel):**
   - **Local path on PC:** `D:\MEGA\DOCS\desktop\GIN-Win-Optimizer_vXXX.cmd`
   - **Cloud path in MEGA:** `/MEGA/DOCS/desktop/`
   - **Upload command from DE-222 server:** `mega-put -c "<file_path>" "/MEGA/DOCS/desktop/"`
   - **If running on `Oracle-49` / `Oracle-1` (where local `mega-cmd` is not logged in):** ALWAYS `scp` the file to `de222:/tmp/` and run `ssh de222 "mega-put -c /tmp/<file> /MEGA/DOCS/desktop/ && mega-put -c /tmp/<file> /MEGA/WIN-FLASH/Util-WINDOWS/ && rm -f /tmp/<file>"` autonomously! Never skip MEGA upload.

2. **Flash drive utilities folder (backup working directory):**
   - **Local path on PC:** `D:\MEGA\WIN-FLASH\Util-WINDOWS\GIN-Win-Optimizer_vXXX.cmd`
   - **Cloud path in MEGA:** `/MEGA/WIN-FLASH/Util-WINDOWS/`
   - **Upload command from DE-222 server:** `mega-put -c "<file_path>" "/MEGA/WIN-FLASH/Util-WINDOWS/"`

3. **Purging obsolete versions (2-Latest-Releases Rule):**
   - Strictly **the 2 latest versions** (`v<PREV>` and `v<NEW>`) are retained in both directories.
   - The 3rd and older versions are immediately deleted via `mega-rm`.

---

## 2️⃣ LAW OF SYNTACTIC INTEGRITY: BAN ON EXTRA AND UNCLOSED BRACKETS

> 🛑 **CATEGORICAL BAN ON DEPLOYMENT WITHOUT PARSER VERIFICATION:**  
> The error `System.Management.Automation.ParseException: Unexpected token '}' in expression or statement` is a severe defect.  
> It occurs during careless code block replacements when duplicate curly braces `}}` or `}` are left dangling.

### Mandatory requirements before saving and committing:
1. **Total bracket balancing:** The count of opening `{`, `(`, `[` must strictly and identically match the count of closing `}`, `)`, `]`.
2. **Mandatory automated parser validation:** Before every release save, the agent MUST run the syntax analyzer (a token balance verification script accounting for quotes and comments). A release with even 1 parsing error is blocked until fixed.
3. **Polyglot header protection:** The CMD `<# : ... #>` block must be properly closed, and the PowerShell body must have no dangling closing braces at the top level.

---

## 3️⃣ LAW OF TOTAL BAN ON BOM (BYTE ORDER MARK / UTF-8-SIG / `\xef\xbb\xbf` / `\ufeff`)

> 🛑 **CATEGORICAL BAN ON BOM IN ANY PROJECT FILES:**  
> The BOM sequence `\xef\xbb\xbf` at the beginning of `engine.ps1` ends up inside the `.cmd` polyglot script right after the closing header tag `#>` (at line 72) during assembly, causing a fatal Windows PowerShell failure on `Invoke-Expression $raw`:  
> `System.Management.Automation.CommandNotFoundException: The term '#' is not recognized as the name of a cmdlet, function, script file, or operable program.`  
> The PowerShell interpreter reads the hidden `\ufeff` character together with the following `#` as a single unrecognized command token (`\ufeff#`), blocking GUI startup.

### Mandatory requirements:
1. **Total BOM ban:** All files (`engine.ps1`, `GIN-Win-Optimizer_vXXX.cmd`, `WORKLOG.md`, `CHANGELOG.md`, `README.md`, `RULES.md`, `version.json`) must be saved **STRICTLY IN PURE UTF-8 WITHOUT BOM**.
2. **Mandatory BOM stripping during build:** When generating `.cmd` from `engine.ps1`, calling `.lstrip('\ufeff')` and `.replace(b'\xef\xbb\xbf', b'')` is mandatory.
3. **Automated Release Gatekeeper:** Before committing and uploading to MEGA, the analyzer must check all files in the directory for `\xef\xbb\xbf`. If even a single BOM byte is found, the build is immediately rejected until completely eliminated!

---

## 4️⃣ LAW OF FILE FORMAT AND LINE ENDINGS (WINDOWS CRLF)

> 🛑 **CATEGORICAL BAN ON UNIX LF IN `.CMD` AND `.BAT`:**
1. All Windows batch files (`.cmd`, `.bat`) **MUST BE SAVED STRICTLY WITH WINDOWS CRLF (`\r\n`) LINE ENDINGS**.
2. Unix LF (`\n`) characters break the `cmd.exe` interpreter's line-offset parser, causing command truncation and execution crashes on Windows 10/11.
3. Encoding: **UTF-8 (without BOM)**.

---

## 5️⃣ LAW OF VERSION INCREMENT (RULE #15)

1. Any bug fix, enhancement, typo fix, or logic update **MUST increment the version** (`v051` ➔ `v052`).
2. Overwriting files in place with the same version number is strictly forbidden.
3. The following are synchronized:
   - Filename (`GIN-Win-Optimizer_vXXX.cmd`)
   - Window title and XAML
   - `version.json`
   - `CHANGELOG.md`
   - `README.md`
   - `WORKLOG.md`
   - Git commit messages in English.

---

## 6️⃣ STRICT RELEASE CHECKLIST (RELEASE GATEKEEPER)

Before reporting completion to the user:
- [x] Complete absence of BOM (`\xef\xbb\xbf`): exactly 0 BOM bytes in all files.
- [x] Code verified by syntax analyzer (0 bracket balance errors).
- [x] Line endings verified: strictly CRLF (`\r\n`).
- [x] Updated `version.json`, `CHANGELOG.md`, `README.md`, `WORKLOG.md`, `RULES.md`.
- [x] Deleted the 3rd obsolete version (strictly the 2 latest remain).
- [x] Files uploaded via `mega-put` on the `DE-222` server to `/MEGA/DOCS/desktop/` and `/MEGA/WIN-FLASH/Util-WINDOWS/`.
- [x] Changes committed and pushed to both Git repositories (`Secret_Privat` and `Windows_scripts`).
