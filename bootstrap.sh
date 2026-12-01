#!/usr/bin/env bash
# Salchipapa-Shell — one-line install on a fresh Arch Linux (works from a bare TTY, no desktop needed):
#
#   curl -fsSL https://raw.githubusercontent.com/erickm13/Salchipapa-Shell/main/bootstrap.sh | bash
#
# Installs git if missing, clones (or updates) the repo and runs install.sh.
# Clone location: $SALCHIPAPA_SHELL_DIR, default ~/.local/share/salchipapa-shell.
# Everything is inside main(), called on the last line: if the download is cut short, nothing runs.

main() {
    set -euo pipefail
    local url="https://github.com/erickm13/Salchipapa-Shell.git"
    local dir="${SALCHIPAPA_SHELL_DIR:-$HOME/.local/share/salchipapa-shell}"

    if [ "$(id -u)" -eq 0 ]; then
        echo "Run it as your normal user, not as root (it asks for sudo when needed)." >&2
        exit 1
    fi
    if ! command -v pacman >/dev/null; then
        echo "Salchipapa-Shell is for Arch Linux (pacman not found)." >&2
        exit 1
    fi
    if [ ! -r /dev/tty ]; then
        echo "No terminal available: run it from a terminal or a TTY." >&2
        exit 1
    fi
    if ! curl -sfI --max-time 10 https://github.com >/dev/null; then
        echo "No internet connection. Connect first (nmtui, or iwctl for Wi-Fi) and run it again." >&2
        exit 1
    fi

    if ! command -v git >/dev/null; then
        echo "==> Installing git"
        # shellcheck disable=SC2024 # stdin from the terminal on purpose: under curl | bash it is the pipe
        sudo pacman -S --needed --noconfirm git </dev/tty
    fi

    if [ -d "$dir/.git" ]; then
        echo "==> Updating $dir"
        git -C "$dir" pull --ff-only
    elif [ -e "$dir" ]; then
        echo "$dir already exists and is not a git clone: move it or set SALCHIPAPA_SHELL_DIR." >&2
        exit 1
    else
        echo "==> Cloning Salchipapa-Shell into $dir"
        mkdir -p "$(dirname "$dir")"
        git clone --depth 1 "$url" "$dir"
    fi

    # stdin from the terminal (not from the curl pipe) so install.sh can ask questions
    exec "$dir/install.sh" </dev/tty
}

main "$@"
