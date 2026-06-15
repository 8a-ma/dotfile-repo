#!/usr/bin/env bash

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export REPO

SCRIPTS="$REPO/scripts"

# --- Logs
_banner() { printf '\n\e[1;37m%s\e[0m\n\n' "$*"; }
_step()   { printf '\e[1;34m[%s/3]\e[0m %s\n' "$1" "$2"; }
_ok()     { printf '\e[1;32m[ ✓ ]\e[0m %s\n' "$*"; }
_die()    { printf '\e[1;31m[ ✗ ]\e[0m %s\n' "$*" >&2; exit 1; }
 
_banner "i3-gaps Mint Edition — Instalador (ThinkPad L440)"
echo "  Repositorio : $REPO"
echo "  Scripts     : $SCRIPTS"
echo ""

if ! sudo -v &>/dev/null; then
    _die "Se necesitan privilegios sudo. Verifica tu configuración."
fi

while true; do sudo -n true; sleep 60; kill -0 "$$" 2>/dev/null || exit; done &
SUDO_KEEPALIVE_PID=$!
trap 'kill "$SUDO_KEEPALIVE_PID" 2>/dev/null' EXIT

# --- 1/3 Sistema
_step 1 "Sistema — apt, GRUB, ZRAM, sysctl"
bash "$SCRIPTS/system.sh"   || _die "Falló scripts/system.sh"
_ok  "Sistema listo"

# --- 2/3 Paquetes
_step 2 "Paquetes — i3, kitty, rofi, dunst, Readest"
bash "$SCRIPTS/packages.sh" || _die "Falló scripts/packages.sh"
_ok  "Paquetes instalados"

# --- 3/3 Dotfiles
_step 3 "Dotfiles — ~/.config/"
bash "$SCRIPTS/dotfiles.sh" || _die "Falló scripts/dotfiles.sh"
_ok  "Dotfiles copiados"

echo ""
_ok  "Instalación completa."
echo ""