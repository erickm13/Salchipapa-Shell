#!/usr/bin/env bash
# Reinicia directamente en Windows una sola vez, sin pasar por GRUB: pone la entrada UEFI
# "Windows Boot Manager" en BootNext (el firmware la usa en el próximo arranque y luego la borra),
# así el siguiente reinicio vuelve al orden normal. La busca por nombre, no por número.
#   reboot-windows.sh          pide la clave (pkexec), cambia BootNext y reinicia
#   reboot-windows.sh --check  sale con 0 si hay entrada de Windows (la shell lo usa para mostrar el botón)
. "$(dirname "$(readlink -f "$0")")/i18n.sh" # t "…": mensajes en el idioma de la shell

entry=$(efibootmgr 2>/dev/null | sed -nE 's/^Boot([0-9A-Fa-f]{4})\*? Windows Boot Manager.*/\1/p' | head -n1)
[[ "$1" == "--check" ]] && { [[ -n "$entry" ]]; exit; }

if [[ -z "$entry" ]]; then
    notify-send -a "Salchipapa Shell" -u critical -i dialog-error "$(t "Windows not found")" \
        "$(t "There is no Windows Boot Manager entry in UEFI.")" 2>/dev/null || true
    exit 1
fi

# Si se cancela la clave, no se reinicia
pkexec efibootmgr --quiet --bootnext "$entry" || exit 1
systemctl reboot
