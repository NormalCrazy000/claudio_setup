# Senior Java – pacchetto leggero per Microsoft 365 Copilot

Versione ridotta per Copilot Chat: 6 file di knowledge (~32 KB in totale) e istruzioni brevi.
Skill originali, non riscritte; cambiano solo i nomi dei file.

## Setup
1. Agente "Senior Java" -> Edit -> Configure.
2. Instructions: incolla `INSTRUCTIONS.txt` (Karpathy CLAUDE.md integrale + regole chat + router).
3. Knowledge: carica i 6 file di `knowledge/` (se rifiuta i .md, rinominali in .txt: il contenuto è testo semplice).
4. Starter prompts: da `STARTER_PROMPTS.txt`.

## File
| File | Origine |
|---|---|
| grilling | mattpocock/skills productivity/grilling |
| tdd | mattpocock/skills engineering/tdd + tests.md + mocking.md |
| systematic-debugging | obra/superpowers skills/systematic-debugging (solo SKILL.md) |
| verification-before-completion | obra/superpowers skills/verification-before-completion |
| review-personas | addyosmani/agent-skills agents/code-reviewer + security-auditor |
| handoff | mattpocock/skills productivity/handoff |
| (nelle istruzioni) | forrestchang/andrej-karpathy-skills CLAUDE.md |

Commit: superpowers 22f0b46, agent-skills 57d90c8, pocock 72188b2, karpathy 2c60614. Licenze MIT in licenses/.
