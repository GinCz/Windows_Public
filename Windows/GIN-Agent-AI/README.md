# GIN-Agent-AI


---

## 🛠️ Build Server & Toolchain (`DE-222`)
- **Build Server:** `DE-222` (`152.53.182.222`, Ubuntu 24.04 x64).
- **Pre-installed Tools on `DE-222`:** `go 1.22.2` (`CGO_ENABLED=0 GOOS=windows GOARCH=amd64`), `x86_64-w64-mingw32-windres`, `makensis v3.09-4`, `mega-put`.
- **Policy:** Do **NOT** install Go, MinGW, or NSIS locally on Vladimir's Windows PC. Always cross-compile on `DE-222` and deliver via `mega-put` to `/MEGA/DOCS/desktop/`.
