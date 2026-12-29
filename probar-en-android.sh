#!/bin/bash
# Instala el APK en un emulador ya encendido, abre el juego y comprueba que responde.
set -u; P=com.aprendeconsamu.app; mal=0
ver(){ for i in $(seq 25); do adb shell uiautomator dump /sdcard/v.xml >/dev/null 2>&1; adb exec-out cat /sdcard/v.xml > v.xml 2>/dev/null; grep -q "$1" v.xml && { echo "::notice::Se ve: $1"; return 0; }; if grep -q "Launcher isn" v.xml; then tocar Wait; fi; sleep 3; done
  mal=1; echo "::error::No se vio: $1. En pantalla: $(grep -o ' text="[^"]\+"' v.xml | tr '\n' ' ' | cut -c1-900)"; return 1; }
tocar(){ local c; c=$(grep -o "<node[^>]*text=\"$1[^>]*" v.xml | head -1 | grep -o 'bounds="[^"]*"' | grep -o '[0-9]\+' | tr '\n' ' '); set -- $c; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); }
adb shell settings put global hide_error_dialogs 1; sleep 20
adb logcat -c; adb install -r "$1" || exit 1; adb shell am start -W -n $P/.MainActivity
ver 'Aprende con Samu' && ver 'Empezar lección 1' && tocar 'Empezar lección 1' && ver 'Quién soy' && { adb shell input keyevent 4; ver 'Continuar donde quedé'; }
adb shell input swipe 500 1800 500 200 150; adb shell input swipe 500 1800 500 200 150; ver 'Versión actual'
E1=$(adb logcat -d | grep -E "ANR in $P|FATAL EXCEPTION|AndroidRuntime.*$P|chromium.*(Uncaught|ERROR:CONSOLE)" | head -5 | tr '\n' ' '); [ -n "$E1" ] && { echo "::error::$E1"; mal=1; }
echo "::notice::WebView $(adb shell dumpsys webviewupdate | grep -m1 'Current WebView' | tr -d '\r')"
adb exec-out screencap -p > pantalla.png
# Una versión vieja debe ver el botón "Actualizar app" (comprueba que la app consulta la versión publicada).
if [ -n "${2:-}" ]; then
  adb uninstall $P >/dev/null 2>&1; adb install -r "$2" || exit 1
  adb shell am start -W -n $P/.MainActivity
  ver 'Aprende con Samu'
  sleep 10   # dar tiempo a consultar version.json publicado
  # bajar por el borde izquierdo para no tocar ningún botón
  encontrado=0
  for i in $(seq 6); do
    adb shell input swipe 40 1700 40 500 400; sleep 2
    adb shell uiautomator dump /sdcard/v.xml >/dev/null 2>&1; adb exec-out cat /sdcard/v.xml > v.xml 2>/dev/null
    grep -q 'Actualizar app' v.xml && { encontrado=1; break; }
  done
  if [ "$encontrado" = 1 ]; then echo "::notice::La versión vieja ve el botón Actualizar app";
  else mal=1; echo "::error::La versión vieja no mostró el botón Actualizar app. En pantalla: $(grep -o ' text=\"[^\"]\+\"' v.xml | tr '\n' ' ' | cut -c1-900)"; fi
  adb uninstall $P >/dev/null 2>&1
fi
exit $mal
