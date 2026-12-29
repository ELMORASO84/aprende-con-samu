#!/bin/bash
# Instala el APK en un emulador ya encendido, abre el juego y comprueba que responde.
set -u; P=com.aprendeconsamu.app; mal=0
ver(){ for i in $(seq 25); do adb shell uiautomator dump /sdcard/v.xml >/dev/null 2>&1; adb exec-out cat /sdcard/v.xml > v.xml 2>/dev/null; grep -q "$1" v.xml && { echo "::notice::Se ve: $1"; return 0; }; sleep 3; done
  mal=1; echo "::error::No se vio: $1. En pantalla: $(grep -o ' text="[^"]\+"' v.xml | tr '\n' ' ' | cut -c1-900)"; return 1; }
tocar(){ local c; c=$(grep -o "<node[^>]*text=\"$1[^>]*" v.xml | head -1 | grep -o 'bounds="[^"]*"' | grep -o '[0-9]\+' | tr '\n' ' '); set -- $c; adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); }
adb logcat -c; adb install -r "$1" || exit 1; adb shell am start -W -n $P/.MainActivity
ver 'Aprende con Samu' && ver 'Empezar lección 1' && tocar 'Empezar lección 1' && ver 'Quién soy' && { adb shell input keyevent 4; ver 'Continuar donde quedé'; }
E1=$(adb logcat -d | grep -E "FATAL EXCEPTION|AndroidRuntime.*$P|chromium.*(Uncaught|ERROR:CONSOLE)" | head -5 | tr '\n' ' '); [ -n "$E1" ] && { echo "::error::$E1"; mal=1; }
echo "::notice::WebView $(adb shell dumpsys webviewupdate | grep -m1 'Current WebView' | tr -d '\r')"
adb exec-out screencap -p > pantalla.png; exit $mal
