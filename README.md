# Saltyfunnels Pill

A minimal Arch Linux + Hyprland desktop built around a single Quickshell "Pill".
All colours are generated from your wallpaper with matugen.

![Pill](1.png)

## The island

A small clock pill at the top of the screen. Click it (or drag it down) and it
expands into a menu:

- **Header:** clock, date (click for the calendar) and weather
- **Search and launcher:** most used apps first, right-click or Delete to hide an app
- **Media controls** and a volume slider
- **Pinned buttons:** terminal, record, screenshot, clipboard, notes,
  emojis, wallpapers, browser, files
- **Updates:** shows pending pacman updates and runs the update in a terminal
- **Power:** log out, reboot, shut down, lock

Swipe the pill left or right for the status and apps panels.

Also included: notification server with Do Not Disturb, battery and brightness OSD on laptops,
auto-lock with hypridle, SDDM login screen and hyprlock lock screen themed with matugen,
Colloid icons, and themed Thunar, GTK and kitty.

## Install

On a fresh Arch install, from your normal user account:

```
git clone https://github.com/Saltyfunnel/pill
cd pill
chmod +x *.sh
sudo ./install.sh
```

The installer configures pacman, installs GPU drivers and packages, installs
Quickshell, matugen and LocalSend, copies the configs, downloads wallpapers,
sets fish as your shell, installs the icon theme and enables SDDM.
Logs are written to `/tmp/saltyfunnels-shell-install-logs`.

Reboot afterwards and pick the Hyprland session.

## Keybinds

| Key | Action |
| --- | --- |
| Super + D | App launcher |
| Super + V | Clipboard history |
| Super + W | Wallpaper picker |
| Super + N | Toggle Do Not Disturb |
| Super + R | Start / stop screen recording |
| Print | Screenshot (area) |
| Shift + Print | Screenshot (whole screen) |
| Alt + Print | Screenshot (focused window) |
| Super + Shift + L | Lock screen |
| Super + Shift + Space | Toggle floating window |
| Super + H / J / K / L | Move focus |
| Volume, mic and brightness keys | Adjust and show the on-pill indicator |

## Customising

- **Weather town:** set `town` on the `WeatherChip` in `configs/quickshell/Island/IslandMenu.qml`
  (empty means it guesses from your IP).
- **Pinned buttons and button columns:** `configs/quickshell/Common/QuickItems.qml`.
- **Sizes, spacing and fonts:** `configs/quickshell/Common/Theme.qml`.
- **Idle timeouts:** `configs/hypr/hypridle.conf` (lock 5 min, screen off 5.5 min, suspend optional).
- **Launcher state** (most used, hidden apps): `~/.local/state/island/apps.json`.

## Layout

```
install.sh     installer
configs/       dotfiles copied to ~/.config (hypr, quickshell, matugen, kitty, fish, ...)
scripts/       helper scripts copied to ~/.config/scripts
```
