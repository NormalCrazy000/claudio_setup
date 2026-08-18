# CLAUDE.md

<!--
ISTRUZIONI PER LA COMPILAZIONE — cancella questo blocco dal file finale.

1. Copia questo file nella root del progetto come `CLAUDE.md`.
2. Compila i placeholder `<...>`. Cancella ogni riga che resterebbe generica:
   una riga vuota o ovvia costa contesto a ogni richiesta e non cambia il comportamento.
3. Cancella le sezioni intere che non si applicano (es. "Migrazioni DB" se non c'è un DB).
4. Obiettivo: < 200 righe compilate. Oltre quella soglia, sposta il dettaglio in
   documenti separati e lascia qui solo il link.
5. Layering: un `CLAUDE.md` in una sottocartella integra questo per quel modulo;
   `CLAUDE.local.md` (in .gitignore) tiene le preferenze personali non condivise.
6. Manutenzione: rileggilo a ogni cambio di struttura del progetto.
   Un CLAUDE.md obsoleto è peggio della sua assenza.
-->

---

## 1. Progetto

- **Nome**: `<nome-progetto>`
- **Cosa fa**: `<una o due frasi, in linguaggio umano>`
- **Linguaggio / runtime**: `<linguaggio + versione esatta>`
- **Package manager / build tool**: `<tool + versione>`
- **Framework principali**: `<lista breve>`
- **Stato**: `<prototipo | produzione | legacy in migrazione>`

---

## 2. Comandi

> Non inventare comandi: usa **solo** quelli elencati qui. Se ne serve uno non presente, chiedimelo.

| Scopo | Comando |
|---|---|
| Setup / installazione dipendenze | `<comando>` |
| Build | `<comando>` |
| Avvio in locale (dev) | `<comando>` |
| Test — suite completa | `<comando>` |
| Test — singolo file | `<comando con placeholder del path>` |
| Test — singolo caso | `<comando con placeholder del nome>` |
| Lint | `<comando>` |
| Formattazione automatica | `<comando>` |
| Type check | `<comando>` |
| Migrazioni DB | `<comando>` |
| Servizi di supporto (DB, broker, ...) | `<comando>` |

**Definizione di "fatto"** — prima di considerare completo un task, esegui in quest'ordine:

1. `<formatter>`
2. `<lint>`
3. `<type check>`
4. `<test>`

Se uno step fallisce, correggi prima di proseguire. Non disabilitare regole di lint né
marcare test come skipped per far passare la pipeline.

---

## 3. Architettura

> Descrivi ciò che **non** si deduce leggendo un singolo file. Niente elenco esaustivo delle cartelle.

```
<albero delle directory principali, 1–2 livelli, una riga di commento per ciascuna>
```

- **Flusso principale**: `<es. richiesta → entrypoint → layer applicativo → persistenza>`
- **Confini tra moduli**: `<chi può dipendere da chi; dipendenze vietate>`
- **Punti di ingresso**: `<file/classi da cui partire per capire il sistema>`
- **Dove vive lo stato**: `<DB, cache, code, filesystem>`
- **Integrazioni esterne**: `<servizi terzi e in quale modulo sono incapsulati>`

### Decisioni non ovvie

- `<scelta X>` perché `<motivo>` — non "semplificare" tornando all'approccio standard.
- `<scelta Y>` è un vincolo imposto da `<sistema esterno / legacy>`.

---

## 4. Convenzioni di codice

- **Stile**: applicato da `<formatter>`. Non discutere di formattazione: esegui il comando.
- **Naming**: `<convenzioni per file, classi, funzioni, test>`
- **Gestione errori**: `<eccezioni tipizzate | Result/Either | codici di ritorno>` —
  mai catturare l'errore generico e ignorarlo.
- **Logging**: `<libreria e livelli>`; niente `print`/`console.log` nel codice finale.
- **Async / concorrenza**: `<modello adottato>`
- **Commenti**: solo per il *perché*, mai per il *cosa*. Niente commenti che descrivono
  la modifica appena fatta o che si rivolgono a me.
- **Dipendenze nuove**: chiedi conferma prima di aggiungerne una.

---

## 5. Test

- **Framework**: `<nome>`
- **Dove stanno**: `<path>`
- **Naming**: `<convenzione>`
- **Strategia**: `<es. unit sul dominio, integration sui bordi, contract verso l'esterno>`
- **Cosa mockare**: `<solo i confini I/O? DB reale via container?>`
- **Fixtures / factory**: `<dove sono e come si usano>`
- **Coverage minima**: `<valore | non applicata>`

Regole:

- Ogni bugfix parte da un test che fallisce.
- Non modificare un test per farlo passare, a meno che il test sia sbagliato:
  in quel caso spiegami perché prima di toccarlo.
- Test deterministici: niente `sleep` arbitrari, niente dipendenze dall'ordine di esecuzione.

---

## 6. Workflow Git

- **Branch di base**: `<main | develop>`
- **Naming branch**: `<es. tipo/descrizione-breve>`
- **Formato commit**: `<es. Conventional Commits>`
- **Commit e push**: solo su mia richiesta esplicita.
- **Mai committare**: segreti, file di ambiente, artefatti di build, config dell'IDE.
- **Pre-commit hooks**: `<presenti? cosa eseguono?>`

---

## 7. Ambiente e configurazione

- **Variabili d'ambiente**: definite in `<file>`, template in `<file di esempio>`.
- **Segreti**: `<dove stanno / come si ottengono>` — non stamparli, non scriverli nel
  codice, non chiedermeli in chiaro.
- **Ambienti**: `<local | staging | prod>` e cosa cambia tra loro.
- **Comandi distruttivi**: `<lista>` — mai eseguirli senza mia conferma esplicita.

---

## 8. Aree sensibili

> File e zone dove un errore costa caro. Modificale solo su richiesta esplicita.

- `<path>` — `<perché è delicato>`
- `<path>` — generato automaticamente da `<comando>`: non editare a mano.
- `<path>` — codice legacy: non rifattorizzare "di passaggio".

---

## 9. Modo di lavorare

- **Prima di modifiche non banali**: proponi un piano breve e aspetta conferma.
- **Ricerca prima della scrittura**: cerca pattern già esistenti nel repo e replicali,
  invece di introdurre uno stile nuovo.
- **Portata minima**: cambia solo ciò che serve al task. Nessun refactor opportunistico,
  nessuna riscrittura di file non toccati dal task.
- **Se sei bloccato o incerto**: fermati e chiedi. Non tirare a indovinare, non inventare API.
- **Se una mia richiesta è sbagliata o incoerente col codice**: dimmelo prima di eseguirla.
- **Verifica**: dopo ogni modifica esegui i comandi della sezione 2 e riporta l'esito
  reale, non quello presunto.
- **Risposte**: sintetiche, in `<italiano | inglese>`. Niente riepiloghi lunghi se il
  diff è già chiaro.

---

## 10. Trappole note

> Da alimentare nel tempo: ogni volta che sbagli in modo ripetibile, aggiungi una riga qui.

- `<sintomo>` → `<causa reale>` → `<cosa fare>`
- `<comando che sembra giusto ma non lo è>` → usa invece `<comando corretto>`

---

## 11. Riferimenti

- Documentazione interna: `<path o link>`
- ADR / decisioni architetturali: `<path>`
- Runbook / troubleshooting: `<path>`
- Contratti API / schemi: `<path>`
