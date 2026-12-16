# Oracle Data Pump Toolkit 3.6.0

Una finestra (`DataPumpToolkit.jar`) che fa tutto il giro di una migrazione **per schemi** tra due database Oracle: raccoglie i valori, genera gli script Data Pump, li esegue sui server, confronta i risultati e a fine lavoro ripulisce.
Le password non finiscono mai in un file: expdp/impdp le chiedono e la finestra le chiede a te, una volta.

## Come si usa (5 minuti)

**Cosa serve:** Java 8 o successivo sul computer da cui lanci il programma. I due database sono Oracle su Linux. Si lavora come utente `oracle`, sul server stesso oppure da un altro computer via SSH con chiave.

**Avvio:** `java -jar DataPumpToolkit.jar`, oppure `avvia.sh` (Linux/Mac) o `Avvia.bat` (Windows). Il programma e' grafico: sul server serve `ssh -X`, quindi di solito conviene avviarlo dal tuo PC. Si collega da solo ai server via SSH.

**Da GitHub** (il repo ha solo i sorgenti, il jar si costruisce in un attimo, anche sul server Oracle: usa da solo il JDK dentro `ORACLE_HOME`):

    wget https://github.com/adamljouad/oracledp-toolkit/archive/refs/heads/main.zip -O oracledp-toolkit.zip
    unzip oracledp-toolkit.zip && cd oracledp-toolkit-main
    ./costruisci.sh          # crea DataPumpToolkit.jar
    ./avvia.sh

1. **Raccogli.** Scegli dove stanno i due database (questo computer o via SSH) e premi *Raccogli valori*. E' una lettura (solo `select`). `ORACLE_SID` e `ORACLE_HOME` si possono lasciare vuoti: si usano quelli gia' impostati.
2. **Configura.** Controlla solo *Essenziale* (schemi, metodo) e *Connessioni*. Tutto il resto ha un valore gia' pronto. Premi *Genera kit*: nasce la cartella `lavoro/kit_<nome>/` con gli script numerati.
3. **Esegui.** I passi sono gia' spuntati. Premi *Esegui selezionati* (li lancia il programma, uno alla volta) oppure *Esegui in autonomia sul server* (parte sul server e continua anche se chiudi il programma).
4. **Controlla.** I passi di confronto dicono se righe e oggetti coincidono; *Report errori* spiega ogni errore. La pulizia a fine lavoro e' automatica in autonomia (vedi sotto).

Se ti blocchi, il pulsante *Guida* in alto ripete questi passi e la *Console* mostra cosa sta succedendo.

## Quale metodo?

| | **Con file dump** (`METODO=dump`) | **Diretto via db link** (`METODO=network`) |
|---|---|---|
| Come lavora | `expdp` sul sorgente, copia dei file sul target, `impdp` sul target | `impdp` sul target legge direttamente dal sorgente |
| File dump | si, copiati con `scp` dal passo 40 | no |
| Db link | no | si, lo crea il passo 25 |
| Adatto a | database grandi o rete lenta | database piccoli o medi, meno passi |
| Coerenza dei dati | `FLASHBACK_SCN` all'export | `FLASHBACK_SCN` letto dal target e passato a `impdp` |

### Il metodo network, in breve

- **Il db link lo crea il toolkit** (passo 25, sul target). E' un link **pubblico** a utente fisso: `impdp` gira come `system` e un link privato lo puo' usare solo il suo proprietario. Si collega al sorgente come utente `DB_USER` e usa la password del sorgente che hai inserito in *Utenti e password*. Password con virgolette non supportate (in quel caso crea il link a mano).
- **Lo SCN** (`FLASHBACK=scn`, default) fissa il momento della copia: il passo 50 lo legge collegandosi al target come utente Data Pump e lo passa a `impdp`. Senza SCN i dati possono essere incoerenti tra tabelle.
- Sorgente e target restano legati per tutta la durata dell'import. I dati viaggiano via db link: non c'e' dump da copiare.
- Il service del db link (`SRC_TNS`) deve essere raggiungibile **dal target**, non solo da te.
- Colonne `LONG` fanno fallire il metodo network (`ORA-31679`): in quel caso usa dump.
- Serve comunque una cartella (e un directory object) sul target per il log dell'import; sul sorgente solo se porti anche utenti, ruoli e grant (`INCLUDE_DDL=yes`, vedi sotto).
- A fine lavoro il db link si elimina con la pulizia (passo 95): contiene la password del sorgente.

## Cosa viene portato

- **Schemi**: tabelle, indici, viste, codice, sequenze... (`CONTENT`: `all`, `metadata_only`, `data_only`). Con `TABLE_EXISTS_ACTION` scegli cosa fare se una tabella esiste gia' sul target (`skip` di default).
- **Tablespace**: il passo 35 crea quelli mancanti sul target (anche temporanei), controlla lo spazio, e funziona anche con ASM (`TGT_DF_DIR=+DATA`) o OMF.
- **Utenti, ruoli, profili e grant** (`INCLUDE_DDL=yes`, default, **sia con dump sia con network**): passo 26 sul sorgente genera i DDL, passo 36 li applica sul target *prima* dell'import (profili, ruoli, utenti con password e quote), passo 56 *dopo* l'import (grant dei ruoli e grant su oggetti di altri schemi). Con `ROLES_SCOPE=utenti` (default) si portano solo i ruoli assegnati agli utenti migrati e quelli annidati; `oggetti` e `tutti` ne portano di piu'.
- **Rinomina**: `REMAP_SCHEMA` e `REMAP_TABLESPACE` (i DDL sul target vengono riscritti di conseguenza).
- Se **non** vuoi portare ruoli e grant, `INCLUDE_DDL=no`: il kit lo segnala negli avvisi, perche' le viste che dipendono dai grant risulterebbero invalide.
- **Il passo 38 non cancella niente**: elenca gli utenti gia' presenti sul target con i `drop` commentati. Se rifai un lavoro sullo stesso target, i `drop user ... cascade` e `drop role` li esegui tu (in un PDB prima `alter session set container=<pdb>`), poi verifichi con `dba_users` e `dba_roles`.

## Esecuzione

- **Esegui selezionati**: il programma lancia un passo alla volta e ti chiede conferma. Le password si inseriscono una volta sola (*Utenti e password*): vanno solo in memoria.
- **Esegui in autonomia sul server**: il programma copia il kit sul server sorgente e avvia `_pipe.sh`, che esegue la sequenza (sorgente e, via ssh, target). Prima fa un **controllo preliminare**: ssh senza password verso il target, kit presente, `expdp`/`impdp`, spazio sui dischi, banda. Se un passo fallisce prosegue con quelli che non ne dipendono (casella "prosegui anche dopo errori"). Riapri il lavoro dalla scheda *Lavori* per rivedere lo stato; *Ferma sequenza* la interrompe (i job Data Pump gia' partiti continuano: *Stato job*).
- **Riparti dal fallito**: seleziona solo i passi non riusciti, saltati o mai eseguiti.
- **Passi con conferma** (DDL, grant, import extra): in autonomia scegli in anticipo se applicarli o saltarli.
- Per chi lavora in **ssh**: serve l'accesso con chiave, `ssh-copy-id oracle@host`, e il sorgente deve poter fare `scp` verso il target (`TGT_HOST` = IP raggiungibile dal sorgente, non l'IP NAT di VirtualBox).

## I passi

L'ordine e' quello consigliato. Con network non ci sono 20, 25_export_extra e 55; con network senza DDL non ci sono neanche 10, 26, 36, 40, 56.

| Passo | Dove | Cosa fa |
|---|---|---|
| 10 `10_src_directory.sh` | sorgente | crea cartella e directory object (lascia `.dpkit_creata` se l'ha creata lui) |
| 20 `20_export.sh` | sorgente | export Data Pump (SCN fresco, RAC gestito) |
| 25 `25_export_extra.sh` | sorgente | export di ruoli, profili e db link degli schemi (solo dump) |
| 26 `26_export_ddl.sql` | sorgente | DDL di profili, ruoli, utenti e grant |
| 40 `40_copia.sh` | sorgente | copia dump e DDL sul target e controlla gli md5 (con network solo i DDL) |
| 30 `30_tgt_directory.sh` | target | crea cartella e directory object |
| 35 `35_tgt_tablespace.sql` | target | crea i tablespace mancanti, controlla lo spazio |
| 38 `38_tgt_pulizia.sql` | target | elenca gli utenti in conflitto (nessun drop) |
| 25 `25_tgt_dblink.sh` | target | crea il db link pubblico verso il sorgente (solo network) |
| 36 `36_tgt_ddl.sh` | target | profili, ruoli, utenti con password e quote |
| 55 `55_import_extra.sh` | target | ruoli, profili, db link dall'export extra (solo dump) |
| 50 `50_import.sh` | target | import Data Pump |
| 56 `56_tgt_grant_ruoli.sh` | target | grant dei ruoli custom e grant su oggetti di altri schemi |
| 70 `70_post_import.sql` | target | ricompila, raccoglie le statistiche, elenca gli invalidi rimasti |
| 60 / 61 | sorgente / target | oggetti, invalidi, righe per tabella |
| `@conta`, `@invalidi` | programma | confronta righe e invalidi (segnala solo invalidi sul target e validi sul sorgente) |
| 63 / 64 / `@profondo` | entrambi | controllo profondo: struttura e hash dei dati (facoltativo, lento) |
| 90 `90_pulizia_*.sh` | entrambi | cancella i DDL (hash password) e, se vuoi, i dump (facoltativo) |
| 95 `95_rimuovi_*.sh` | entrambi | pulizia finale (vedi sotto) |

## Pulizia a fine lavoro

I passi 95 tolgono: i file del job (dump, DDL con le password), la cartella (solo se l'ha creata il toolkit e non contiene altro), il directory object, e col network il db link pubblico. Non toccano mai una cartella con file estranei o percorsi generici (`/`, `/tmp`, `/u01`, la home).

- **A mano**: *Altro > Pulizia a fine lavoro*. Chiede conferma a ogni passo, in console.
- **Automatica** (`PULIZIA_AUTO=yes`, default): con *Esegui in autonomia sul server*, se l'import e' finito **senza errori ne' avvisi** e nessun altro passo e' fallito, parte da sola alla fine. I log di Data Pump (`exp_*`, `imp_*`) vengono prima spostati nel kit sul server, in `log_datapump/`. La cartella e il directory object si tolgono solo se li ha creati il toolkit. Se c'e' un errore o un avviso, non parte: i file restano per i controlli e poi usi la pulizia a mano. `PULIZIA_AUTO=no` la disattiva.
- *Altro > Rimuovi il kit copiato sui server* toglie anche `~/kit_<nome>` dai server (script, esiti e log); *Lavori > Elimina lavoro* cancella il kit da questo computer.

## Se qualcosa va storto

| Cosa vedi | Cosa significa | Cosa fare |
|---|---|---|
| **"Mancano questi valori"** | un dato obbligatorio non e' compilato. Il messaggio dice anche il metodo in uso | il programma apre la sezione e seleziona il campo. Servono schemi, i due database e `TGT_HOST` (con dump o DDL). Controlla *Come migrare* in *Essenziale*: se hai lasciato `dump` mancano le cartelle |
| **ORA-01017** al passo 25 | la password del **sorgente** e' sbagliata (il link si collega li') | reinserisci la password in *Utenti e password* (utente `DB_USER`), rilancia il passo 25 |
| **ORA-12514 / ORA-12541** al passo 25 | il target non raggiunge il servizio del sorgente | `SRC_TNS` deve funzionare dal server target (prova `tnsping` o `sqlplus` da li') |
| **ORA-65040** ai passi 10/30 | in un PDB `DATA_PUMP_DIR` non si puo' ridefinire | usa un altro nome (`DP_DIR`, il default) |
| **"SCN dal sorgente non disponibile"** (passo 50, network) | la connessione al target come utente Data Pump non riesce | il passo stampa l'errore ORA- vero: di solito password o servizio del target |
| **ORA-01919 role 'X' does not exist**, viste invalide dopo l'import | ruoli e grant non portati | con `INCLUDE_DDL=yes` (default) vanno eseguiti 26, 40, 36 e 56 |
| **ORA-31684 / ORA-39151** (esiste gia') | utente, ruolo o tabella gia' presenti sul target: sono attesi | se vuoi riportare tutto da capo elimina prima utenti e ruoli sul target (vedi passo 38) |
| **ORA-01940** al `drop user` | l'utente e' connesso | chiudi la sessione (`alter system kill session`) e riprova |
| Controllo preliminare: "non riesco a stimare la dimensione degli schemi" | la query di stima non risponde | il messaggio mostra l'errore ORA- vero; non e' bloccante |
| ssh: chiave cambiata o password richiesta | il sorgente non entra sul target senza password | `ssh-keygen -R <host>` oppure `ssh-copy-id oracle@<host>` |
| "ORACLE_HOME/ORACLE_SID non impostato" | i campi sono vuoti e l'ambiente non li ha | compila i campi, oppure apri il programma da un terminale con le variabili esportate (con il doppio clic dal desktop l'ambiente e' spesso vuoto) |
| Report: "output non disponibile" | era una versione vecchia | dalla 3.2.7 i log si salvano passo per passo |
| `java: command not found` sul nodo | Java non e' installato sul server | avvia il programma dal tuo PC, oppure usa `$ORACLE_HOME/jdk/bin/java` |
| `scp: ... is not a regular file` | stai copiando una cartella | `scp -r Oracle_DataPump_Toolkit nodo:/home/oracle` (o copia lo zip) |
| Cartelle `dpkit_dump` rimaste nella home | la pulizia non e' stata fatta (o c'erano file estranei) | *Altro > Pulizia a fine lavoro*, oppure `rm -rf ~/dpkit_dump` dopo aver controllato |

Un `ORA-01843 / ORA-39083` visto in un import precedente non e' stato diagnosticato: se ricompare, controlla `NLS_LANGUAGE`, `NLS_TERRITORY`, `NLS_DATE_FORMAT` sui due database.

## Riga di comando (senza finestra)

    java -jar DataPumpToolkit.jar unisci valori_src.env valori_tgt.env config.env
    java -jar DataPumpToolkit.jar genera config.env [cartella_kit]
    java -jar DataPumpToolkit.jar confronta conta_src.txt conta_tgt.txt

## Cartelle

| Cosa | A cosa serve |
| --- | --- |
| `DataPumpToolkit.jar` | il programma (contiene anche gli script da generare e `raccogli_valori.sh`) |
| `lavoro/` | valori, `config.env`, kit generati, `dpkit.properties` (host, utenti, SID: nessuna password) |
| `script_bash/` | i tre script bash della versione 1, ancora funzionanti, con il modello del brogliaccio |
| `sorgenti/` | codice Java; `./costruisci.sh` ricrea il jar (cerca da solo il JDK: `JAVA_HOME`, `ORACLE_HOME/jdk`, `/etc/oratab`, PATH) |

Il kit sui server finisce in `~/kit_<nome>/`. Le novita' di ogni versione sono in [CHANGELOG.md](CHANGELOG.md).

## Stato delle prove

- **Provato su Oracle 19c vero**: i metodi **dump** e **network**, in entrambe le direzioni (cluster RAC con ASM verso un PDB su filesystem e viceversa); creazione automatica del db link; ruoli custom annidati, privilegi di sistema, grant su oggetti di altri schemi (viste valide dopo l'import); pulizia a mano (95); sequenza autonoma e "Esegui selezionati".
- **Provato solo con sqlplus finto**: la pulizia automatica a fine sequenza (3.6.0) e i controlli preliminari su casi simulati.
- **Non provato**: i controlli profondi 63/64/65, `ssh`/`scp` da Windows, `expdp` con piu' sorgenti RAC in parallelo.
- Con `REMAP_SCHEMA` il confronto dei conteggi riallinea i nomi degli schemi; quello profondo no e va letto a mano.

## Limiti noti

Solo modalita' per schemi (niente `tabelle`, `full`, transportable tablespaces). Con colonne `LONG` il metodo `network` fallisce (`ORA-31679`). Con target su standby non usare `DISABLE_ARCHIVE_LOGGING`. Il db link del passo 25 non supporta password con virgolette.
