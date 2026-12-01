#!/usr/bin/env bash
# My personal apps on top of Salchipapa-Shell. install.sh does NOT run this: the shell only installs
# what it needs, and everyone adds their own apps. The shell works without these; the shortcuts that
# expect one of them just show "X is not installed".
#
#   extras/salchipapa-apps.sh        (as your user; asks for sudo when needed)
#
# - Spotify (Super+M), Vesktop (Super+D), VS Code (Super+C)
# - Animated wallpapers: linux-wallpaperengine (the "Animated" tab of Super+W; needs Steam and
#   Wallpaper Engine with Workshop subscriptions)
# - Ghostty (extra terminal), Baobab (disk usage)
# - VirtualBox with its DKMS modules, KVM leaving VT-x free, and the user in vboxusers
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "Run it as your user, not as root." >&2
    exit 1
fi
if ! command -v yay >/dev/null && ! command -v paru >/dev/null; then
    echo "Needs an AUR helper (yay or paru): run install.sh first." >&2
    exit 1
fi

aur() {
    if command -v paru >/dev/null; then
        paru -S --needed --noconfirm --skipreview "$@"
    else
        yay -S --needed --noconfirm --answerdiff None --answerclean None "$@"
    fi
}

echo "==> Official packages: ghostty, baobab, VirtualBox"
headers=()
for k in $(pacman -Qq linux linux-lts linux-zen linux-hardened 2>/dev/null || true); do headers+=("$k-headers"); done
sudo pacman -S --needed --noconfirm ghostty baobab virtualbox virtualbox-host-dkms virtualbox-guest-iso "${headers[@]}"

echo "==> AUR: Spotify, Vesktop, VS Code, linux-wallpaperengine"
# Spotify checks its .deb with the key of Spotify's repository
curl -fsS https://download.spotify.com/debian/pubkey_5384CE82BA52C83A.gpg | gpg --import -
for p in spotify vesktop-bin visual-studio-code-bin linux-wallpaperengine-git; do
    aur "$p" || echo "!! $p failed: install it later with yay -S $p" >&2
done

echo "==> VirtualBox: VT-x free from KVM and $USER in vboxusers"
# KVM takes VT-x when it loads and VirtualBox cannot start VMs (VERR_VMX_IN_VMX_ROOT_MODE): let KVM
# enable it only when one of its own VMs uses it
printf '%s\n' '# VirtualBox needs VT-x free: KVM only enables it when a KVM VM uses it' \
    'options kvm enable_virt_at_load=0' | sudo tee /etc/modprobe.d/kvm-virtualbox.conf >/dev/null
sudo usermod -aG vboxusers "$USER"

echo "Done. Log out and back in (vboxusers) and reboot if VirtualBox was just installed."
