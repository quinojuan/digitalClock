import { useEffect, useState } from "react";

type Theme = "green" | "red";
const THEMES: Theme[] = ["green", "red"];
const STORAGE_KEY = "digitalclock-theme";

const pad = (n: number) => n.toString().padStart(2, "0");
// Por defecto solo HH:MM (más grande, legible a distancia). ?seconds=1 agrega los segundos.
const SHOW_SECONDS =
  new URLSearchParams(window.location.search).get("seconds") === "1";

const format = (d: Date) =>
  `${pad(d.getHours())}:${pad(d.getMinutes())}${
    SHOW_SECONDS ? `:${pad(d.getSeconds())}` : ""
  }`;

const initialTheme = (): Theme => {
  const fromUrl = new URLSearchParams(window.location.search).get("theme");
  if (fromUrl === "green" || fromUrl === "red") return fromUrl;
  try {
    const saved = localStorage.getItem(STORAGE_KEY);
    if (saved === "green" || saved === "red") return saved;
  } catch {
    /* sin localStorage: se usa el valor por defecto */
  }
  return "green";
};

// Pantalla montada al revés: /invertido (o ?flip=1) gira el reloj 180°
const isFlipped = () => {
  const path = window.location.pathname.replace(/\/+$/, "");
  const query = new URLSearchParams(window.location.search).get("flip");
  return path.endsWith("/invertido") || query === "1";
};

const Clock = () => {
  const flipped = isFlipped();
  const [time, setTime] = useState(() => format(new Date()));
  const [theme, setTheme] = useState<Theme>(initialTheme);

  // Lee la hora del sistema y se re-sincroniza al inicio de cada segundo.
  useEffect(() => {
    let timeoutId: number;
    const tick = () => {
      const now = new Date();
      setTime(format(now));
      // Se re-sincroniza al inicio del siguiente segundo (o minuto si no hay segundos)
      const wait = SHOW_SECONDS
        ? 1000 - now.getMilliseconds()
        : (60 - now.getSeconds()) * 1000 - now.getMilliseconds();
      timeoutId = window.setTimeout(tick, wait + 5);
    };
    tick();
    return () => window.clearTimeout(timeoutId);
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem(STORAGE_KEY, theme);
    } catch {
      /* ignorar */
    }
  }, [theme]);

  const toggleTheme = () =>
    setTheme((t) => THEMES[(THEMES.indexOf(t) + 1) % THEMES.length]);

  const toggleFullscreen = () => {
    if (document.fullscreenElement) void document.exitFullscreen();
    else void document.documentElement.requestFullscreen().catch(() => {});
  };

  // Atajos: C / clic = cambiar color, F = pantalla completa
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const k = e.key.toLowerCase();
      if (k === "c") toggleTheme();
      if (k === "f") toggleFullscreen();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, []);

  return (
    <div className={`clock theme-${theme}${flipped ? " flipped" : ""}`} onClick={toggleTheme}>
      <div className="display">
        <span className="ghost" aria-hidden="true">
          {SHOW_SECONDS ? "88:88:88" : "88:88"}
        </span>
        <span className="lit">{time}</span>
      </div>
    </div>
  );
};

export default Clock;
