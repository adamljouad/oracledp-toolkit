#!/bin/bash
# __RM_LABEL__, come oracle. Pulizia finale del lavoro: file del job (dump, DDL con hash delle password, log),
# cartella del dump (solo se l'ha creata il toolkit e non contiene altro) e directory object.
# Non cancella mai una cartella con dentro file che non sono di questo job.
# A mano: chiede conferma a ogni passo.
# Automatico (DPKIT_AUTO=1, lo lancia la sequenza autonoma solo se l'import e' finito senza errori e PULIZIA_AUTO=yes):
#   non chiede nulla; i log di Data Pump vengono spostati nel kit (log_datapump/) prima di cancellare il resto;
#   cartella e directory object si tolgono solo se li ha creati il toolkit.
set -u
D="__RM_PATH__"
OBJ="__RM_DIR__"
AUTO=no; [ "${DPKIT_AUTO:-}" = "1" ] && AUTO=si
if [ "$AUTO" = "si" ] && [ "__PULIZIA_AUTO__" != "si" ]; then
  echo "Pulizia automatica disattivata (PULIZIA_AUTO=no): lascio tutto com'e'. Per pulire: Altro > Pulizia a fine lavoro."
  exit 0
fi
KD="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"

# ask "domanda" -> imposta r (in automatico risponde sempre s)
ask() {
  if [ "$AUTO" = "si" ]; then r=s; echo "$1 s (automatico)"; else read -r -p "$1 " r; fi
}

case "$D" in
  ""|/|/u01|/u01/app|/home|/tmp|/var|/usr|/etc|/opt|"$HOME") echo "Il percorso $D e' troppo generico: non lo tocco."; exit 1 ;;
esac
[ -d "$D" ] || { echo "La cartella $D non esiste: niente da pulire."; D=""; }
MARK=no
REMOVED=no

if [ -n "$D" ]; then
  cd "$D" || exit 1
  [ -f .dpkit_creata ] && MARK=si
  LOGS="exp___DUMP__.log exp_extra___DUMP__.log imp___DUMP__.log imp_extra___DUMP__.log imp_extra_sql___DUMP__.log"
  echo "Cartella: $D  (creata dal toolkit: $MARK)"
  if [ "$AUTO" = "si" ]; then
    # i log di Data Pump servono per capire cosa e' successo: li metto al sicuro nel kit prima di cancellare
    LL=$(ls -d $LOGS 2>/dev/null)
    if [ -n "$LL" ] && [ -n "$KD" ]; then
      mkdir -p "$KD/log_datapump" && for f in $LL; do mv -f "$f" "$KD/log_datapump/" 2>/dev/null || cp -f "$f" "$KD/log_datapump/" && rm -f "$f"; done
      echo "Log di Data Pump spostati in $KD/log_datapump"
    fi
    FILES=$(ls -d __DUMP___[0-9]*.dmp extra___DUMP__.dmp extra___DUMP__.sql ddl___DUMP___*.sql 2>/dev/null)
  else
    FILES=$(ls -d __DUMP___[0-9]*.dmp extra___DUMP__.dmp extra___DUMP__.sql ddl___DUMP___*.sql $LOGS 2>/dev/null)
  fi
  if [ -n "$FILES" ]; then
    echo "File di questo job:"; ls -l $FILES; du -ch $FILES | tail -1
    echo "Attenzione: i DDL contengono gli hash delle password, i dump contengono i dati."
    ask "Cancello questi file? (irreversibile) [s/N]"
    if [ "$r" = "s" ]; then rm -f $FILES && echo "File cancellati."; else echo "File lasciati."; fi
  else
    echo "Nessun file di questo job in $D."
  fi
  rm -f /tmp/md5_dump.txt
  ALTRI=$(ls -A | grep -v '^\.dpkit_creata$')
  if [ -n "$ALTRI" ]; then
    echo "La cartella contiene altri file: non la rimuovo."
    echo "$ALTRI" | head -20
  elif [ "$MARK" = "si" ]; then
    ask "Rimuovo la cartella $D (creata dal toolkit, ora vuota)? [s/N]"
    if [ "$r" = "s" ]; then
      cd / && rm -f "$D/.dpkit_creata" && rmdir "$D" && { echo "Cartella rimossa."; REMOVED=si; }
    else
      echo "Cartella lasciata."
    fi
  else
    echo "La cartella esisteva gia' prima del job: la lascio (e' vuota)."
  fi
fi

echo
# in automatico il directory object si toglie solo se la cartella l'ha creata il toolkit (altrimenti poteva esistere gia')
DROPOBJ=ask
if [ "$AUTO" = "si" ] && [ "$MARK" != "si" ]; then DROPOBJ=no; echo "Directory object $OBJ lasciato (non e' certo che l'abbia creato il toolkit)."; fi
if [ "$DROPOBJ" = "ask" ]; then
  ask "Elimino anche il directory object $OBJ dal database? [s/N]"
  if [ "$r" = "s" ]; then
sqlplus -s / as sysdba <<SQL
set feedback on
drop directory $OBJ;
SQL
  else
    echo "Directory object lasciato."
  fi
fi
__RM_EXTRA__
exit 0
