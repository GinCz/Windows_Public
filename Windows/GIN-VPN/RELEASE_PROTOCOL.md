# 🚀 GIN-VPN Version Creation and Publishing Protocol (Strict Release Protocol)

> **Status:** Mandatory protocol for all AI agents and developers  
> **Project:** GIN-VPN Windows Client (VLESS Reality Native Client)  
> **Repositories:**  
> - [Windows_Public / Windows / GIN-VPN ↗](https://github.com/GinCz/Windows_Public/tree/main/Windows/GIN-VPN)  
> - [Linux_Server_Public / Windows / GIN-VPN ↗](https://github.com/GinCz/Linux_Server_Public/tree/main/Windows/GIN-VPN)  
> - [Secret_Privat / Windows / GIN-VPN ↗](https://github.com/GinCz/Secret_Privat/tree/main/Windows/GIN-VPN)  

---

## 🎯 Update Mechanism Architecture and 100% Cache Protection (Zero-Cache)

1. **Multi-tier version check via GitHub API:**
   - **Tier 1 (GitHub Commits API):** Request `https://api.github.com/repos/GinCz/Windows_Public/commits/main` to immediately obtain the latest commit SHA hash.
   - **Tier 2 (GitHub Contents API):** Request `https://api.github.com/repos/GinCz/Windows_Public/contents/Windows/GIN-VPN/version.json` with Base64 payload decoding. The GitHub API updates instantaneously on push and is **not cached** by intermediate CDNs.
   - **Tier 3 (Commit SHA Raw URL):** Request `https://raw.githubusercontent.com/GinCz/Windows_Public/<commit_sha>/Windows/GIN-VPN/version.json`. Because `<commit_sha>` is unique per release, Fastly CDN physically cannot serve stale cache (guaranteed `x-cache: MISS`).
   - **Tier 4 (Fallback Raw):** Request `version.json`, `version.txt`, and `README.md` with a timestamp query parameter `?t=<nanoseconds>`.

2. **Binary update download via Commit SHA:**
   - The executable is downloaded from the direct commit URL:
     `https://raw.githubusercontent.com/GinCz/Windows_Public/<commit_sha>/Windows/GIN-VPN/GIN-VPN_<ver>.exe`
     preventing stale cached executables from being downloaded.

3. **Numeric version comparison:**
   - Convert version strings (`v052` -> `52`) and perform a strict numeric comparison `remoteNum > localNum`.

---

## 📋 Step-by-Step Release Checklist

When creating any new version (for example, `v048` -> `v049`):

### 1. Increment version in source code:
- In `main.go`:
  ```go
  AppVersion = "v049"
  AppTitleEN = "GIN-VPN by VladiMIR+AI — High-Speed Native Xray Client [v049]"
  AppTitleRU = "GIN-VPN by VladiMIR+AI — High-Speed Xray Client [v049]"
  mutexName := strPtr("Local\\GIN_VPN_SINGLE_INSTANCE_MUTEX_V049")
  className := strPtr("GIN_VPN_WINDOW_CLASS_V049")
  ```

### 2. Update manifest files:
- `version.json`:
  ```json
  {
    "version": "v049",
    "version_number": 49,
    "app_name": "GIN-VPN",
    "title": "GIN-VPN by VladiMIR+AI",
    "release_date": "YYYY-MM-DD",
    "download_url": "https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN.exe"
  }
  ```
- `version.txt`: `v049`
- `README.md`: update badges and links to `v049`.

### 3. Compile binaries for Windows x64:
```bash
cd /root/Secret_Privat/Windows/GIN-VPN
GOOS=windows GOARCH=amd64 CGO_ENABLED=0 go build -ldflags="-H windowsgui -s -w" -o GIN-VPN_v049.exe .
cp GIN-VPN_v049.exe GIN-VPN.exe
rm -f GIN-VPN_v<OLD>.exe
```

### 4. Synchronize files across all 3 repositories:
- Copy `GIN-VPN.exe`, `GIN-VPN_v049.exe`, `version.json`, `version.txt`, and `README.md` to:
  - `/root/AI_157/repos/Windows_scripts/Windows/GIN-VPN/`
  - `/root/AI_157/repos/Linux_Server_Public/Windows/GIN-VPN/`
  - `/root/Linux_Server_Public/Windows/GIN-VPN/`
- Delete obsolete binaries of previous versions.

### 5. Upload to VPN software directory in MEGA Cloud #1 (Desktop - NO, VPN Folder - OK):
*(NOTE: Installer binaries are NOT uploaded to the Desktop `D:\MEGA\DOCS\desktop - NO`! Keeping the installer binary in the target VPN utilities folder in MEGA Cloud `D:\MEGA\WIN-FLASH\Util-WINDOWS\N E T\VPN - OK` is sufficient.)*
```bash
mega-rm "/MEGA/WIN-FLASH/Util-WINDOWS/N E T/VPN/GIN-VPN_v<OLD>.exe" 2>/dev/null || true
mega-put /root/Secret_Privat/Windows/GIN-VPN/GIN-VPN_v<NEW>.exe "/MEGA/WIN-FLASH/Util-WINDOWS/N E T/VPN/"
```

### 6. Commit and Push to GitHub:
- `Secret_Privat`: `git add Windows/GIN-VPN/ && git commit -m "Release GIN-VPN v049" && git push origin main`
- `Windows_scripts`: `git add Windows/GIN-VPN/ && git commit -m "Release GIN-VPN v049" && git push origin main`
- `Linux_Server_Public`: `git add Windows/GIN-VPN/ && git commit -m "Release GIN-VPN v049" && git push origin main`

### 7. Verify availability via curl:
```bash
curl -s "https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/version.json"
curl -I -s "https://raw.githubusercontent.com/GinCz/Windows_Public/main/Windows/GIN-VPN/GIN-VPN.exe"
```
