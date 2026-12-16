# Cronologia delle versioni

Tutto quello che e' cambiato, dalla piu' recente. Per come si usa il programma: [LEGGIMI.md](LEGGIMI.md).

## Novita' 3.6.0 - pulizia automatica a fine lavoro

- **"Esegui in autonomia sul server"**: se l'import finisce **senza errori ne' avvisi** e nessun altro passo e' fallito, il programma lancia da solo i passi 95. Toglie i file del job (dump, DDL con le password), la cartella e il directory object **se li ha creati il toolkit** (segno `.dpkit_creata`) e, col metodo network, il db link pubblico. Una cartella con file estranei non viene mai rimossa; un directory object che potrebbe esistere gia' non viene toccato.
- I **log di Data Pump** (`exp_*`, `imp_*`) non si cancellano: vengono spostati nel kit sul server, in `log_datapump/`.
- Se c'e' un errore o un avviso, la pulizia **non** parte e i file restano per i controlli: poi *Altro > Pulizia a fine lavoro* (a mano, con conferma a ogni passo, come prima).
- Opzione `PULIZIA_AUTO` (default `yes`, in *Cosa portare*): `no` = non tocca mai niente.
- Messaggio di conferma della sequenza autonoma riscritto (passi con conferma: DDL, grant, import extra).
- README riscritto: l'uso e' in cima, c'e' la tabella dei passi, la sezione "Se qualcosa va storto" e la guida al metodo network. La cronologia e' in questo file.
- `costruisci.sh` trova da solo il JDK: `JAVA_HOME`, poi `ORACLE_HOME/jdk` (quello che c'e' gia' sul server Oracle), poi la home letta da `/etc/oratab`, poi il PATH. Cosi' sul server basta `wget` del repo e `./costruisci.sh`.

## Novita' 3.5.2

- Passo 25 (db link) lanciato da *Esegui selezionati*: la password del **sorgente** che hai inserito in *Utenti e password* viene inviata da sola (prima il prompt arrivava al passo senza risposta automatica, e poteva essere usata la password sbagliata).

## Novita' 3.5.1

- Passo 25 (db link): password con `&` ora funzionano; se il link non si crea, il messaggio spiega la causa (ORA-01017 = password del sorgente, ORA-12514 = servizio non raggiungibile dal target).

## Novita' 3.5.0 - tema scuro

- Nuova interfaccia **scura e minimale**, nello stile di VS Code: sfondo grigio scuro, testo chiaro, un solo colore di accento (blu), console integrata scura. Nessuna funzione cambia.

## Novita' 3.4.0 - pensato per chi non conosce il programma

- **Guida** in quattro passi: compare al primo avvio e si riapre dal pulsante *Guida*.
- **Configura** riorganizzata: in cima solo *Essenziale* e *Connessioni*; cartelle, utenti e opzioni avanzate sono in sezioni a parte, con etichette e aiuti in italiano semplice.
- **Niente piu' campi obbligatori oscuri**: cartelle (`DP_PATH`, `TGT_DP_PATH`), nome del lavoro e nome del db link si propongono da soli. Bastano schemi, i due database e l'IP del target. *Raccogli* propone una cartella nella home dell'utente oracle.
- Se manca qualcosa, il programma apre la sezione giusta e seleziona il campo, invece di mostrare il nome tecnico della variabile.
- Il campo *Come migrare* spiega i due metodi (con file dump / diretto via db link).

## Novita' 3.3.0 - ruoli, profili e grant anche con il metodo network

- Con **METODO=network** e `INCLUDE_DDL=yes` il kit ora porta anche profili, ruoli custom, utenti (con password e quote) e i grant, compresi quelli ricevuti sugli oggetti di altri schemi. Usa gli stessi passi del metodo dump: `26_export_ddl.sql` sul sorgente, `40_copia.sh` (copia solo i piccoli file DDL), `36_tgt_ddl.sh` prima dell'import e `56_tgt_grant_ruoli.sh` dopo.
- Serve `TGT_HOST` per copiare i file DDL (una cartella sul sorgente dove finiscono, proposta in automatico). Con `INCLUDE_DDL=no` il kit network non porta ruoli e grant e mostra un avviso.
- I file DDL contengono hash delle password: i passi 90 e 95 li cancellano a fine lavoro.

## Novita' 3.2.7

- Sequenza autonoma: l'output di ogni passo si salva man mano che arriva (non solo a fine sequenza), cosi' il dettaglio del passo e' consultabile subito. Prima il report mostrava "output non disponibile" se lo aprivi prima della fine.

## Novita' 3.2.6

- Controllo preliminare: la stima della dimensione degli schemi non fallisce piu' quando sqlplus restituisce righe vuote, e se fallisce mostra l'errore ORA- vero.

## Novita' 3.2.5

- Il db link (passo 25, ora `25_tgt_dblink.sh`) funziona anche nella **sequenza autonoma**: usa la password del sorgente che hai gia' inserito, senza altri prompt. Lanciato a mano la chiede.
- Password con virgolette: non supportata da questo passo (si crea il link a mano).

## Novita' 3.2.4

- Import network: lo SCN si legge collegandosi al target come utente Data Pump (`utente@TGT_TNS`, la stessa strada di impdp), non piu' con `sqlplus / as sysdba`: cosi' si usa il db link del PDB giusto. Se fallisce, il passo stampa l'errore ORA- vero.
- Lo SCN si legge solo con FLASHBACK=scn.
- `25_tgt_dblink.sql` stampa il container in cui crea il link.

## Novita' 3.2.3

- Il messaggio "Mancano questi valori" ora indica anche il metodo in uso (dump o network) e dove cambiarlo (sezione Opzioni).

## Novita' 3.2.2 - ORACLE_SID e ORACLE_HOME dall'ambiente

- Nella scheda 1 `ORACLE_SID` e `ORACLE_HOME` possono restare **vuoti**: si usano quelli gia' impostati. In locale, quelli del terminale da cui hai aperto il programma; via SSH, quelli del profilo dell'utente sul server (`~/.bash_profile`, `~/.profile`, `~/.bashrc`).
- Se compili un campo, vince quello compilato.
- Se mancano ancora, il passo si ferma subito con un messaggio chiaro.
- In locale il programma va aperto da un terminale dove le variabili sono esportate (aprendolo con doppio clic dal desktop l'ambiente spesso e' vuoto).

## Novita' 3.2.1 - correzioni al metodo network

- **METODO=network**: non chiede piu' `DP_PATH` (nessun dump sul sorgente). Serve solo `TGT_DP_PATH`, la cartella del target dove finisce il log dell'import. I passi 10, 40, 90 e 95 lato sorgente non vengono generati.
- **Db link pubblico**: `25_tgt_dblink.sql` crea un link PUBBLICO a utente fisso. Prima lo creava privato in SYS, ma impdp gira come `system` e un link privato lo puo' usare solo il suo proprietario. Il passo 95 offre anche `drop public database link`.
- I passi 10 e 30 ora falliscono davvero se `create directory` da' errore (prima il passo risultava OK anche con ORA-65040). Avviso se il nome e' `DATA_PUMP_DIR`: in un PDB non si puo' ridefinire, usare per esempio `DP_DIR`.
- Avvisi nel kit per il metodo network: ruoli custom, profili e db link non vengono portati; senza FLASHBACK=scn i dati possono essere incoerenti.
- L'import dipende anche dal passo 25 (se il link non si crea, l'import viene saltato).

## Novita' 3.2.0 - pulizia a fine lavoro

- **Altro > Pulizia a fine lavoro**: esegue i passi `95_rimuovi_src.sh` e `95_rimuovi_tgt.sh`. Ognuno cancella, con conferma, i file di questo job (dump, DDL con gli hash delle password, log), poi la cartella del dump se l'ha creata il toolkit e non contiene altro, poi il directory object. Una cartella con dentro altri file non viene mai rimossa; percorsi generici (`/`, `/tmp`, `/u01`...) sono rifiutati.
- I passi 10 e 30 ora lasciano un segno (`.dpkit_creata`) solo se la cartella l'hanno creata loro: una cartella che esisteva gia' non viene mai rimossa.
- **Altro > Rimuovi il kit copiato sui server**: toglie `~/kit_...` dai server raggiunti via SSH (script e log di esecuzione). Dump e cartelle Data Pump non si toccano.
- **Lavori > Elimina lavoro**: cancella da questo computer la cartella del kit selezionato (config, log, report).
- I passi 95 sono facoltativi e in autonomia sul server non partono mai da soli, come i 90.

## Novita' 3.1.0 - interfaccia piu' diretta

- **Schede in alto** (Lavori, 1 Raccogli, 2 Configura, 3 Esegui) con una riga di guida sotto; Report errori, Console e cartella di lavoro sono nella barra in alto.
- **Configura**: sezioni a scomparsa su due colonne. Aperte: Connessioni e Cosa migrare. Chiuse: Tablespace, Opzioni, Opzioni avanzate (si aprono da sole se contengono valori non predefiniti). "Espandi tutto" le apre tutte. Cliccando un campo, la spiegazione compare nel riquadro **Aiuto sul campo** a destra.
- **Esegui**: in primo piano solo Esegui selezionati, Esegui in autonomia sul server, Riparti dal fallito, Ferma sequenza e Utenti e password. Anteprima comandi, Stato job, Riaggancia, Segui background, Report errori e Cartella del kit sono nel menu **Altro**. Seleziona tutti / Nessuno stanno accanto al nome del lavoro.
- Nessuna funzione tolta: stessi script, stessi kit, stesse opzioni.

## Correzione 2.9.1 - ruoli e privilegi

- `ROLES_SCOPE=utenti` (default) ora porta **solo** i ruoli assegnati agli utenti migrati e i ruoli dei ruoli (a catena), con i loro privilegi di sistema, di oggetto e i ruoli annidati. Prima includeva anche i ruoli con grant sugli oggetti degli schemi: quel comportamento e' ora `ROLES_SCOPE=oggetti`. `tutti` porta tutti i ruoli custom (come lo script 1_export_ddl.sql originale).
- Privilegi degli utenti: grant di sistema, ruoli, ruoli di default, quote (passo 36) e grant su oggetti di altri schemi (passo 56, dopo l'import).
- **Il DDL di utenti, ruoli e grant ora funziona anche con REMAP_SCHEMA / REMAP_TABLESPACE**: sul target 36 e 56 sostituiscono i nomi tra apici (`"VECCHIO"` -> `"NUOVO"`) prima di applicarlo.

## Novita' 2.9.0

- **Spazio nel controllo preliminare** (`_spazio.sh`, lanciato da "Esegui in autonomia"): stima dei dati degli schemi e del dump (con `content`/`compression`), spazio libero nella cartella dump di sorgente e target, spazio residuo dei tablespace che esistono gia' e posto per creare quelli mancanti (filesystem o diskgroup ASM). Spazio insufficiente = errore che blocca l'avvio (a meno che tu confermi).
- **Banda e metodo**: il controllo misura la banda ssh sorgente->target e stima la durata della copia dei dump; consiglia `METODO=network` se la copia supera 30 minuti (network resta mai provato su sistemi reali).
- **Invalidi sorgente/target**: 60 e 61 scrivono `invalidi_src.txt` / `invalidi_tgt.txt`; il nuovo confronto `@invalidi` segnala solo quelli invalidi sul target e validi sul sorgente.
- **Pulizia a fine lavoro** (`90_pulizia_src.sh`, `90_pulizia_tgt.sh`, opzionali): cancella i DDL con gli hash delle password e, a parte e solo se rispondi, i dump. In autonomia i dump non vengono mai cancellati.
- **Riparti dal fallito**: seleziona i passi non riusciti, saltati, interrotti o mai eseguiti e lascia fuori quelli gia' OK, poi li esegue in autonomia o in primo piano.
- **`PARALLEL=auto`**: usa le CPU del server al momento dell'export/import (massimo 8) e il grado automatico per le statistiche.
- Per un CDB: compila il campo PDB (scheda 1) e usa in SRC_TNS/TGT_TNS il service del PDB.

## Correzione 2.8.1 - profili/ruoli/db link dell'export extra

L'export extra (`25_export_extra.sh`) usava `full=y include=PROFILE,DB_LINK` senza filtri, quindi portava **tutti** i profili (e i db link, e i ruoli con DDL spento) del database. Ora il filtro sui nomi e' in `extra_<dump>.par`: solo i profili degli utenti migrati, i ruoli collegati a loro (catena inclusa, secondo `ROLES_SCOPE`) e i db link degli schemi + PUBLIC. Lo shim `_pw.sh` unisce il parfile al proprio.

## Novita' 2.8.0 - log settorializzato

- Console: ogni passo ha intestazione `==== [n/N] passo - lato ====` e piede `-- esito passo: stato in durata | errori: X da controllare, Y a cascata, Z attesi` con le prime cause probabili.
- Output di ogni passo salvato nel kit in `esiti/<passo>.log` (esito, durata, ora): resta leggibile dopo aver chiuso il programma, anche per le sequenze autonome sul server (log pipe diviso per passo).
- **Report errori** (pulsante o doppio clic su un passo): passi con esito/durata/conteggi; dettaglio con riepilogo, righe da controllare e output completo a richiesta.
- A fine sequenza: tabella riassuntiva in console e in `report_esecuzione.txt`.
- `pipe.sh` scrive `---- esito <passo>: <stato> in Ns ----` per ogni passo.

## Novita' 2.7.0
- **Ruoli**: nuova opzione `ROLES_SCOPE` (default `utenti`): si portano solo i ruoli custom usati dagli schemi (assegnati agli utenti, anche a catena tra ruoli, o con grant su oggetti degli schemi). `tutti` = tutti i ruoli custom. Prima il DDL esportava tutti i ruoli custom e l'export extra (`include=ROLE`) li riportava una seconda volta, anche quelli Oracle-maintained. Con il DDL attivo l'export extra ora porta solo profili e db link.
- **Errori classificati**: il riepilogo separa DA CONTROLLARE (probabili cause, es. tablespace mancante), A CASCATA (ORA-39112, ORA-31625, ORA-01917/01918... conseguenze di altro) e ATTESI/IGNORABILI (ORA-31684 esiste gia', ORA-39082 avvisi di compilazione...), con quante volte compaiono.
- **Sequenza autonoma che prosegue**: nuova casella "prosegui anche dopo errori" (attiva di default). Un passo in errore non ferma tutto: vengono saltati solo i passi che ne dipendono (es. se la copia dei dump fallisce, import e DDL del target non partono; il post-import e le verifiche proseguono). Data Pump con codice 5 (terminato con errori) e' un successo con avvisi. A fine sequenza vedi quanti passi sono in errore o saltati; il log completo resta sul server.

## Novita' 2.6.3
- **Controllo preliminare** prima di avviare la sequenza autonoma: dal sorgente verifica ssh senza password verso il target, kit presente sul target e `expdp`/`impdp` nei due ORACLE_HOME (`_pipe.sh check`, nessuna modifica). Se qualcosa non va vedi l'errore subito e scegli: Annulla o Avvia comunque.

## Correzione 2.6.2
- Passo 40 (copia dump): ssh/scp con BatchMode, `StrictHostKeyChecking=accept-new` e timeout. Una chiave host sconosciuta viene accettata da sola; se non riesce, il messaggio indica cosa provare (chiave cambiata: `ssh-keygen -R`; password richiesta: `ssh-copy-id`).

## Correzione 2.6.1
- "Esegui in autonomia sul server" funziona anche se il programma gira gia' sul server sorgente (connessione locale).
- Con piu' passi e la casella "in background", un avviso spiega la differenza: la casella mette in background solo il singolo export/import, i passi successivi li lancia il programma. Per far proseguire tutto a programma chiuso serve il pulsante "Esegui in autonomia sul server".

## Novita' 2.6.0 - sequenza autonoma sul server
- **Esegui in autonomia sul server**: avvia l'intera sequenza selezionata (export, copia, import, DDL, post-import) sul server sorgente con un processo staccato (`_pipe.sh`). Continua anche se chiudi il programma o cade la connessione. I passi del target li lancia il sorgente via ssh. Si ferma al primo errore.
- Riapri il lavoro dalla scheda **Lavori** ("Apri e continua"): ritrovi lo stato dei passi e ti riagganci al log. **Ferma sequenza** la interrompe (i job Data Pump gia' partiti continuano: usa Stato job).
- **Password**: le inserisci una volta nel dialogo Utenti e password; vanno al server via stdin, restano solo nell'ambiente del processo (visibile a oracle e root), mai su disco, in `ps` o nei log.
- **Passi con conferma** (DDL profili/ruoli/utenti, grant, import extra): scegli in anticipo se applicarli o saltarli.
- Requisiti: ssh senza password sorgente->target (come per la copia dei dump), `TGT_HOST` raggiungibile dal sorgente, connessione ssh al sorgente impostata. Non adatto al passo `25_tgt_dblink.sql` (chiede una password sul momento). I confronti finali li fa il programma. Provato con passi finti, non ancora su server reali.

## Correzione 2.5.1
- **Tablespace temporanei**: la raccolta (`TS_LIST`) ora include anche i tablespace TEMPORARY degli utenti (formato `NOME:MB:T`) e quelli con sola quota. Il passo 35 li crea con `create temporary tablespace ... tempfile`. Prima mancavano e l'import falliva con ORA-00959 sugli utenti, con centinaia di errori a cascata. Il riepilogo segnala ORA-00959 come causa principale.

## Novita' 2.5.0
- **Scheda Lavori**: elenco di tutti i kit nella cartella di lavoro, con stato (passi OK, con errori, IN BACKGROUND). Chiudi il programma quando vuoi: riaprilo, scegli il lavoro e "Apri e continua" ripristina i passi gia' fatti e ti riaggancia al job in background.
- Stato dei passi salvato nel kit (`stato_passi.txt`).
- **Utenti e password** in un solo dialogo: utente e password di sorgente e target. Nuova opzione `TGT_DB_USER` (utente Data Pump sul target, vuoto = come il sorgente).
- **Errori leggibili**: un passo fallito mostra una finestra scorrevole con le righe ORA-/UDE- e la coda dell'output; doppio clic sulla riga del passo o pulsante "Errori" per rileggerli. A fine esecuzione c'e' il riepilogo (OK / in errore).
- Pulsanti della scheda Esegui riordinati; i job server-side hanno un gruppo a parte.

## Correzione 2.4.0
- Password Data Pump: non viene piu' scritta in un prompt (expdp/impdp la leggono dal terminale e rifiutavano l'input con UDE-00002). Con la password impostata nelle Credenziali, il passo parte senza prompt: la password va in un file parametri temporaneo (permessi 600, cancellato subito) e non compare in `ps` ne' nei log. Vale anche per il background.

Correzione 2.3.3: nel background la password viene inviata solo dopo che expdp/impdp hanno mostrato il prompt `Password:` (prima poteva arrivare troppo presto e venire scartata, con esito "password sbagliata" o job fermo).

Correzione 2.3.2: il background non passava la password a expdp/impdp (ORA-01005, UDE-00002): le utility la leggono dal terminale e non da stdin. Ora il passo gira dentro `script` (terminale virtuale) e la password viene inviata solo dopo aver spento l'echo. Se il login viene rifiutato il job si ferma da solo invece di restare in attesa. Serve il comando `script` sul server (util-linux): se manca, il passo parte in primo piano.

Correzione 2.3.1: i pulsanti *Password...*, *Esegui selezionati*, *Stato job* e *Riaggancia* andavano in errore ("Cannot call invokeAndWait from the event dispatcher thread") perché aprivano i dialoghi dal thread sbagliato.

Novità della 2.3:

- **Password una volta sola**: il pulsante *Password...* (e la finestra che compare prima di un export/import) memorizza le password Data Pump di sorgente e target solo in memoria. expdp/impdp non le chiedono più a ogni passo. L'utente è quello del config (`DB_USER`); per cambiarlo si modifica la scheda 2 e si rigenera il kit.
- **In background sul server** (casella *Export/import in background*, attiva di default): export e import partono staccati dal terminale, quindi si può chiudere la finestra o perdere la connessione. La password passa da una fifo verso un terminale virtuale (mai su disco né negli argomenti). La finestra segue il log; *Annulla* smette solo di seguire. *Segui background* riprende, anche dopo aver chiuso e riaperto il programma sullo stesso kit. A fine job mostra il riepilogo ORA-. Per tornare al primo piano togli la spunta.
- **DDL di profili, ruoli, utenti e grant dei ruoli** (`INCLUDE_DDL`, attivo di default; ignorato con i remap): passo 26 sul sorgente (genera `ddl_<dump>_01..04`), 36 sul target prima dell'import (profili, ruoli, utenti con password e quote), 56 dopo l'import (grant dei ruoli custom e grant sugli oggetti degli utenti). I file contengono gli hash delle password: cancellarli a fine lavoro. Se i db link non servono, `INCLUDE_EXTRA="no"` evita il passo 55, che ora è in parte ridondante.
- I controlli di struttura (63) verificano anche ruoli custom, loro grant e limiti dei profili.
- Il copia-kit sul server non sovrascrive più i file di un job in esecuzione.

Novità della 2.2:

- **Job Data Pump lato server**: un export/import gira dentro il database, quindi se la finestra o l'SSH si interrompono il job continua. Prima di ogni export/import la finestra controlla `dba_datapump_jobs` e, se c'è già un job in corso, ti avvisa invece di lanciarne un secondo (puoi saltare il passo o interrompere). I job fermi (`NOT RUNNING`) vengono segnalati.
- **Stato job** (scheda Esegui): elenca i job presenti e l'avanzamento, in sola lettura.
- **Riaggancia**: si collega a un job in corso con `impdp/expdp attach=`, chiede la password e poi propone `STATUS` o `EXIT_CLIENT` (esce lasciando il job in esecuzione).
- **Più veloce**: su Linux/Mac una sola connessione SSH viene riusata da tutti i passi; la console non rallenta con output molto lunghi.

Novità della 2.1:

- **Log**: tutto quello che vedi in console viene scritto anche in `log_esecuzione.txt` dentro la cartella del kit (prima del kit: `log_raccolta.txt` in `lavoro/`). Le password non compaiono. *Apri log* lo apre.
- **Connessioni suggerite**: *Raccogli* legge anche i servizi attivi e la porta del listener; *Unisci e continua* compila `Connessione al sorgente/target` come `host:porta/servizio` (controlla che il servizio sia quello giusto, soprattutto su RAC e PDB).
- **Riepilogo Data Pump**: dopo export e import la finestra conta i codici `ORA-`/`IMP-`/`EXP-`, li spiega in italiano e scrive l'esito nella tabella (OK, CON N ERRORI, ERRORE FATALE).
- **Opzioni avanzate** nascoste di default (spunta *Mostra opzioni avanzate*); barra di stato in basso.

La console in basso mostra l'output. Quando un programma chiede una password o `[s/N]` si apre una finestra; per altre risposte c'è il campo *Risposta manuale*.

