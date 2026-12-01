<a id="readme-top"></a>

<div align="center">

[![Stars][stars-shield]][stars-url]
[![Last commit][commit-shield]][commit-url]
[![License][license-shield]][license-url]
[![Arch Linux][arch-shield]][arch-url]

<a href="https://github.com/erickm13/Salchipapa-Shell">
  <img src="images/logo.gif" alt="Salchipapa" width="96" height="96">
</a>

<h3 align="center">Salchipapa-Shell</h3>

<p align="center">
  A complete Hyprland desktop for Arch Linux, with its own Quickshell shell built around a Dynamic Island.
  <br />
  <a href="#installation"><strong>Install »</strong></a>
  <br />
  <br />
  <a href="#screenshots">Screenshots</a>
  &middot;
  <a href="#try-it-without-installing">Try it</a>
  &middot;
  <a href="#keybinds">Keybinds</a>
  &middot;
  <a href="https://github.com/erickm13/Salchipapa-Shell/issues/new?labels=bug">Report a bug</a>
</p>
</div>

<details>
  <summary>Table of Contents</summary>
  <ol>
    <li>
      <a href="#about-the-project">About The Project</a>
      <ul>
        <li><a href="#screenshots">Screenshots</a></li>
        <li><a href="#features">Features</a></li>
        <li><a href="#built-with">Built With</a></li>
      </ul>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
        <li><a href="#prerequisites">Prerequisites</a></li>
        <li><a href="#try-it-without-installing">Try it without installing</a></li>
        <li><a href="#installation">Installation</a></li>
      </ul>
    </li>
    <li>
      <a href="#usage">Usage</a>
      <ul>
        <li><a href="#keybinds">Keybinds</a></li>
        <li><a href="#customizing">Customizing</a></li>
      </ul>
    </li>
    <li><a href="#repository-structure">Repository Structure</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

---

## About The Project

Salchipapa-Shell is a [Hyprland](https://hyprland.org/) desktop built from scratch: a modular Lua
config plus its own shell written in [Quickshell](https://quickshell.org/). Everything happens in a
**Dynamic Island** at the top of the screen. Animations follow the Material 3 curves of
[caelestia](https://github.com/caelestia-dots), but the shell is independent from it.

It pairs with [Salchipapa.Dots](https://github.com/erickm13/Salchipapa.Dots), my terminal setup
(fish, foot, Neovim…), which the installer offers at the end.

### Screenshots

<p align="center">
  <img src="images/desktop.jpg" alt="Desktop">
</p>

<table>
  <tr>
    <td align="center" width="50%"><img src="images/island.jpg" alt="Dynamic Island (hover)"><br><sub><b>Dynamic Island (hover)</b></sub></td>
    <td align="center" width="50%"><img src="images/control-center.jpg" alt="Control center"><br><sub><b>Control center</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="images/launcher.jpg" alt="Launcher"><br><sub><b>Launcher</b></sub></td>
    <td align="center" width="50%"><img src="images/music.jpg" alt="Music panel with synced lyrics"><br><sub><b>Music panel with synced lyrics</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="images/settings.jpg" alt="Settings"><br><sub><b>Settings</b></sub></td>
    <td align="center" width="50%"><img src="images/wallpapers.jpg" alt="Wallpaper picker"><br><sub><b>Wallpaper picker</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="images/themes.jpg" alt="Theme picker"><br><sub><b>Theme picker</b></sub></td>
    <td align="center" width="50%"><img src="images/performance.jpg" alt="Performance monitor"><br><sub><b>Performance monitor</b></sub></td>
  </tr>
  <tr>
    <td align="center" width="50%"><img src="images/keybinds.jpg" alt="Keybind glossary"><br><sub><b>Keybind glossary</b></sub></td>
    <td align="center" width="50%"><img src="images/terminal.jpg" alt="Terminal with key-cast overlay"><br><sub><b>Terminal with key-cast overlay</b></sub></td>
  </tr>
</table>

### Features

- **Dynamic Island**: a floating pill at the top that expands on hover (workspaces, clock, window
  title, battery, network, CPU, RAM, volume) and peeks on its own for song changes, volume and
  notifications. Everything else opens inside it:
  - app launcher, clipboard history, emoji picker, power menu
  - control center (Wi-Fi, Bluetooth, sound, display, night light, power profiles)
  - music panel with synced lyrics and a visualizer
  - performance monitor (CPU, GPU, RAM, disks, fans, network)
  - searchable keybind glossary for Hyprland, Neovim, VS Code, the terminal and more
  - wallpaper picker, with animated wallpapers from Wallpaper Engine if you install
    [linux-wallpaperengine](https://github.com/Almamu/linux-wallpaperengine)
  - screen recording timer, download notifications, key-press overlay
- **English and Spanish**: pick the language in *Settings → System* (or *Auto*, from your system); it
  switches live, including dates, the lock screen and the keybind glossary.
- **Welcome guide** on your first login: choose the language, color theme and mascot on the first page,
  then a page per part of the island, each with its shortcuts and a *Try it* button that opens it, plus
  how to add wallpapers. Open it again with
  `qs ipc --path ~/.config/hypr/shell/shell.qml call salchipapa-welcome open`.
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

### Built With

* [![Hyprland][hyprland-shield]][hyprland-url]
* [![Quickshell][quickshell-shield]][quickshell-url]
* [![Lua][lua-shield]][lua-url]
* [![Bash][bash-shield]][bash-url]
* [![Python][python-shield]][python-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Getting Started

### Prerequisites

- **Arch Linux**, ideally a fresh install (the installer uses `pacman` and the AUR).
- A normal user with `sudo`. **Do not run the installer as root.**
- An internet connection.
- Any GPU: Intel, AMD and NVIDIA drivers are picked automatically (`nvidia-open`, or the DKMS
  version on non-default kernels). In a VM it falls back to generic Mesa.

> [!WARNING]
> This sets up a **whole desktop**, not just a theme. Besides your user files it changes system
> settings: it enables `multilib`, replaces the **SDDM** and **GRUB** themes, adds two `sudoers`
> rules (folder icon colors and the login/boot theme switcher; each one only runs a small root-owned
> helper in `/usr/local/bin` that accepts a validated name) and enables services. It installs what the
> shell needs and nothing else: your own apps are up to you. Anything it replaces in your home is backed up
> first, but it is meant for a machine you are setting up, not one you depend on.
> Read [`install.sh`](install.sh) before running it.

### Try it without installing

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

### Installation

From a fresh Arch Linux to the desktop in five steps. No desktop environment is needed beforehand:
everything runs from the text console (TTY).

**1. Install Arch Linux.** With [`archinstall`](https://wiki.archlinux.org/title/Archinstall) a
**minimal** profile is enough. Create a normal user with `sudo` rights, and pick **NetworkManager**
as the network configuration so you are online after the first boot. A minimal install from the
[installation guide](https://wiki.archlinux.org/title/Installation_guide) works too.

**2. Log in on the TTY and get online.** Log in as your normal user (not root). With a cable you are
usually online already; for Wi-Fi use `nmtui` (NetworkManager) or `iwctl` (iwd). Check it with:

```sh
ping -c 3 archlinux.org
```

**3. Run the bootstrap**, as your normal user:

```sh
curl -fsSL https://raw.githubusercontent.com/erickm13/Salchipapa-Shell/main/bootstrap.sh | bash
```

[`bootstrap.sh`](bootstrap.sh) checks that you are on Arch, online and not root, installs `git`,
clones the repo into `~/.local/share/salchipapa-shell` (or `$SALCHIPAPA_SHELL_DIR`) and opens the
installer. It asks for your password when it needs `sudo`.

**4. Pick Install in the menu.** It takes a while: it installs the packages, builds Quickshell from
the AUR and sets up the system. Each step shows ✔ or ✖, and at the end you get a summary with any
step that failed (run it again to retry them). Then it offers:
- **Salchipapa.Dots**, my terminal setup (fish, foot, Neovim, CLI tools). Choose **Foot** as the terminal.
- **A reboot**.

**5. Reboot and log in.** Log in on SDDM (the Hyprland session is already selected). The first start applies the wallpaper and
the theme, and a **welcome guide** lets you choose the language, color theme and mascot, then walks
you through the island.

Prefer to read the script before running it? The bootstrap only does this:

```sh
sudo pacman -S --needed git
git clone https://github.com/erickm13/Salchipapa-Shell ~/.local/share/salchipapa-shell
~/.local/share/salchipapa-shell/install.sh
```

To **update** later, run the bootstrap again (it pulls the clone) or open the installer and pick
**Update**:

```sh
~/.local/share/salchipapa-shell/install.sh
```

The installer starts with a menu:

| Option | What it does |
|---|---|
| **Install** | The full setup below. At the end it offers Salchipapa.Dots and a reboot |
| **Update** | Pulls the latest version and applies it again (safe to repeat) |
| **Uninstall** | Removes what it set up (links, scripts, sudo rules, SDDM/GRUB themes) and restores your backups. Packages stay |
| **Salchipapa.Dots** | Installs or updates only the terminal setup |

Skip the menu with an argument: `install.sh install`, `update`, `uninstall` or `dots`.

`~/.config/hypr` becomes a symlink to the clone, so **don't move or delete that folder afterwards**.
Reopen the welcome guide any time with `qs ipc --path ~/.config/hypr/shell/shell.qml call salchipapa-welcome open`.

#### What the installer does

| Step | Details |
|---|---|
| Packages | Hyprland, uwsm, SDDM, Quickshell, PipeWire, NetworkManager, Bluetooth, fonts, icons and everything the island and scripts use. GPU drivers by detection; `asusctl` only on ASUS laptops. |
| AUR | Installs `yay` if there is no AUR helper, then `quickshell-git` (built against your Qt, so a Qt update never leaves you without the shell), `qtengine`, Bibata cursor, `papirus-folders` and fonts. |
| Your files | Fonts, a starter wallpaper and avatar with the mascot (`~/Pictures/Wallpapers/salchipapa/`, `~/.face`), shell settings, GTK, Qt, cursor, Thunar actions and bookmarks, imv as the image viewer. |
| Links | `~/.config/hypr` → this repo, `~/.config/uwsm` → `uwsm/`, scripts in `bin/` → `~/.local/bin`. |
| System | `multilib`, SDDM theme and default session, GRUB theme, `sudoers` rules, services (NetworkManager, bluetooth, power-profiles-daemon, sddm). |
| Optional | At the end it offers to install [Salchipapa.Dots](https://github.com/erickm13/Salchipapa.Dots), my terminal setup (fish, foot, Neovim, CLI tools). Choose **Foot** as the terminal. |

- **Safe to re-run**: it skips what is already installed and only reports the steps that failed.
- **Backups**: anything it replaces is renamed to `<path>.bak-<date>`.
- **Log**: `~/.cache/salchipapa-shell/install-<date>.log`.

#### Good to know

- **Trash**: files older than 30 days are emptied from the trash on every login (`trash-empty 30`
  in `lua/autostart.lua`).
- **Clipboard history**: everything you copy, text and images, is kept by `cliphist` (`Super + V`).
  Delete an entry with `Del` in the panel, or wipe it all with `cliphist wipe`.
- **Lyrics**: the music panel looks up synced lyrics on [LRCLIB](https://lrclib.net) with the
  song's title and artist.
- **Apps for some shortcuts** are not installed, install the ones you want: Spotify (`Super + M`),
  Vesktop (`Super + D`), VS Code (`Super + C`). Without them the shortcut just tells you the app is
  missing. `Super + Shift + Return` (herdr) and `Super + Alt + I` (opencode) need tools that come
  with Salchipapa.Dots, which the installer offers at the end. (My own apps are in
  [`extras/salchipapa-apps.sh`](extras/salchipapa-apps.sh); the installer never runs it.)
- **Virtual machines**: in VirtualBox and VMware the shell is drawn in software (the virtual GPU
  makes Hyprland drop it), so it is slower there. Force it on or off with `SALCHIPAPA_SOFTWARE_GL=1` or `0`.

#### Undo

Run the installer and pick **Uninstall** (or `install.sh uninstall`), then choose another session in
SDDM. Your settings (`~/.config/salchipapa-shell`), the packages and the clone are left for you to remove.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Usage

### Keybinds

Press **`Super + /`** to open the full, searchable list. The main ones:

| Keys | Action |
|---|---|
| `Super + Return` | Terminal (foot) |
| `Super + Shift + Return` | Terminal with herdr (from Salchipapa.Dots) |
| `Super + Space` | Launcher |
| `Super + I` | Settings |
| `Super + N` | Control center |
| `Super + T` / `Super + W` | Theme picker / wallpaper picker |
| `Super + A` | Music panel (lyrics, visualizer) |
| `Super + V` / `Super + .` | Clipboard history / emoji picker |
| `Super + Shift + Esc` | Performance monitor |
| `Super + Alt + P` or `Ctrl + Alt + Delete` | Power menu |
| `Super + Backspace` | Lock screen |
| `Super + B` / `Super + C` | Browser (Firefox) / VS Code, if installed |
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
| `Super + M` / `Super + D` | Spotify / Vesktop scratchpads, if installed |
| `Ctrl + Shift + Esc` | btop |
| `Super + Shift + S` | Screenshot: hover a window or drag a region |
| `Print` / `Super + Shift + Alt + S` | Full screen / region screenshot |
| `Super + Alt + R` / `Ctrl + Alt + R` | Record the screen with / without sound (again to stop) |
| `Super + Shift + Alt + R` | Record a region with sound |
| `Super + Shift + C` | Color picker |
| `Ctrl + Alt + C` | Clear notifications |
| `Super + Shift + R` | Restart the shell |
| `Super + Shift + Q` | Exit Hyprland |

### Customizing

- **Your settings** live in `~/.config/salchipapa-shell/config.json` and change from the Settings app.
  The installer only copies `defaults/config.json` when you don't have one.
- **Wallpapers**: the repo only ships a starter wallpaper with the mascot. Add your own images to
  `~/Pictures/Wallpapers/<theme>/` (for example `~/Pictures/Wallpapers/gruvbox/`); the folder decides
  which theme shows each wallpaper in the picker (`Super + W`). [wallhaven.cc](https://wallhaven.cc)
  is a good place to find them. The ones in the screenshots are not included.
- **Themes**: palettes are in `shell/themes/schemes.json` and per-app files in `shell/themes/<theme>/`.
  See [`shell/themes/README.md`](shell/themes/README.md) to make your own.
- **Hyprland**: everything is split by topic in `lua/` (see below). Edit and save; Hyprland reloads.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Repository Structure

| Path | Contents |
|---|---|
| `hyprland.lua` | Entry point: only `require()`s the modules in `lua/` |
| `lua/` | Hyprland config by topic: `vars`, `monitors`, `env`, `general`, `misc`, `decoration`, `group`, `animations`, `input`, `windowrules`, `keybinds`, `autostart` |
| `shell/` | The Quickshell shell: `shell.qml` (entry), `common/` (config and theme), `services/` (audio, media, network, battery…), `designs/` (the island and its panels), `themes/` |
| `scripts/` | Screenshots, recording, theming (`apply-colors.sh`), wallpapers, lock screen, scratchpads, first run |
| `bin/` | Personal commands linked into `~/.local/bin` (SDDM/GRUB themes, Thunar actions) |
| `defaults/` | Starting settings the installer copies: shell, GTK, Qt, btop, Thunar, theme and wallpaper |
| `assets/` | Fonts (Google Sans Flex, Material Symbols), the starter wallpaper and the avatar |
| `grub/themes/` | GRUB themes |
| `uwsm/` | Session environment variables (→ `~/.config/uwsm`) |
| `systemd/` | User service that closes Chromium/Electron apps when you log out |
| `extras/` | My personal apps (`salchipapa-apps.sh`), not run by the installer |
| `install.sh` | Installer for Arch Linux |
| `bootstrap.sh` | One-line install: clones the repo and runs `install.sh` |

> The config uses Hyprland's **Lua** format (`hyprland.lua`); the old `.conf` format is removed in
> Hyprland 0.57.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

This is my personal desktop, but issues and pull requests are welcome. If something fails, open an
[issue](https://github.com/erickm13/Salchipapa-Shell/issues/new?labels=bug) with the install log
(`~/.cache/salchipapa-shell/install-<date>.log`).

---

## License

Distributed under the MIT License. See [`LICENSE`](LICENSE) for more information. Third-party GRUB
and SDDM themes keep their own licenses.

---

## Acknowledgments

Created from scratch by **Salchipapa** · [@erickm13](https://github.com/erickm13)

* [Hyprland](https://hyprland.org/) and [Quickshell](https://quickshell.org/)
* [caelestia](https://github.com/caelestia-dots): inspiration for the curves and motion
* [qylock](https://github.com/Darkkal44/qylock): SDDM themes
* [linux-wallpaperengine](https://github.com/Almamu/linux-wallpaperengine): optional animated wallpapers (not installed by default)
* [matugen](https://github.com/InioX/matugen): colors from the wallpaper
* GRUB themes belong to their authors (see each folder in `grub/themes/`)
* [Best-README-Template](https://github.com/othneildrew/Best-README-Template) for this README's layout

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
[stars-shield]: https://img.shields.io/github/stars/erickm13/Salchipapa-Shell?style=for-the-badge
[stars-url]: https://github.com/erickm13/Salchipapa-Shell/stargazers
[commit-shield]: https://img.shields.io/github/last-commit/erickm13/Salchipapa-Shell?style=for-the-badge
[commit-url]: https://github.com/erickm13/Salchipapa-Shell/commits/main
[license-shield]: https://img.shields.io/github/license/erickm13/Salchipapa-Shell?style=for-the-badge
[license-url]: https://github.com/erickm13/Salchipapa-Shell/blob/main/LICENSE
[arch-shield]: https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white
[arch-url]: https://archlinux.org/
[hyprland-shield]: https://img.shields.io/badge/Hyprland-58E1FF?style=for-the-badge&logo=hyprland&logoColor=black
[hyprland-url]: https://hyprland.org/
[quickshell-shield]: https://img.shields.io/badge/Quickshell_(QML)-41CD52?style=for-the-badge&logo=qt&logoColor=white
[quickshell-url]: https://quickshell.org/
[lua-shield]: https://img.shields.io/badge/Lua-2C2D72?style=for-the-badge&logo=lua&logoColor=white
[lua-url]: https://www.lua.org/
[bash-shield]: https://img.shields.io/badge/Bash-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white
[bash-url]: https://www.gnu.org/software/bash/
[python-shield]: https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white
[python-url]: https://www.python.org/
