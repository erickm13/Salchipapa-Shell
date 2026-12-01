#!/usr/bin/env bash
# Arranca la shell (Quickshell). Lo usan lua/autostart.lua y scripts/restart-shell.sh.
#   start-shell.sh <ruta/a/shell.qml>
# La ruta va tal cual (sin resolver enlaces): Quickshell identifica la instancia por ella y
# lock-screen.sh / restart-shell.sh la buscan así.
#
# En VirtualBox y VMware la gráfica virtual (vmwgfx) entrega búferes que Hyprland rechaza
# ("invalid arguments for wl_surface.attach") y expulsa a Quickshell: la pantalla queda vacía.
# Ahí se dibuja por software (llvmpipe): más lento, pero funciona. SALCHIPAPA_SOFTWARE_GL=1/0 lo fuerza.
set -u
config="${1:?uso: start-shell.sh <ruta/a/shell.qml>}"

software="${SALCHIPAPA_SOFTWARE_GL:-}"
if [ -z "$software" ]; then
    case "$(systemd-detect-virt 2>/dev/null)" in
    oracle | vmware) software=1 ;;
    *) software=0 ;;
    esac
fi
[ "$software" = 1 ] && export LIBGL_ALWAYS_SOFTWARE=1

exec qs -p "$config"
