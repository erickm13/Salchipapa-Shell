#!/usr/bin/env bash
# Lanza una app DENTRO de la sesión gráfica: con uwsm, `uwsm app` la pone en su propia unidad de
# systemd y al cerrar sesión se cierra con ella. Sin esto, las apps de Chromium (Spotify, Vesktop,
# VS Code…) se mueven solas a un grupo fuera de la sesión y sobreviven al logout sin ventana.
#   app.sh <programa> [args…]      (también acepta un .desktop: app.sh firefox.desktop)
# Fuera de una sesión uwsm (p. ej. la sesión "Hyprland" sin uwsm), la lanza desacoplada como antes.
# Siempre en segundo plano: `uwsm app` espera a que la app termine, y scratch.sh se quedaría bloqueado
# Si el programa no está instalado (las apps de los atajos son opcionales: Spotify, Vesktop, VS Code…),
# avisar en la isla en vez de no hacer nada
. "$(dirname "$(readlink -f "$0")")/i18n.sh" # t "…": mensajes en el idioma de la shell
case "$1" in
*.desktop) ;;
*) if ! command -v "$1" >/dev/null; then
    notify-send -a "Salchipapa Shell" -i dialog-information "$(t "{app} is not installed" app "$1")" \
        "$(t "Install it to use this shortcut.")" 2>/dev/null || true
    exit 1
fi ;;
esac
if [ -n "${UWSM_FINALIZE_VARNAMES:-}" ] && command -v uwsm >/dev/null; then
    exec setsid -f uwsm app -- "$@"
fi
case "$1" in
*.desktop) exec setsid -f gtk-launch "${1%.desktop}" ;;
*) exec setsid -f "$@" ;;
esac
