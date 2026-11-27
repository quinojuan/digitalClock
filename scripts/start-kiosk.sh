#!/usr/bin/env bash
# Abre el reloj en modo kiosco. Uso: start-kiosk.sh [green|red]
DIR="$(cd "$(dirname "$0")/.." && pwd)"
THEME="${1:-}"
URL="file://$DIR/dist/index.html${THEME:+?theme=$THEME}"

# Evitar que la pantalla se apague o se active el salvapantallas (X11)
if command -v xset >/dev/null; then
  xset s off; xset s noblank; xset -dpms
fi

if command -v google-chrome >/dev/null; then BROWSER=google-chrome
elif command -v chromium >/dev/null; then BROWSER=chromium
elif command -v chromium-browser >/dev/null; then BROWSER=chromium-browser
else echo "No se encontró Chrome/Chromium"; exit 1; fi

exec "$BROWSER" --kiosk --noerrdialogs --disable-infobars \
  --disable-session-crashed-bubble --user-data-dir="$HOME/.cache/digitalclock-profile" \
  --allow-file-access-from-files "$URL"
