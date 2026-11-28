#!/usr/bin/env bash
# Abre la app online en Firefox modo kiosco.
# Uso: start-firefox.sh https://tu-app.vercel.app [green|red]
URL="${1:?Falta la URL}"
THEME="${2:-}"
[ -n "$THEME" ] && URL="$URL?theme=$THEME"

PROFILE="$HOME/.cache/digitalclock-firefox"
LOG="$HOME/.cache/digitalclock.log"
mkdir -p "$PROFILE"

# Perfil propio: sin avisos de sesión restaurada, navegador por defecto ni actualizaciones
cat > "$PROFILE/user.js" <<'PREFS'
user_pref("browser.sessionstore.resume_from_crash", false);
user_pref("browser.shell.checkDefaultBrowser", false);
user_pref("browser.startup.homepage_override.mstone", "ignore");
user_pref("browser.tabs.warnOnClose", false);
user_pref("datareporting.policy.dataSubmissionEnabled", false);
user_pref("app.update.auto", false);
user_pref("app.update.enabled", false);
user_pref("toolkit.startup.max_resumed_crashes", -1);
user_pref("browser.sessionstore.max_resumed_crashes", 0);
user_pref("toolkit.telemetry.reportingpolicy.firstRun", false);
PREFS

# Pantalla siempre encendida (X11)
if command -v xset >/dev/null; then xset s off; xset s noblank; xset -dpms; fi

# Esperar hasta 90 s a que haya red
for i in $(seq 1 45); do
  ping -c1 -W1 1.1.1.1 >/dev/null 2>&1 && break
  sleep 2
done

echo "$(date) abriendo $URL" >> "$LOG"
# Si Firefox se cae (código distinto de 0) se vuelve a abrir
export MOZ_CRASHREPORTER_DISABLE=1 MOZ_CRASHREPORTER_NO_REPORT=1
while true; do
  pkill -f "firefox.*digitalclock-firefox" 2>/dev/null; rm -f "$PROFILE/lock" "$PROFILE/.parentlock"
  firefox --kiosk --no-remote --profile "$PROFILE" "$URL" >> "$LOG" 2>&1
  CODE=$?
  echo "$(date) Firefox terminó con código $CODE" >> "$LOG"
  [ "$CODE" -eq 0 ] && break
  sleep 5
done
