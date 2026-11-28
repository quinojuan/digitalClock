#!/usr/bin/env bash
# Instala el arranque automático del reloj al iniciar sesión.
# Uso: install-autostart.sh [green|red]
# Soporta antiX (~/.desktop-session/startup) y escritorios XDG (~/.config/autostart).
set -e
DIR="$(cd "$(dirname "$0")/.." && pwd)"
THEME="${1:-}"
# "bash" explícito: no depende del permiso de ejecución. El sleep espera a que el escritorio termine de cargar.
CMD="bash \"$DIR/scripts/start-kiosk.sh\"${THEME:+ $THEME}"

if [ ! -f "$DIR/dist/index.html" ]; then
  echo "Aviso: no existe $DIR/dist/index.html (falta 'npm run build' o copiar dist/)."
fi

# antiX / IceWM / Fluxbox / JWM
if [ -d /usr/local/lib/desktop-session ] || [ -d "$HOME/.desktop-session" ] \
   || grep -qi antix /etc/os-release 2>/dev/null; then
  F="$HOME/.desktop-session/startup"
  mkdir -p "$HOME/.desktop-session"
  touch "$F"
  # quitar entradas previas del reloj y agregar la nueva
  grep -v 'start-kiosk.sh' "$F" > "$F.tmp" || true
  echo "(sleep 5; $CMD) &" >> "$F.tmp"
  mv "$F.tmp" "$F"
  echo "Autostart (antiX) configurado en $F"
fi

# Escritorios que siguen el estándar XDG (GNOME, KDE, XFCE, LXDE...)
mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/digitalclock.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=Reloj Digital
Exec=$CMD
X-GNOME-Autostart-enabled=true
DESK
echo "Autostart (XDG) configurado en ~/.config/autostart/digitalclock.desktop"
echo "Cierra sesión y vuelve a entrar (o reinicia) para probarlo."
