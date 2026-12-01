# shellcheck shell=bash
# Traducción de los mensajes de los scripts (notificaciones). Mismo idioma y mismo diccionario que la
# shell (shell/common/I18n.qml): el ajuste `language` de ~/.config/salchipapa-shell/config.json
# ("auto" = $LANG, "en", "es") y shell/assets/i18n/es.json. Se usa con `source`:
#   . "$(dirname "$(readlink -f "$0")")/../scripts/i18n.sh"
#   notify-send "$(t "Recording saved")"
#   t "Could not save the video (see {log})" log "$log"     → con plantillas {clave}
# Sin jq o sin diccionario, el texto queda en inglés.

_i18n_dir="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
_i18n_dict="$_i18n_dir/../shell/assets/i18n/es.json"
_i18n_lang=$(jq -r '.language // "auto"' "${XDG_CONFIG_HOME:-$HOME/.config}/salchipapa-shell/config.json" 2>/dev/null)
case "$_i18n_lang" in
en | es) ;;
*) case "${LC_ALL:-${LANG:-}}" in es*) _i18n_lang=es ;; *) _i18n_lang=en ;; esac ;;
esac

t() {
    local key="$1" s="$1"
    shift
    if [ "$_i18n_lang" = es ] && [ -r "$_i18n_dict" ] && command -v jq >/dev/null; then
        s=$(jq -r --arg k "$key" '.[$k] // $k' "$_i18n_dict" 2>/dev/null) || s="$key"
    fi
    while [ $# -ge 2 ]; do
        s=${s//\{$1\}/$2}
        shift 2
    done
    printf '%s' "$s"
}
