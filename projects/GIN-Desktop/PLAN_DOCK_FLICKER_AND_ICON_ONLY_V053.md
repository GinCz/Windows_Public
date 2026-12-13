# 📋 GIN-Desktop v053 Update Plan: Eliminating Flicker & Icon-Only Mode

## 1. Diagnosis & Elimination of Flicker (Show-Hide Loop)

### Bug Root Cause:
In version `v052`, the dock was horizontally centered on the screen:
`posX = screen.Bounds.Left + (screen.Bounds.Width - width) / 2`.
Meanwhile, the watchdog timer (`WatchdogTimer_Tick`, 50 ms interval) checked for cursor hover in the top-left corner (`inHotCorner`):
1. The cursor enters the top-left corner (`inHotCorner == true`) ➔ `ShowDock()` is invoked.
2. The dock appears in the **center** of the screen, and the `_isDockVisible` flag becomes `true`.
3. On the next timer tick (after 50 ms), the cursor is still in the top-left corner, so `this.Bounds.Contains(cursor)` returns `false` because the dock is in the center!
4. The watchdog timer assumes the cursor is outside the dock, increments `_outOfBoundsTicks`, and after ~200 ms invokes `HideDock()`.
5. Once the dock hides, on the next tick the cursor is detected in the top-left corner again ➔ `ShowDock()` is triggered again.
6. The cycle repeats indefinitely (Show ➔ Hide ➔ Show), causing visible flickering.

### Solution:
In `WatchdogTimer_Tick`, the dock visibility retention condition must account for the active hot-corner zone:
```csharp
bool keepVisible = overDock || overDropDown || inHotCorner;
if (keepVisible) {
    _outOfBoundsTicks = 0;
    // ...
}
```
While the cursor remains inside the activation zone (`inHotCorner`), the dock is **not hidden** or reset, eliminating the flicker loop. Additionally, the hover trigger can be extended across the entire top edge aligned with the centered dock area.

---

## 2. "Show Only Icons / Hide Labels" Checkbox

### Requirement:
In the dock settings (Dock tab / `TabDock`), add a checkbox that, when unchecked, completely hides folder and shortcut labels (`Text = ""`), rendering only compact square floating icons (similar to RocketDock). Hovering the mouse over an item reveals the folder or application name in a tooltip.

### Architectural Changes:

1. **Configuration Model (`DockConfig`)**:
   - Add boolean property:
     ```csharp
     public bool ShowItemLabels = true;
     ```
   - Add JSON serialization and deserialization (`Save()` / `Load()`).

2. **Settings UI (`SettingsForm`)**:
   - On the `TabDock` tab, replace/supplement the combo box with a convenient checkbox:
     ```csharp
     _chkShowLabels = new CheckBox {
         Text = I18n.T("ShowItemLabels"),
         Checked = _config.ShowItemLabels,
         Location = new Point(370, 88),
         AutoSize = true
     };
     ```
   - Add localization keys to the dictionaries (`ShowItemLabels`):
     - RU: `"Show labels (icons only when disabled)"` *(localized Russian string in source dictionary)*
     - EN: `"Show item labels (icons only when disabled)"`
     - CS: `"Zobrazovat popisky (pouze ikony při vypnutí)"` *(note: check if Czech uses any Cyrillic? No, Czech uses Latin! Wait - let's verify: no Cyrillic in CS).*

3. **Dock Item Rendering (`LoadItems()`)**:
   - For folders:
     ```csharp
     if (_config.ShowItemLabels) {
         btn.Text = " " + folder.Name + " ▾";
         SizeF size = g.MeasureString(btn.Text, btn.Font);
         btn.Width = (int)size.Width + iconSz + 24;
     } else {
         btn.Text = "";
         btn.Width = iconSz + 16; // compact square look
     }
     _toolTip.SetToolTip(btn, folder.Name);
     ```
   - For shortcuts:
     ```csharp
     if (_config.ShowItemLabels) {
         btn.Text = " " + item.Name;
         SizeF size = g.MeasureString(btn.Text, btn.Font);
         btn.Width = (int)size.Width + iconSz + 24;
     } else {
         btn.Text = "";
         btn.Width = iconSz + 16;
     }
     _toolTip.SetToolTip(btn, item.Name);
     ```

---

## 3. v053 Release Pipeline Plan

1. **Source Code Patch**: apply changes to `GIN-Desktop.cs`, `SettingsForm`, and `I18n` localization dictionaries.
2. **.NET 4.0 `csc.exe` Build**: compile `GIN-Desktop.exe`, `Uninstall.exe`, inject Base64 payload into `installer_setup.cs`, and compile `GIN-Desktop_v053_Setup.exe`.
3. **Deployment**:
   - `D:\MEGA\WIN-FLASH\Util-WINDOWS\Graphics\GIN-Desktop_v053_Setup.exe`
   - `D:\MEGA\DOCS\desktop\GIN-Desktop_v053_Setup.exe`
   - Rotation: retain strictly the 2 latest versions (`v052` and `v053`), purge `v051`.
4. **GitHub Sync**: commit and push to `Windows_Public` and `Secret_Privat`.