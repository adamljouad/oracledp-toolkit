#!/bin/bash
# Ricostruisce DataPumpToolkit.jar dai sorgenti.
# Il JDK si cerca nell'ordine: JAVA_HOME, il JDK dentro ORACLE_HOME (di solito c'e', versione 8), il JDK dentro la home
# letta da /etc/oratab, poi javac del PATH. Serve javac + jar, versione 8 o successiva.
# Uso: ./costruisci.sh        (crea DataPumpToolkit.jar nella cartella corrente)
set -e
cd "$(dirname "$0")"

JBIN=""
trova() { [ -x "$1/bin/javac" ] && [ -x "$1/bin/jar" ] && JBIN="$1/bin"; return 0; }
if [ -n "${JAVA_HOME:-}" ]; then trova "$JAVA_HOME"; fi
if [ -z "$JBIN" ] && [ -n "${ORACLE_HOME:-}" ]; then trova "$ORACLE_HOME/jdk"; fi
if [ -z "$JBIN" ] && [ -r /etc/oratab ]; then
  for h in $(grep -v '^[#[:space:]]' /etc/oratab | cut -d: -f2 | sort -u); do
    trova "$h/jdk"
    [ -n "$JBIN" ] && break
  done
fi
if [ -z "$JBIN" ] && command -v javac >/dev/null 2>&1 && command -v jar >/dev/null 2>&1; then JBIN="$(dirname "$(command -v javac)")"; fi
[ -n "$JBIN" ] || { echo "JDK non trovato: serve javac e jar. Sul server Oracle sta in \$ORACLE_HOME/jdk/bin (imposta ORACLE_HOME), altrimenti installa un JDK 8 o successivo."; exit 1; }
echo "Uso il JDK in $JBIN"

D=$(mktemp -d)
trap 'rm -rf "$D"' EXIT
if "$JBIN/javac" -version 2>&1 | grep -q ' 1\.8'; then OPT="-source 8 -target 8"; else OPT="--release 8"; fi
"$JBIN/javac" $OPT -encoding UTF-8 -d "$D" src/dpkit/*.java
cp -r res/* "$D"/
"$JBIN/jar" cfe DataPumpToolkit.jar dpkit.Main -C "$D" .
echo "Creato DataPumpToolkit.jar"
