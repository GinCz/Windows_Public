
## [2026-12-11] GIN-Win-Optimizer v062
- **Fix:** Set desktop "This PC" icon (`HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\CLSID\{20D04FE0-3AEA-1069-A2D8-08002B30309D}`) `(Default)` value to `$env:COMPUTERNAME` when `chk_ui_show_this_pc` is enabled, so the desktop icon keeps the computer's network name instead of resetting to "This PC".
- **Deployment:** Generated `GIN-Win-Optimizer_v062.cmd` and `GIN-Win-Optimizer_v062.zip`; deployed to `D:\MEGA\WIN-FLASH\Util-WINDOWS\` and `D:\MEGA\DOCS\desktop\`.
