#!/usr/bin/env bash
# Crea una regla sudoers ACOTADA para que Salchipapa-Shell pueda cambiar el color
# de las carpetas de Papirus (que vive en /usr/share, de root) SIN pedir contraseña.
# La regla solo permite /usr/local/bin/papirus-color-apply (copia de bin/, de root), que acepta
# un nombre de color y nada más: no deja ejecutar papirus-folders con cualquier argumento.
#
# Ejecútalo UNA vez:   sudo bash scripts/instalar-papirus-sudo.sh
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run it with sudo:  sudo bash scripts/instalar-papirus-sudo.sh" >&2
    exit 1
fi

user_name="${SUDO_USER:-$(id -un)}"
repo="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
helper=/usr/local/bin/papirus-color-apply
file="/etc/sudoers.d/salchipapa-papirus-folders"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

# Copia de root (no un enlace al repo, que el usuario puede editar)
install -m 0755 -o root -g root "$repo/bin/papirus-color-apply" "$helper"
printf '%s ALL=(root) NOPASSWD: %s\n' "$user_name" "$helper" >"$tmp"

# Validar la sintaxis ANTES de instalar (nunca dejar un sudoers roto).
if visudo -cf "$tmp" >/dev/null; then
    install -m 0440 -o root -g root "$tmp" "$file"
    echo "OK: rule created in $file"
    echo "    $user_name can run '$helper <colour>' as root without a password."
    echo "    From now on the folder colour follows the theme."
else
    echo "ERROR: the sudoers rule is not valid; nothing was installed." >&2
    exit 1
fi
