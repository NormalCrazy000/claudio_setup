# claudio_setup

Template riutilizzabile di `CLAUDE.md`: architettura fissa, cambiano solo i comandi
e i dettagli specifici del progetto.

## Uso

```bash
curl -o CLAUDE.md https://raw.githubusercontent.com/NormalCrazy000/claudio_setup/main/CLAUDE.template.md
```

Poi apri `CLAUDE.md`, compila i placeholder `<...>` e cancella il blocco di istruzioni
iniziale.

## Principi del template

- **Solo ciò che non si deduce dal codice.** Se una riga descrive qualcosa che si legge
  aprendo un file, va tolta.
- **Corto.** Il file entra nel contesto a ogni richiesta: sotto le ~200 righe compilate.
- **Verificabile.** Ogni comando elencato deve funzionare davvero; comandi sbagliati
  sono peggio di comandi assenti.
- **Vivo.** La sezione "Trappole note" si alimenta nel tempo, ogni volta che il modello
  sbaglia in modo ripetibile.

## Struttura

| # | Sezione | Cosa contiene |
|---|---|---|
| 1 | Progetto | Identità, stack, stato |
| 2 | Comandi | Tabella comandi + definizione di "fatto" |
| 3 | Architettura | Flussi, confini, decisioni non ovvie |
| 4 | Convenzioni di codice | Stile, errori, logging, commenti |
| 5 | Test | Framework, strategia, regole |
| 6 | Workflow Git | Branch, commit, cosa non committare |
| 7 | Ambiente | Env, segreti, comandi distruttivi |
| 8 | Aree sensibili | File da non toccare a cuor leggero |
| 9 | Modo di lavorare | Pianificazione, portata, verifica |
| 10 | Trappole note | Errori ricorrenti e correzione |
| 11 | Riferimenti | Link a doc, ADR, runbook |

## Layering

- `CLAUDE.md` nella root → vale per tutto il repo.
- `CLAUDE.md` in una sottocartella → integra quello di root per quel modulo.
- `CLAUDE.local.md` (in `.gitignore`) → preferenze personali non condivise col team.
