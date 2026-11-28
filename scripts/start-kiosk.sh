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

LOG="$HOME/.cache/digitalclock.log"
mkdir -p "$HOME/.cache"
echo "$(date) inicio: $BROWSER $URL (DISPLAY=$DISPLAY)" >> "$LOG"

# Si el navegador se cae (código distinto de 0), se vuelve a abrir.
# Alt+F4 (salida normal, código 0) cierra el reloj definitivamente.
while true; do
  "$BROWSER" --kiosk --noerrdialogs --disable-infobars \
    --disable-session-crashed-bubble --user-data-dir="$HOME/.cache/digitalclock-profile" \
    --allow-file-access-from-files "$URL" >> "$LOG" 2>&1
  CODE=$?
  echo "$(date) el navegador terminó con código $CODE" >> "$LOG"
  [ "$CODE" -eq 0 ] && break
  sleep 3
done
