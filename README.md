# Salchipapa-Shell

A complete [Hyprland](https://hyprland.org/) desktop for Arch Linux, built from scratch: modular Lua
config plus its own shell written in [Quickshell](https://quickshell.org/) around a **Dynamic Island**.
Animations follow the Material 3 curves of [caelestia](https://github.com/caelestia-dots), but the
shell is independent from it.

<!-- Screenshots: save them in images/ with these names and they will show up here. -->
<p align="center">
  <img src="images/desktop.png" width="49%" alt="Desktop">
  <img src="images/island.png" width="49%" alt="Dynamic Island">
  <br>
  <img src="images/launcher.png" width="49%" alt="Launcher">
  <img src="images/themes.png" width="49%" alt="Theme picker">
</p>

---

## Features

- **Dynamic Island**: a floating pill at the top that expands on hover (workspaces, clock, window
  title, battery, network, CPU, RAM, volume) and peeks on its own for song changes, volume and
  notifications. Everything else opens inside it:
  - app launcher, clipboard history, emoji picker, power menu
  - control center (Wi-Fi, Bluetooth, sound, display, night light, power profiles)
  - music panel with synced lyrics and a visualizer
  - performance monitor (CPU, GPU, RAM, disks, fans, network)
  - searchable keybind glossary for Hyprland, Neovim, VS Code, the terminal and more
  - wallpaper picker with static wallpapers and animated ones from Wallpaper Engine
  - screen recording timer, download notifications, key-press overlay
- **Settings app** (`Super + I`): appearance, bar and island, displays, Wi-Fi, Bluetooth,
  notifications, media, control center, lock screen, clock, launcher, motion, system, login and boot
  themes, shortcuts.
- **Themes** (`Super + T`): `salchipapa`, `gruvbox`, `solarized-osaka` and `gentleman-kanagawa-blur`,
  or colors generated from the wallpaper with matugen. A theme recolors the shell, Hyprland borders,
  GTK and Qt apps, folder icons, terminals, Neovim, fish, fzf, btop, lazygit, Spotify, VS Code and more,
  most of them live.
- **Lock screen** in Quickshell with PAM authentication, plus its own polkit prompt.
- **Screenshots and recording**: frozen-screen picker (hover a window or drag a region), region and
  full screen; recording with or without sound.
- **Login and boot**: SDDM theme from [qylock](https://github.com/Darkkal44/qylock) and GRUB themes,
  switchable from Settings.
- **Thunar** with extra actions: Extract here / to folder, compress and merge PDFs, convert and resize
  images, copy path, open in Neovim or in a terminal.

---

## Requirements

- **Arch Linux**, ideally a fresh install (the installer uses `pacman` and the AUR).
- A normal user with `sudo`. **Do not run the installer as root.**
- An internet connection.
- Any GPU: Intel, AMD and NVIDIA drivers are picked automatically (`nvidia-open`, or the DKMS
  version on non-default kernels). In a VM it falls back to generic Mesa.

> [!WARNING]
> This sets up a **whole desktop**, not just a theme. Besides your user files it changes system
> settings: it enables `multilib`, replaces the **SDDM** and **GRUB** themes, adds two `sudoers`
> rules (folder icon colors and the login/boot theme helpers), enables services and installs apps I
> use (Spotify, Vesktop, VS Code, VirtualBox, Firefox). Anything it replaces in your home is backed up
> first, but it is meant for a machine you are setting up, not one you depend on.
> Read [`install.sh`](install.sh) before running it.

---

## Try it without installing

If you already have Hyprland and Quickshell:

```sh
git clone https://github.com/erickm13/Salchipapa-Shell
cd Salchipapa-Shell

# Only the shell (island, launcher, settings…) on top of your current session.
# It reloads by itself when you save a .qml file.
qs -p shell/shell.qml

# The whole Hyprland config, from a free TTY (Ctrl+Alt+F3). Super+Shift+Q exits.
Hyprland -c "$PWD/hyprland.lua"
```

Some panels need the tools the installer brings (`matugen`, `cliphist`, `gpu-screen-recorder`,
`brightnessctl`…); without them those panels simply stay empty.

---

## Install

```sh
git clone https://github.com/erickm13/Salchipapa-Shell ~/proyects/Salchipapa-Shell
~/proyects/Salchipapa-Shell/install.sh      # as your user, it asks for sudo when needed
```

You can clone it anywhere: `~/.config/hypr` becomes a symlink to the repo, so **don't move or delete
the folder afterwards**. Reboot when it finishes; SDDM logs you into Hyprland and the first start
applies the wallpaper and the theme.

### What the installer does

| Step | Details |
|---|---|
| Packages | Hyprland, uwsm, SDDM, Quickshell, PipeWire, NetworkManager, Bluetooth, fonts, icons and everything the island and scripts use. GPU drivers by detection; `asusctl` only on ASUS laptops. |
| AUR | Installs `yay` if there is no AUR helper, then `qtengine`, Bibata cursor, `papirus-folders`, fonts, Spotify, Vesktop, VS Code and `linux-wallpaperengine-git`. |
| Your files | Fonts, wallpapers (`~/Pictures/Wallpapers`), avatar (`~/.face`), shell settings, GTK, Qt, cursor, Thunar actions and bookmarks, imv as the image viewer. |
| Links | `~/.config/hypr` → this repo, `~/.config/uwsm` → `uwsm/`, scripts in `bin/` → `~/.local/bin`. |
| System | `multilib`, SDDM theme and default session, GRUB theme, `sudoers` rules, VirtualBox setup, services (NetworkManager, bluetooth, power-profiles-daemon, sddm). |
| Optional | At the end it offers to install [Salchipapa.Dots](https://github.com/erickm13/Salchipapa.Dots), my terminal setup (fish, foot, Neovim, CLI tools). Choose **Foot** as the terminal. |

- **Safe to re-run**: it skips what is already installed and only reports the steps that failed.
- **Backups**: anything it replaces is renamed to `<path>.bak-<date>`.
- **Log**: `~/.cache/salchipapa-shell/install-<date>.log`.

### Undo

There is no uninstaller. To go back, remove the links (`~/.config/hypr`, `~/.config/uwsm` and the
scripts in `~/.local/bin` that point to this repo), restore the `.bak-<date>` copies and pick another
session in SDDM.

---

## Keybinds

Press **`Super + /`** to open the full, searchable list. The main ones:

| Keys | Action |
|---|---|
| `Super + Return` | Terminal (foot) |
| `Super + Shift + Return` | Terminal with herdr |
| `Super + Space` | Launcher |
| `Super + I` | Settings |
| `Super + N` | Control center |
| `Super + T` / `Super + W` | Theme picker / wallpaper picker |
| `Super + A` | Music panel (lyrics, visualizer) |
| `Super + V` / `Super + .` | Clipboard history / emoji picker |
| `Super + Shift + Esc` | Performance monitor |
| `Super + Alt + P` or `Ctrl + Alt + Delete` | Power menu |
| `Super + Backspace` | Lock screen |
| `Super + B` / `Super + C` | Browser / VS Code |
| `Super + E` / `Super + Alt + E` | Files: yazi / Thunar |
| `Super + Q` | Close window |
| `Super + F` / `Super + Alt + F` | Fullscreen / maximize |
| `Super + Alt + Space` | Toggle floating |
| `Super + Shift + P` | Pin a floating window on every workspace |
| `Super + arrows` or `Super + H/J/K/L` | Move focus |
| `Super + Shift + arrows` | Move window |
| `Super + 1-0` / `Super + Shift + 1-0` | Go to / move window to workspace |
| `Ctrl + Super + ←/→` | Previous / next workspace |
| `Super + S` | Scratchpad |
| `Super + M` / `Super + D` | Spotify / Vesktop scratchpads |
| `Ctrl + Shift + Esc` | btop |
| `Super + Shift + S` | Screenshot: hover a window or drag a region |
| `Print` / `Super + Shift + Alt + S` | Full screen / region screenshot |
| `Super + Alt + R` / `Ctrl + Alt + R` | Record the screen with / without sound (again to stop) |
| `Super + Shift + Alt + R` | Record a region with sound |
| `Super + Shift + C` | Color picker |
| `Ctrl + Alt + C` | Clear notifications |
| `Super + Shift + R` | Restart the shell |
| `Super + Shift + Q` | Exit Hyprland |

---

## Customizing

- **Your settings** live in `~/.config/salchipapa-shell/config.json` and change from the Settings app.
  The installer only copies `defaults/config.json` when you don't have one.
- **Wallpapers**: add images to `~/Pictures/Wallpapers/<theme>/`. The folder decides which theme
  shows the wallpaper in the picker.
- **Themes**: palettes are in `shell/themes/schemes.json` and per-app files in `shell/themes/<theme>/`.
  See [`shell/themes/README.md`](shell/themes/README.md) to make your own.
- **Hyprland**: everything is split by topic in `lua/` (see below). Edit and save; Hyprland reloads.

---

## Repository structure

| Path | Contents |
|---|---|
| `hyprland.lua` | Entry point: only `require()`s the modules in `lua/` |
| `lua/` | Hyprland config by topic: `vars`, `monitors`, `env`, `general`, `misc`, `decoration`, `group`, `animations`, `input`, `windowrules`, `keybinds`, `autostart` |
| `shell/` | The Quickshell shell: `shell.qml` (entry), `common/` (config and theme), `services/` (audio, media, network, battery…), `designs/` (the island and its panels), `themes/` |
| `scripts/` | Screenshots, recording, theming (`apply-colors.sh`), wallpapers, lock screen, scratchpads, first run |
| `bin/` | Personal commands linked into `~/.local/bin` (SDDM/GRUB themes, Thunar actions) |
| `defaults/` | Starting settings the installer copies: shell, GTK, Qt, btop, Thunar, theme and wallpaper |
| `assets/` | Fonts (Google Sans Flex, Material Symbols) and avatar |
| `wallpapers/` | Wallpapers, copied to `~/Pictures/Wallpapers` |
| `grub/themes/` | GRUB themes |
| `uwsm/` | Session environment variables (→ `~/.config/uwsm`) |
| `systemd/` | User service that closes Chromium/Electron apps when you log out |
| `install.sh` | Installer for Arch Linux |

> The config uses Hyprland's **Lua** format (`hyprland.lua`); the old `.conf` format is removed in
> Hyprland 0.57.

---

## Credits

Created from scratch by **Salchipapa**. Built on:

- [Hyprland](https://hyprland.org/) and [Quickshell](https://quickshell.org/)
- [caelestia](https://github.com/caelestia-dots): inspiration for the curves and motion
- [qylock](https://github.com/Darkkal44/qylock): SDDM themes
- [linux-wallpaperengine](https://github.com/Almamu/linux-wallpaperengine): animated wallpapers
- [matugen](https://github.com/InioX/matugen): colors from the wallpaper
- GRUB themes belong to their authors (see each folder in `grub/themes/`) and wallpapers to their artists.

---

## License

This project is licensed under the [MIT License](LICENSE). Third-party GRUB and SDDM themes keep
their own licenses.
