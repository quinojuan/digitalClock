#!/usr/bin/env bash
# Instala el arranque automático del reloj al iniciar sesión.
set -e
DIR="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/digitalclock.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Reloj Digital
Exec=$DIR/scripts/start-kiosk.sh ${1:-}
X-GNOME-Autostart-enabled=true
DESK
echo "Autostart instalado. Se abrirá al iniciar sesión."
