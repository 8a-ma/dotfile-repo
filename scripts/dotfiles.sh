#!/usr/bin/env bash
# =============================================================================
# dotfiles.sh — Copia de configuraciones a sus destinos finales
# =============================================================================

set -euo pipefail

: "${REPO:=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
 
CONFIG="$HOME/.config"
 
_log()  { printf '  \e[1;34m[·]\e[0m %s\n' "$*"; }
_ok()   { printf '  \e[1;32m[✓]\e[0m %s\n' "$*"; }
_warn() { printf '  \e[1;33m[!]\e[0m %s\n' "$*"; }

_deploy() {
    local src="$1"
    local dst="$2"
    if [[ ! -d "$src" ]]; then
        _warn "Directorio fuente no encontrado: $src — omitiendo"
        return
    fi
    mkdir -p "$dst"
    cp -r "$src/." "$dst/"
}

# =============================================================================
# i3 — window manager config + i3status
# =============================================================================
_log "i3 → $CONFIG/i3/"
_deploy "$REPO/i3" "$CONFIG/i3"
_ok "i3 (config, conf.d/, i3status.conf)"

# =============================================================================
# kitty — terminal
# =============================================================================
_log "kitty → $CONFIG/kitty/"
_deploy "$REPO/kitty" "$CONFIG/kitty"
_ok "kitty"

# =============================================================================
# rofi — lanzador, powermenu, wallpaper selector
# =============================================================================
_log "rofi → $CONFIG/rofi/"
_deploy "$REPO/rofi" "$CONFIG/rofi"

for sh_file in \
    "$CONFIG/rofi/launcher/launcher.sh" \
    "$CONFIG/rofi/powermenu/powermenu.sh" \
    "$CONFIG/rofi/wallpaper/ws.sh"
do
    if [[ -f "$sh_file" ]]; then
        chmod +x "$sh_file"
    else
        _warn "Script no encontrado post-copia: $sh_file"
    fi
done

_ok "rofi (+chmod +x en launcher.sh, powermenu.sh, ws.sh)"

# =============================================================================
# dunst — notificaciones
# ===========================================================================
_log "dunst → $CONFIG/dunst/"
_deploy "$REPO/dunst" "$CONFIG/dunst"
_ok "dunst"

# =============================================================================
# Directorios de usuario que esperan los scripts
# =============================================================================
_log "Creando directorios de usuario"

mkdir -p "$HOME/Pictures/wallpapers"
_ok "~/Pictures/wallpapers/ (agrega tus wallpapers aquí)"

mkdir -p "$HOME/Applications"

# =============================================================================
# Reload de dunst si ya está corriendo (sesión activa)
# =============================================================================
if pgrep -x dunst &>/dev/null; then
    _log "Recargando dunst"
    killall -q dunst || true
    dunst -config "$CONFIG/dunst/dunstrc" &
    disown
    _ok "dunst reiniciado con la nueva configuración"
fi
 
echo ""
_ok "Todos los dotfiles copiados en $CONFIG/"