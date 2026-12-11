<div align="center">

# MacNeofetch

A fast, customizable macOS-style `fastfetch` / `neofetch` clone built for **WacOS Terminal** in PowerShell — with live system stats and an easy-to-edit config.

![MacNeofetch Preview](assets/preview.png)

</div>

---

## Features

- **Opens Straight in WacOS Terminal** — Double-click `MacNeofetch.bat` to launch inside `WacOSTerminal.exe` for any Windows username (falls back to PowerShell if WacOS isn't installed).
- **Authentic macOS Look** — Rainbow Apple ASCII logo, colored spec labels, 16-color palette blocks, and a `~ via ⬢ v22.9.0` / `❯` prompt.
- **Easy Spec Editing (`Specs.ps1`)** — Change any OS, Mac model, display, CPU, GPU, or color in plain text.
- **Live `"AUTO"` Stats** — Pulls real Windows **Uptime**, **Memory**, **Disk**, **CPU**, **Display**, **Battery**, **Processes**, **Local IP**, **Locale**, and **Date & Time** using fast native Win32 APIs.
- **Instant Live Reload** — Edit `Specs.ps1` and press `Enter` in the terminal to reload immediately.

---

## Quick Start

1. Download or clone this repository.
2. Double-click **`MacNeofetch.bat`** to open it in WacOS Terminal.
3. To run once and exit (e.g. in a shell profile):
   ```powershell
   .\MacNeofetch.ps1 -Once
   ```

---

## Customizing `Specs.ps1`

Open `Specs.ps1` in any text editor (or type `edit` at the `❯` prompt):

- **Edit any row:** Change the `Key` or `Value` string. Comment out (`#`) any line to hide it.
- **Highlight text with colors:** Wrap text in `{Color:text}`, e.g.:
  ```powershell
  @{ Key = "CPU"; Value = "Intel i5-4278U (4) @ 2.60 GHz - {Red:82.2°C}" }
  ```
  Supported colors: `Green`, `Yellow`, `Red`, `Cyan`, `Blue`, `Magenta`, `White`, `Gray`, `DarkGray`, `DarkGreen`, `DarkYellow`, `DarkRed`, `DarkCyan`, `DarkBlue`, `DarkMagenta`.
- **Use real live stats:** Set `Value = "AUTO"` on any supported row (or inline with `{AUTO:kind}`):

  | Value / Tag | What it reads live |
  |---|---|
  | `AUTO` / `{AUTO:uptime}` | Real system uptime |
  | `AUTO` / `{AUTO:memory}` | Used / Total RAM + auto-colored `%` |
  | `AUTO` / `{AUTO:disk}` | Used / Total `C:` drive + auto-colored `%` |
  | `AUTO` / `{AUTO:cpu}` | CPU model & thread count |
  | `AUTO` / `{AUTO:display}` | Primary screen resolution |
  | `AUTO` / `{AUTO:battery}` | Battery `%` & AC status |
  | `AUTO` / `{AUTO:processes}` | Running process count |
  | `AUTO` / `{AUTO:localip}` | Local IPv4 address |
  | `AUTO` / `{AUTO:locale}` | System locale |
  | `AUTO` / `{AUTO:datetime}` | Current date & time |

  `User`, `Hostname`, and `LastLogin` inside `$Config` also accept `"AUTO"`.

---

## Interactive Commands

At the `❯` prompt:

| Command | Action |
|---|---|
| `Enter` / `fastfetch` / `neofetch` / `r` | Reload `Specs.ps1` and redraw |
| `edit` / `specs` | Open `Specs.ps1` in Notepad |
| `clear` | Clear the terminal |
| `help` | Show available commands |
| `exit` / `q` | Close |

---

## Files

| File | Purpose |
|---|---|
| `MacNeofetch.bat` | Launches `MacNeofetch.ps1` inside WacOS Terminal (any Windows username) |
| `MacNeofetch.ps1` | Main PowerShell renderer and interactive prompt |
| `Specs.ps1` | Specs, colors, and layout configuration |
