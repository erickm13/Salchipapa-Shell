#!/usr/bin/env bash
# Salchipapa-Shell — instalador para un Arch Linux limpio.
# Deja el escritorio como en el equipo original: Hyprland + Quickshell, fuentes, fondos, tema,
# GTK/Qt, SDDM y servicios. Al final ofrece instalar Salchipapa.Dots (fish, foot, kitty, nvim…).
#
# Uso:  ./install.sh      (como tu usuario, NO con sudo: pedirá la contraseña cuando haga falta)
# Se puede repetir: lo ya instalado se salta y lo que reemplaza se respalda como <ruta>.bak-<fecha>.
set -Eeuo pipefail

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
DOTS_DIR="${SALCHIPAPA_DOTS:-$HOME/Documents/Salchipapa.Dots}"
DOTS_URL="https://github.com/erickm13/Salchipapa.Dots.git"
QYLOCK_URL="https://github.com/Darkkal44/qylock.git"
QYLOCK_REV="db61a972b4b23728d9944a906e70029ca8a5899d" # versión probada del tema de SDDM
SDDM_THEME="enfield"
GRUB_THEME_NAME="minegrub-world-selection" # de grub/themes/
STAMP="$(date +%Y%m%d-%H%M%S)"
LOG_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/salchipapa-shell"
LOG="$LOG_DIR/install-$STAMP.log"
STATE="$HOME/.local/state/salchipapa-shell"
FAILED=()

# Paquetes de los repos oficiales
PKGS=(
    base-devel git curl rsync
    # Compositor, sesión y shell
    hyprland uwsm sddm polkit xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    xdg-terminal-exec # uwsm abre con él las apps de terminal del launcher (Yazi, btop…)
    qt6-wayland qt6-5compat qt6-svg qt6-imageformats qt6-multimedia qt6-multimedia-ffmpeg qt5-wayland
    # Vídeo del tema de SDDM
    gst-plugins-base gst-plugins-good gst-plugins-bad gst-plugins-ugly
    # Gráficos comunes (los drivers de cada GPU se añaden en detect_gpu)
    mesa lib32-mesa vulkan-icd-loader lib32-vulkan-icd-loader libva-utils
    # Audio (sof-firmware: micro y altavoces de portátiles Intel), red, bluetooth, energía, brillo
    pipewire pipewire-pulse pipewire-audio pipewire-alsa pipewire-jack wireplumber libcanberra sound-theme-freedesktop
    sof-firmware alsa-ucm-conf xdg-user-dirs
    networkmanager bluez bluez-utils upower power-profiles-daemon brightnessctl
    # Lo que usan los scripts y la isla
    matugen jq python imagemagick grim slurp swappy wl-clipboard cliphist hyprpicker
    libnotify gnome-keyring trash-cli glib2 dconf
    fish # varios scripts de bin/ son de fish
    # Apps de los atajos
    foot kitty fuzzel yazi btop firefox pavucontrol thunar
    gpu-screen-recorder # grabar pantalla (scripts/record.sh)
    hyprsunset # luz nocturna del centro de control
    qps showmethekey # Ctrl+Alt+Esc, Super+Alt+Shift+K
    wtype # el selector de emojis escribe el elegido en la ventana
    # Thunar: miniaturas, montaje de USB/móvil (MTP, iPhone) y discos NTFS
    tumbler ffmpegthumbnailer thunar-volman gvfs gvfs-mtp gvfs-afc ntfs-3g xdg-utils
    # Thunar: menú de comprimidos (Extract here, Create archive) y acciones de defaults/thunar/uca.xml
    # (bin/extract-to-folder, bin/thunar-action: PDF con ghostscript, imágenes con imagemagick/swappy)
    thunar-archive-plugin file-roller libarchive ghostscript xfconf
    imv # visor de imágenes por defecto (imv-dir: pasa con ← → por las de la carpeta)
    cava # visualizador del panel de música (Super+A)
    zenity # elegir la foto de perfil en Ajustes > Lock Screen
    ddcutil # brillo de monitores externos por DDC/CI (trae su regla udev e i2c-dev)
    # Temas e iconos
    papirus-icon-theme adw-gtk-theme
    # Fuentes
    noto-fonts noto-fonts-emoji adwaita-fonts inter-font ttf-cascadia-code-nerd ttf-material-symbols-variable
    ttf-jetbrains-mono-nerd # la de foot
)
# Paquetes de AUR (se instalan de uno en uno: si falla uno, siguen los demás)
# Solo lo que usa la shell: las apps personales (Spotify, Vesktop, VS Code, Wallpaper Engine, VirtualBox…)
# no las instala este script, cada uno pone las suyas (las mías: extras/salchipapa-apps.sh)
AUR_PKGS=(qtengine bibata-cursor-theme-bin papirus-folders otf-geist ttf-rubik-vf)

# ── Salida ────────────────────────────────────────────────────────
BOLD=$'\e[1m' DIM=$'\e[2m' RED=$'\e[31m' GREEN=$'\e[32m' YELLOW=$'\e[33m' CYAN=$'\e[36m' RESET=$'\e[0m'
section() { echo -e "\n${CYAN}${BOLD}▌ $1${RESET}"; }
ok() { echo -e "  ${GREEN}✔${RESET} $1"; }
warn() { echo -e "  ${YELLOW}⚠${RESET} $1"; }
fail() { echo -e "  ${RED}✖${RESET} $1"; }

# Cabecera: la mascota de la isla (shell/assets/mascot/salchipapa.png) en medios bloques de color
show_header() {
    local art=(
        $'      \e[38;2;250;205;72m██\e[0m    \e[38;2;250;205;72m██\e[0m'
        $'      \e[38;2;250;205;72m██\e[0m    \e[38;2;250;205;72m██\e[0m\e[38;2;218;165;34m██\e[0m'
        $'    \e[38;2;222;104;62m████████████\e[0m'
        $'  \e[38;2;222;104;62m██\e[0m\e[38;2;244;152;112m██\e[0m\e[38;2;222;104;62m████████████\e[0m'
        $'  \e[38;2;222;104;62m██\e[0m\e[38;2;244;152;112m██\e[0m\e[38;2;222;104;62m████\e[0m\e[38;2;255;255;255m██\e[0m\e[38;2;40;24;20m██\e[0m\e[38;2;255;255;255m██\e[0m\e[38;2;40;24;20m██\e[0m'
        $'  \e[38;2;222;104;62m██\e[0m\e[38;2;244;152;112m██\e[0m\e[38;2;222;104;62m████\e[0m\e[38;2;40;24;20m████████\e[0m'
        $'  \e[38;2;222;104;62m████████████████\e[0m'
        $'  \e[38;2;222;104;62m████████████\e[0m\e[38;2;40;24;20m██\e[0m\e[38;2;222;104;62m██\e[0m'
        $'  \e[38;2;170;70;36m██\e[0m\e[38;2;222;104;62m████████████\e[0m\e[38;2;170;70;36m██\e[0m'
        $'    \e[38;2;170;70;36m████████████\e[0m'
        $'    \e[38;2;218;165;34m██\e[0m        \e[38;2;218;165;34m██\e[0m'
        $'    \e[38;2;250;205;72m████\e[0m      \e[38;2;250;205;72m████\e[0m'
    )
    local text=("" "" "" "" ""
        "${CYAN}${BOLD}S A L C H I P A P A . S H E L L${RESET}"
        "${DIM}Hyprland + Quickshell · installer${RESET}")
    local i
    echo
    for i in "${!art[@]}"; do
        # el arte ocupa 18 columnas: el texto va siempre en la misma
        printf '%s\e[19G    %s\n' "${art[$i]}" "${text[$i]:-}"
    done
    echo -e "  ${DIM}──────────────────────────────────────────────${RESET}"
}

# step "descripción" comando...: lo ejecuta mostrando su salida (y al log) y anota si falla.
# SALCHIPAPA_QUIET=1: solo ✔/✖ por paso, la salida va solo al log
step() {
    local desc="$1" rcf rc
    shift
    echo "── $desc" >>"$LOG"
    rcf="$(mktemp)"
    # Subshell con su propio `set -e`: el paso se corta en el primer error. El código de salida va a un
    # archivo para que mostrar la salida (tee) no cambie qué cuenta como fallo.
    # (El paso no puede ir dentro de un && / ||: ahí bash ignora su `set -e` y seguiría tras un error.)
    if [ "${SALCHIPAPA_QUIET:-0}" = 1 ]; then
        (
            set +e
            (
                set -e
                "$@"
            ) >>"$LOG" 2>&1
            echo $? >"$rcf"
        )
    else
        # La salida de cada paso, en vivo y en gris debajo de su título (y también en el log)
        echo -e "  ${CYAN}▸${RESET} $desc"
        (
            set +e
            (
                set -e
                "$@"
            ) 2>&1
            echo $? >"$rcf"
        ) | tee -a "$LOG" | sed -u "s/^/    ${DIM}│ /; s/\$/${RESET}/"
    fi
    rc="$(cat "$rcf")"
    rm -f "$rcf"
    if [ "$rc" -eq 0 ]; then
        ok "$desc"
    else
        fail "$desc ${DIM}(see the log)${RESET}"
        FAILED+=("$desc")
    fi
}

ask() { # ask "pregunta" -> 0 si responde sí
    local r
    while true; do
        read -rp "  $1 [y/n]: " r </dev/tty || return 1 # sin terminal: no
        case "${r,,}" in
        s | si | sí | y | yes) return 0 ;;
        n | no) return 1 ;;
        esac
    done
}

# Respaldar <ruta> si existe y no es ya lo que queremos poner
backup() {
    if [ -e "$1" ] || [ -L "$1" ]; then
        mv "$1" "$1.bak-$STAMP"
        echo "backed up: $1 -> $1.bak-$STAMP"
    fi
}

# Enlazar <destino> -> <origen> (respaldando lo que hubiera)
link() {
    local src="$1" dst="$2"
    [ "$(readlink -f "$dst" 2>/dev/null)" = "$(readlink -f "$src")" ] && return 0
    mkdir -p "$(dirname "$dst")"
    backup "$dst"
    ln -s "$src" "$dst"
}

# Copiar <origen> a <destino> si cambia (respaldando la versión anterior)
put() {
    local src="$1" dst="$2"
    [ -f "$dst" ] && cmp -s "$src" "$dst" && return 0
    mkdir -p "$(dirname "$dst")"
    backup "$dst"
    cp "$src" "$dst"
}

# ── Pasos ─────────────────────────────────────────────────────────
# multilib (paquetes lib32-*: drivers de 32 bits para Steam/Wine) viene desactivado en Arch
enable_multilib() {
    grep -q '^\[multilib\]' /etc/pacman.conf && return 0
    if grep -q '^#\[multilib\]' /etc/pacman.conf; then
        sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    else
        printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
    fi
    grep -q '^\[multilib\]' /etc/pacman.conf
}

# Drivers según las GPU que haya (por PCI: clase 0x03 = pantalla; 8086 Intel, 1002 AMD, 10de NVIDIA)
GPUS=()
detect_gpu() {
    local d vendor
    for d in /sys/bus/pci/devices/*; do
        [[ "$(cat "$d/class")" == 0x03* ]] || continue
        vendor="$(cat "$d/vendor")"
        case "$vendor" in
        0x8086) GPUS+=(intel) ;;
        0x1002) GPUS+=(amd) ;;
        0x10de) GPUS+=(nvidia) ;;
        esac
    done
    if [[ " ${GPUS[*]} " == *" intel "* ]]; then
        PKGS+=(intel-media-driver vulkan-intel lib32-vulkan-intel)
    fi
    if [[ " ${GPUS[*]} " == *" amd "* ]]; then
        PKGS+=(vulkan-radeon lib32-vulkan-radeon)
    fi
    if [[ " ${GPUS[*]} " == *" nvidia "* ]]; then
        # nvidia-open es para el kernel `linux`; con otros kernels (zen, lts…) hace falta la versión dkms
        local kernels
        # (pacman -Qq falla si alguno no está instalado: || true para que set -e no corte el script)
        kernels="$( (pacman -Qq linux linux-lts linux-zen linux-hardened 2>/dev/null || true) | tr '\n' ' ')"
        if [ -z "$kernels" ] || [ "$kernels" = "linux " ]; then
            PKGS+=(nvidia-open)
        else
            PKGS+=(nvidia-open-dkms)
            for k in $kernels; do PKGS+=("$k-headers"); done
        fi
        PKGS+=(nvidia-utils lib32-nvidia-utils libva-nvidia-driver egl-wayland nvidia-prime)
    fi
}


# NVIDIA: cargar sus módulos al arrancar (KMS temprano, evita pantalla negra al iniciar Hyprland)
setup_nvidia_initramfs() {
    local conf=/etc/mkinitcpio.conf.d/nvidia.conf
    [ -f "$conf" ] && return 0
    grep -q '^MODULES=.*nvidia_drm' /etc/mkinitcpio.conf && return 0
    echo 'MODULES+=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)' | sudo tee "$conf" >/dev/null
    sudo mkinitcpio -P
}

install_pacman() {
    local missing
    mapfile -t missing < <(pacman -T "${PKGS[@]}" || true)
    sudo pacman -Syu --noconfirm ${missing[@]+"${missing[@]}"}
}

# Arch trae `debug` en las OPTIONS de makepkg: cada paquete de AUR genera e instala además su
# -debug (llegaron a ocupar 2 GB). Se desactiva solo para el usuario, sin tocar /etc/makepkg.conf.
disable_makepkg_debug() {
    local f="$HOME/.config/pacman/makepkg.conf" opts
    opts=$(grep -E '^OPTIONS=' /etc/makepkg.conf | tail -1 | sed -E 's/([( ])debug([ )])/\1!debug\2/')
    [ -n "$opts" ] || return 0
    mkdir -p "$(dirname "$f")"
    if grep -q '^OPTIONS=' "$f" 2>/dev/null; then
        sed -i "s|^OPTIONS=.*|$opts|" "$f"
    else
        printf '# Sin paquetes -debug al compilar de AUR (Salchipapa-Shell install.sh)\n%s\n' "$opts" >>"$f"
    fi
}

install_aur_helper() {
    if command -v paru >/dev/null || command -v yay >/dev/null; then return 0; fi
    # sin `local`: el trap EXIT del paso (subshell) se ejecuta cuando la función ya terminó
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    git clone --depth=1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
    (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
}

mark_explicit() {
    local p names=()
    for p in "${PKGS[@]}" "${AUR_PKGS[@]}"; do
        # el nombre exacto o su variante -git/-bin (quickshell-git cubre quickshell)
        for q in "$p" "${p%-bin}" "$p-git" "$p-bin"; do
            # pacman -Qq devuelve el nombre real del que lo provee (quickshell -> quickshell-git)
            if q=$(pacman -Qq "$q" 2>/dev/null); then
                names+=("$q")
                break
            fi
        done
    done
    sudo pacman -D --asexplicit "${names[@]}"
}

# Quickshell desde git: el paquete oficial se compila contra una versión de Qt y, cuando Arch actualiza Qt
# antes de recompilarlo, la shell no arranca (pantalla vacía). quickshell-git se compila aquí, contra el
# Qt instalado. Si ya estaba el oficial se cambia; si la compilación falla, se vuelve a poner el oficial.
install_quickshell() {
    if [ "$(pacman -Qq quickshell 2>/dev/null)" = "quickshell" ]; then
        sudo pacman -Rdd --noconfirm quickshell
        aur_install quickshell-git || {
            sudo pacman -S --noconfirm quickshell
            return 1
        }
    else
        aur_install quickshell-git
    fi
}

aur_install() {
    # Ya instalado (también su variante sin -bin/-git, p. ej. papirus-folders-git)
    if [ -z "$(pacman -T "$1" || true)" ] || [ -z "$(pacman -T "${1%-bin}" || true)" ] ||
        [ -z "$(pacman -T "${1%-git}" || true)" ]; then
        echo "already installed: $1"
        return 0
    fi
    if command -v paru >/dev/null; then
        paru -S --needed --noconfirm --skipreview "$1"
    else
        yay -S --needed --noconfirm --answerdiff None --answerclean None "$1"
    fi
}

install_fonts() {
    install -Dm644 -t "$HOME/.local/share/fonts/SalchipapaShell" "$REPO"/assets/fonts/*
    fc-cache -f
}

install_wallpapers() {
    local dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Wallpapers"
    mkdir -p "$dir" "${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
    # Un fondo propio (la mascota) para el primer arranque; los demás los pone cada uno en
    # ~/Pictures/Wallpapers/<tema>/ (la carpeta decide con qué tema sale en Super+W)
    mkdir -p "$dir/salchipapa"
    [ -e "$dir/salchipapa/salchipapa-shell.jpg" ] || cp "$REPO/assets/wallpaper.jpg" "$dir/salchipapa/salchipapa-shell.jpg"
    [ -e "$HOME/.face" ] || cp "$REPO/assets/face.png" "$HOME/.face"
}

install_configs() {
    link "$REPO" "$HOME/.config/hypr"
    link "$REPO/uwsm" "$HOME/.config/uwsm"
    # Ajustes de la shell: solo si no hay unos propios
    [ -f "$HOME/.config/salchipapa-shell/config.json" ] ||
        install -Dm644 "$REPO/defaults/config.json" "$HOME/.config/salchipapa-shell/config.json"
    put "$REPO/defaults/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/settings.ini"
    put "$REPO/defaults/gtk-4.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
    put "$REPO/defaults/qtengine/config.json" "$HOME/.config/qtengine/config.json"
    # Apps GTK4/libadwaita con el mismo tema que GTK3
    link /usr/share/themes/adw-gtk3-dark/gtk-4.0/assets "$HOME/.config/gtk-4.0/assets"
    link /usr/share/themes/adw-gtk3-dark/gtk-4.0/gtk-dark.css "$HOME/.config/gtk-4.0/gtk-dark.css"
    # Perfiles de monitor (scripts/monitor-autodetect) y configuraciones guardadas
    for f in display-profiles.json display-setups.json; do
        [ -f "$HOME/.config/salchipapa-shell/$f" ] || install -Dm644 "$REPO/defaults/$f" "$HOME/.config/salchipapa-shell/$f"
    done
    # btop (Ctrl+Shift+Esc): si ~/.config/btop era un enlace a otro escritorio, se respalda entero
    [ -L "$HOME/.config/btop" ] && backup "$HOME/.config/btop"
    [ -f "$HOME/.config/btop/btop.conf" ] || install -Dm644 "$REPO/defaults/btop/btop.conf" "$HOME/.config/btop/btop.conf"
    # Terminal para las apps con Terminal=true (xdg-terminal-exec): foot, como Super+Return
    [ -f "$HOME/.config/xdg-terminals.list" ] || printf 'foot.desktop\n' >"$HOME/.config/xdg-terminals.list"
    # Thunar: acciones propias (terminal, nvim, copiar ruta, extraer, PDF ▸, Image ▸)
    link "$REPO/defaults/thunar/uca.xml" "$HOME/.config/Thunar/uca.xml"
    # Marcadores de Thunar/GTK: solo si no hay unos propios (llevan la ruta del home)
    [ -f "$HOME/.config/gtk-3.0/bookmarks" ] || printf 'file://%s/%s\n' \
        "$HOME" Downloads "$HOME" Documents "$HOME" Pictures "$HOME" Videos "$HOME" Music >"$HOME/.config/gtk-3.0/bookmarks"
    # Cursor también para apps X11
    mkdir -p "$HOME/.icons/default"
    printf '[Icon Theme]\nName=Default\nInherits=Bibata-Modern-Classic\n' >"$HOME/.icons/default/index.theme"
}

# Scripts de bin/ -> ~/.local/bin (enlaces). Si ya hay uno igual se reemplaza sin respaldo.
install_bin() {
    local f dst
    mkdir -p "$HOME/.local/bin"
    for f in "$REPO"/bin/*; do
        dst="$HOME/.local/bin/$(basename "$f")"
        [ -f "$dst" ] && [ ! -L "$dst" ] && cmp -s "$f" "$dst" && rm "$dst"
        link "$f" "$dst"
    done
}

# Al cerrar sesión, cerrar también las apps de Chromium/Electron (se salen solas de la sesión)
install_session_cleanup() {
    local dir="$HOME/.config/systemd/user"
    install -Dm644 "$REPO/systemd/salchipapa-session-cleanup.service" "$dir/salchipapa-session-cleanup.service"
    # Activarlo = el enlace que crearía `systemctl --user enable`; así funciona aunque aún no haya
    # systemd de usuario (instalación sin la sesión iniciada, contenedor)
    mkdir -p "$dir/graphical-session.target.wants"
    ln -sf ../salchipapa-session-cleanup.service "$dir/graphical-session.target.wants/salchipapa-session-cleanup.service"
    systemctl --user daemon-reload 2>/dev/null || true
}

# Apps por defecto: imágenes con imv-dir (abre la carpeta y pasa con ← →)
set_default_apps() {
    local types
    types=$(sed -n 's/^MimeType=//p' /usr/share/applications/imv-dir.desktop | tr ';' ' ')
    # shellcheck disable=SC2086 # una palabra por tipo MIME
    xdg-mime default imv-dir.desktop $types
}

# Thunar: Desktop fuera de la barra lateral (Hyprland no usa el escritorio) y sin Red/Equipo
set_thunar_prefs() {
    dbus-run-session -- xfconf-query -c thunar -p /hidden-bookmarks -n -a \
        -t string -s network:/// -t string -s computer:/// -t string -s "file://$HOME/Desktop"
}

set_gsettings() {
    local s=org.gnome.desktop.interface gtk=adw-gtk3-dark
    # Al actualizar, mantener el tema GTK con los colores de la shell (Salchipapa-A/B, de apply-colors.sh)
    case "$(gsettings get $s gtk-theme 2>/dev/null)" in
    "'Salchipapa-A'" | "'Salchipapa-B'") gtk=$(gsettings get $s gtk-theme | tr -d "'") ;;
    esac
    dbus-run-session -- sh -ec "
        gsettings set $s gtk-theme '$gtk'
        gsettings set $s icon-theme 'Papirus-Dark'
        gsettings set $s cursor-theme 'Bibata-Modern-Classic'
        gsettings set $s cursor-size 24
        gsettings set $s color-scheme 'prefer-dark'
        gsettings set $s font-name 'Adwaita Sans 11'"
}

# Fondo y colores ya escritos para el primer arranque; first-run.sh los reaplica dentro de
# Hyprland (después de que Dots haya enlazado foot/kitty/fish).
prepare_theme() {
    local scheme wallpaper
    scheme=$(sed -n 's/^scheme=//p' "$REPO/defaults/theme")
    wallpaper=$(sed -n 's/^wallpaper=//p' "$REPO/defaults/theme")
    "$REPO/scripts/wallpaper.sh" "${XDG_PICTURES_DIR:-$HOME/Pictures}/Wallpapers/$wallpaper" nocolors
    [ "$scheme" = "dynamic" ] || dbus-run-session -- "$REPO/scripts/apply-colors.sh" scheme "$scheme"
    mkdir -p "$STATE"
    touch "$STATE/first-run"
}

# ASUS: ajustes de asusd (límite de carga, perfiles con/sin cargador). Las curvas de ventilador y
# el RGB del teclado dependen del modelo: solo se copian en la misma placa (defaults/asusd/BOARD).
install_asusd_config() {
    local src="$REPO/defaults/asusd" f
    sudo install -d /etc/asusd
    sudo install -m644 "$src/asusd.ron" /etc/asusd/asusd.ron
    if [ "$(cat /sys/class/dmi/id/board_name)" = "$(cat "$src/BOARD")" ]; then
        for f in "$src"/fan_curves.ron "$src"/aura_*.ron; do
            sudo install -m644 "$f" "/etc/asusd/$(basename "$f")"
        done
    else
        echo "different board: fan curves and RGB skipped"
    fi
    # No crítico: si asusd no está corriendo (o no hay systemd), lee los ajustes al arrancar
    sudo systemctl try-restart asusd.service || echo "asusd did not restart: it will pick up the settings on boot"
}

install_papirus_rule() {
    sudo bash "$REPO/scripts/instalar-papirus-sudo.sh"
}

install_sddm_theme() {
    # sin `local`: el trap EXIT del paso (subshell) se ejecuta cuando la función ya terminó
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    # Solo la carpeta del tema, de esa versión: el repo entero (todos los temas, con vídeos) pasa de
    # 1 GB; así baja unos 40 MB (descarga parcial + sparse checkout)
    git init -q "$tmp/qylock"
    git -C "$tmp/qylock" sparse-checkout set --no-cone "/themes/$SDDM_THEME/"
    git -C "$tmp/qylock" fetch -q --depth 1 --filter=blob:none "$QYLOCK_URL" "$QYLOCK_REV"
    git -C "$tmp/qylock" checkout -q FETCH_HEAD
    sudo rm -rf "/usr/share/sddm/themes/$SDDM_THEME"
    sudo mkdir -p /usr/share/sddm/themes /etc/sddm.conf.d
    sudo cp -r "$tmp/qylock/themes/$SDDM_THEME" "/usr/share/sddm/themes/$SDDM_THEME"
    printf '[Theme]\nCurrent=%s\n' "$SDDM_THEME" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
}

# Ajustes > Login & Boot: los helpers que cambian el tema de SDDM/GRUB van a /usr/local/bin
# (root) con una regla sudoers acotada a ellos, validada con visudo antes de instalarla.
install_theme_helpers() {
    local f rule=/etc/sudoers.d/salchipapa-boot-themes tmp
    for f in sddm-theme-apply grub-theme-apply; do
        sudo install -m755 -o root -g root "$REPO/bin/$f" "/usr/local/bin/$f"
    done
    tmp="$(mktemp)"
    printf '%s ALL=(root) NOPASSWD: /usr/local/bin/sddm-theme-apply, /usr/local/bin/grub-theme-apply\n' "$USER" >"$tmp"
    sudo visudo -cf "$tmp"
    sudo install -m440 -o root -g root "$tmp" "$rule"
    rm -f "$tmp"
}

# GRUB: temas de grub/themes/, el activo y los otros sistemas (Windows…) en el menú.
# Solo si el equipo arranca con GRUB (con systemd-boot se omite).
install_grub_theme() {
    if [ ! -d /boot/grub ] || ! command -v grub-mkconfig >/dev/null; then
        echo "no GRUB: skipped"
        return 0
    fi
    sudo pacman -S --needed --noconfirm os-prober
    sudo mkdir -p /boot/grub/themes
    sudo cp -r "$REPO"/grub/themes/. /boot/grub/themes/
    local theme="/boot/grub/themes/$GRUB_THEME_NAME/theme.txt" key val
    for kv in "GRUB_THEME=\"$theme\"" "GRUB_DISABLE_OS_PROBER=false" "GRUB_GFXMODE=auto" "GRUB_DISABLE_BOOTNEXT=true"; do
        key="${kv%%=*}"
        if grep -q "^#\?$key=" /etc/default/grub; then
            sudo sed -i "s|^#\?$key=.*|$kv|" /etc/default/grub
        else
            echo "$kv" | sudo tee -a /etc/default/grub >/dev/null
        fi
    done
    sudo grub-mkconfig -o /boot/grub/grub.cfg
}

# SDDM recuerda la última sesión y usuario: arrancar ya en "Hyprland (uwsm-managed)"
set_sddm_session() {
    sudo install -d -o sddm -g sddm /var/lib/sddm
    printf '[Last]\nSession=/usr/share/wayland-sessions/hyprland-uwsm.desktop\nUser=%s\n' "$USER" |
        sudo tee /var/lib/sddm/state.conf >/dev/null
    sudo chown sddm:sddm /var/lib/sddm/state.conf
}

enable_services() {
    sudo systemctl enable NetworkManager.service bluetooth.service power-profiles-daemon.service sddm.service
}

# ── Bienvenida ────────────────────────────────────────────────────
# Marca para que la guía (shell/designs/Welcome.qml) salga sola en el primer inicio de sesión
mark_welcome() {
    mkdir -p "$STATE"
    touch "$STATE/welcome"
}

# ── Acciones del menú ─────────────────────────────────────────────
# Instalar o actualizar: los pasos son seguros de repetir (lo instalado se salta)
do_install() {
    local mode="$1" # install | update
    need_network
    keep_sudo

    section "Packages"
    step "multilib repository (32-bit)" enable_multilib
    detect_gpu
    if [ ${#GPUS[@]} -gt 0 ]; then
        ok "GPU detected: ${GPUS[*]}"
    else
        warn "No GPU detected (virtual machine?): generic Mesa drivers; in VirtualBox/VMware the shell draws in software"
    fi
    IS_ASUS=0
    if grep -qi "asus" /sys/class/dmi/id/sys_vendor 2>/dev/null; then
        IS_ASUS=1
        PKGS+=(asusctl) # perfiles Turbo/Silencioso del centro de control, carga, ventiladores, RGB
    fi
    step "Official packages (${#PKGS[@]})" install_pacman
    if [[ " ${GPUS[*]} " == *" nvidia "* ]]; then
        step "NVIDIA: modules at boot (mkinitcpio)" setup_nvidia_initramfs
    fi
    step "AUR without -debug packages (user makepkg)" disable_makepkg_debug
    step "AUR helper" install_aur_helper
    step "Quickshell (quickshell-git, built against your Qt)" install_quickshell
    for p in "${AUR_PKGS[@]}"; do
        step "AUR: $p" aur_install "$p"
    done
    step "Mark the packages as explicitly installed" mark_explicit

    section "User files"
    step "Fonts (Google Sans Flex, Material Symbols)" install_fonts
    step "Wallpaper and avatar" install_wallpapers
    step "Configs: Hyprland, uwsm, shell, monitors, GTK, Qt, btop, cursor" install_configs
    step "bin/ scripts in ~/.local/bin" install_bin
    step "Close Chromium apps on logout (systemd)" install_session_cleanup
    step "GTK theme, icons and cursor (gsettings)" set_gsettings
    step "Default apps (images with imv)" set_default_apps
    step "Thunar: side pane without Desktop" set_thunar_prefs

    section "System"
    step "sudoers rule for folder colors (papirus-folders)" install_papirus_rule
    if [ "$mode" = "install" ]; then
        step "Starting wallpaper and colors" prepare_theme
        step "Welcome guide on the first login" mark_welcome
    fi
    if [ "$IS_ASUS" -eq 1 ]; then
        step "ASUS: asusd settings (charging, profiles, fans, RGB)" install_asusd_config
    fi
    step "SDDM theme ($SDDM_THEME)" install_sddm_theme
    step "GRUB theme ($GRUB_THEME_NAME) and other systems in the menu" install_grub_theme
    step "Switch SDDM/GRUB themes from Settings (helpers + sudoers)" install_theme_helpers
    step "Default SDDM session: Hyprland (uwsm)" set_sddm_session
    step "Services: NetworkManager, bluetooth, power-profiles, sddm" enable_services

    section "Summary"
    if [ ${#FAILED[@]} -eq 0 ]; then
        if [ "$mode" = "install" ]; then ok "Salchipapa-Shell installed."; else ok "Salchipapa-Shell updated."; fi
    else
        warn "Finished with ${#FAILED[@]} failed step(s):"
        for f in "${FAILED[@]}"; do fail "$f"; done
        echo -e "  ${DIM}Details in $LOG. You can run ./install.sh again.${RESET}"
    fi

    echo
    if [ "$mode" = "install" ]; then
        echo -e "  ${DIM}After the reboot SDDM logs you into Hyprland: the first start applies the wallpaper and the theme and shows the guide.${RESET}"
        if ask "Also install Salchipapa.Dots (fish, foot, kitty, nvim, agents…)? Choose Foot as the terminal"; then
            do_dots
        fi
    fi
    offer_reboot
}

# Actualizar: baja la última versión y vuelve a ejecutar el instalador nuevo (no el que ya está en memoria)
do_update() {
    need_network
    if [ -n "$(git -C "$REPO" status --porcelain --untracked-files=no 2>/dev/null)" ]; then
        fail "The repo has unsaved changes ($REPO): commit or discard them before updating."
        exit 1
    fi
    section "Update"
    if git -C "$REPO" pull --ff-only; then
        ok "Repo up to date: $(git -C "$REPO" log -1 --format='%h %s')"
    else
        fail "Could not update the repo (git pull --ff-only)."
        exit 1
    fi
    exec "$REPO/install.sh" --pulled update
}

# Desinstalar: deshace lo que este instalador puso fuera de los paquetes; los paquetes se quedan
unlink_ours() { # unlink_ours <ruta>: quita el enlace si apunta a este repo y restaura el último .bak-*
    local path="$1" bak
    [ -L "$path" ] || return 0
    case "$(readlink -f "$path")" in
    "$REPO" | "$REPO"/*) ;;
    *) return 0 ;;
    esac
    rm "$path"
    echo "removed: $path"
    bak=$(find "$(dirname "$path")" -maxdepth 1 -name "$(basename "$path").bak-*" 2>/dev/null | sort | tail -1)
    if [ -n "$bak" ]; then
        mv "$bak" "$path"
        echo "restored: $bak -> $path"
    fi
}
remove_user_files() {
    local f
    unlink_ours "$HOME/.config/hypr"
    unlink_ours "$HOME/.config/uwsm"
    unlink_ours "$HOME/.config/Thunar/uca.xml"
    for f in "$HOME"/.local/bin/*; do unlink_ours "$f"; done
    rm -f "$HOME/.config/systemd/user/salchipapa-session-cleanup.service" \
        "$HOME/.config/systemd/user/graphical-session.target.wants/salchipapa-session-cleanup.service"
    systemctl --user daemon-reload 2>/dev/null || true
    # Tema GTK con los colores de la shell (apply-colors.sh): volver a adw-gtk3-dark
    rm -rf "${XDG_DATA_HOME:-$HOME/.local/share}/themes/Salchipapa-A" "${XDG_DATA_HOME:-$HOME/.local/share}/themes/Salchipapa-B"
    gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark 2>/dev/null || true
}
remove_system_files() {
    sudo rm -fv /etc/sudoers.d/salchipapa-papirus-folders /etc/sudoers.d/salchipapa-boot-themes \
        /usr/local/bin/sddm-theme-apply /usr/local/bin/grub-theme-apply /usr/local/bin/papirus-color-apply
    sudo rm -fv /etc/sddm.conf.d/theme.conf
    # GRUB: solo si usa uno de los temas que copia este instalador
    if [ -f /etc/default/grub ] && grep -q '^GRUB_THEME="/boot/grub/themes/' /etc/default/grub; then
        sudo sed -i 's|^GRUB_THEME=|#GRUB_THEME=|' /etc/default/grub
        sudo grub-mkconfig -o /boot/grub/grub.cfg
    fi
}
do_uninstall() {
    echo -e "\n  This removes the links (~/.config/hypr, ~/.config/uwsm, scripts in ~/.local/bin), the session"
    echo -e "  service, the sudo rules and their helpers, and the SDDM and GRUB themes. What the installer"
    echo -e "  backed up (.bak-<date>) goes back in place. ${BOLD}Packages are not uninstalled.${RESET}"
    ask "Uninstall Salchipapa-Shell?" || exit 0
    keep_sudo
    section "Uninstall"
    step "Links, scripts and session service" remove_user_files
    step "sudo rules, root helpers and SDDM/GRUB themes" remove_system_files
    section "Summary"
    if [ ${#FAILED[@]} -eq 0 ]; then ok "Salchipapa-Shell uninstalled."; else warn "A step failed: see $LOG"; fi
    echo -e "  ${DIM}Your settings (~/.config/salchipapa-shell), the packages and the repo ($REPO) are left: remove them if you like."
    echo -e "  When you log in, pick another session in SDDM.${RESET}"
}

# Salchipapa.Dots: clona o actualiza y lanza su instalador. Al terminar, Dots ofrece reiniciar
# (SALCHIPAPA_FROM_SHELL) en vez de abrir una terminal
do_dots() {
    need_network
    if [ -d "$DOTS_DIR/.git" ]; then
        git -C "$DOTS_DIR" pull --ff-only || warn "Could not update $DOTS_DIR: using the version already there"
    else
        mkdir -p "$(dirname "$DOTS_DIR")"
        git clone "$DOTS_URL" "$DOTS_DIR"
    fi
    exec sudo env SALCHIPAPA_FROM_SHELL=1 "$DOTS_DIR/install.sh"
}

offer_reboot() {
    echo
    if ask "Reboot now into Salchipapa-Shell?"; then
        sudo systemctl reboot
    fi
    echo -e "\n  Reboot when you want:  ${BOLD}sudo reboot${RESET}\n"
}

need_network() {
    if ! curl -sfI --max-time 10 https://archlinux.org >/dev/null; then
        echo -e "${RED}No internet connection.${RESET} Connect (e.g. with nmtui or iwctl) and run it again." >&2
        exit 1
    fi
}

# Pedir la contraseña una vez y mantener sudo vivo mientras dure
keep_sudo() {
    sudo -v
    while kill -0 $$ 2>/dev/null; do
        sudo -n true
        sleep 50
    done 2>/dev/null &
}

menu() {
    local choice
    echo -e "\n  ${BOLD}What do you want to do?${RESET}" >&2
    echo -e "    ${CYAN}1)${RESET} Install Salchipapa-Shell" >&2
    echo -e "    ${CYAN}2)${RESET} Update (pull the latest version and apply it again)" >&2
    echo -e "    ${CYAN}3)${RESET} Uninstall" >&2
    echo -e "    ${CYAN}4)${RESET} Only Salchipapa.Dots (fish, foot, nvim…)" >&2
    echo -e "    ${CYAN}5)${RESET} Quit" >&2
    while true; do
        read -rp "  Choose [1-5]: " choice </dev/tty || exit 1
        case "$choice" in
        1) echo install; return ;;
        2) echo update; return ;;
        3) echo uninstall; return ;;
        4) echo dots; return ;;
        5) echo quit; return ;;
        esac
    done
}

# ── Main ──────────────────────────────────────────────────────────
# Uso: ./install.sh [install|update|uninstall|dots]   (sin argumento: menú)
if [ "$(id -u)" -eq 0 ]; then
    echo "Run it as your user, without sudo:  ./install.sh" >&2
    exit 1
fi
if ! command -v pacman >/dev/null; then
    echo "This installer is for Arch Linux (pacman)." >&2
    exit 1
fi
mkdir -p "$LOG_DIR"
: >"$LOG"

pulled=0
if [ "${1:-}" = "--pulled" ]; then
    pulled=1
    shift
fi

show_header
echo -e "  ${DIM}Repo: $REPO · Log: $LOG${RESET}"

action="${1:-}"
[ -n "$action" ] || action=$(menu)
case "$action" in
install) do_install install ;;
update) if [ "$pulled" -eq 1 ]; then do_install update; else do_update; fi ;;
uninstall) do_uninstall ;;
dots) do_dots ;;
quit) exit 0 ;;
*)
    echo "Usage: ./install.sh [install|update|uninstall|dots]" >&2
    exit 1
    ;;
esac
