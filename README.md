# Reloj Digital

Reloj de 7 segmentos (verde o rojo sobre negro). Usa la hora del sistema, no necesita internet.

## Uso en Linux
```bash
npm install
npm run build                       # genera dist/
./scripts/start-kiosk.sh [green|red]   # abre en modo kiosco (Chrome/Chromium)
./scripts/install-autostart.sh [green|red]  # arranque automático al iniciar sesión
```
Pantalla montada al revés: abrir `/invertido` (o `?flip=1`) gira el reloj 180°. Ejemplo: `https://tu-app.vercel.app/invertido?theme=red`.

Por defecto muestra HH:MM (más grande). Con `?seconds=1` agrega los segundos.

Controles: clic o `C` = cambiar color, `F` = pantalla completa. Se recuerda el último color.
Salir del kiosco: `Alt+F4`.

Fuente DSEG7 (licencia en `src/assets/fonts/DSEG-LICENSE.txt`).
