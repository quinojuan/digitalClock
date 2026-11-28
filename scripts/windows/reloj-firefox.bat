@echo off
rem === CONFIGURAR: URL de tu app (y el tema: green o red) ===
set "URL=https://castelliclock.vercel.app/?theme=green"

rem Pantalla siempre encendida, sin suspension
powercfg -change -monitor-timeout-ac 0
powercfg -change -monitor-timeout-dc 0
powercfg -change -standby-timeout-ac 0
powercfg -change -standby-timeout-dc 0

rem Sin carteles de error: Windows Error Reporting y reporte de fallos de Firefox
reg add "HKCU\Software\Microsoft\Windows\Windows Error Reporting" /v DontShowUI /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\Windows Error Reporting" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1
set MOZ_CRASHREPORTER_DISABLE=1
set MOZ_CRASHREPORTER_NO_REPORT=1

rem Buscar Firefox (64 o 32 bits)
set "FF=%ProgramFiles%\Mozilla Firefox\firefox.exe"
if not exist "%FF%" set "FF=%ProgramFiles(x86)%\Mozilla Firefox\firefox.exe"

rem Perfil propio sin avisos
set "PROFILE=%USERPROFILE%\digitalclock-firefox"
if not exist "%PROFILE%" mkdir "%PROFILE%"
(
echo user_pref("browser.sessionstore.resume_from_crash", false^);
echo user_pref("browser.shell.checkDefaultBrowser", false^);
echo user_pref("browser.tabs.warnOnClose", false^);
echo user_pref("datareporting.policy.dataSubmissionEnabled", false^);
echo user_pref("app.update.auto", false^);
echo user_pref("app.update.enabled", false^);
echo user_pref("toolkit.startup.max_resumed_crashes", -1^);
echo user_pref("browser.sessionstore.max_resumed_crashes", 0^);
echo user_pref("browser.sessionstore.restore_on_demand", false^);
) > "%PROFILE%\user.js"

rem Esperar hasta ~90 s a que haya red
set /a N=0
:espera
ping -n 1 -w 1000 1.1.1.1 >nul 2>&1 && goto abrir
set /a N+=1
if %N% LSS 45 (
  ping -n 3 127.0.0.1 >nul
  goto espera
)

:abrir
rem Cerrar restos de un Firefox anterior y borrar su bloqueo (evita "ya se esta ejecutando pero no responde")
taskkill /f /im firefox.exe >nul 2>&1
taskkill /f /im crashreporter.exe >nul 2>&1
taskkill /f /im WerFault.exe >nul 2>&1
del /f /q "%PROFILE%\parent.lock" "%PROFILE%\lock" >nul 2>&1
rem Si Firefox se cierra o se cae, se vuelve a abrir
"%FF%" -kiosk -no-remote -profile "%PROFILE%" "%URL%"
ping -n 6 127.0.0.1 >nul
goto abrir
