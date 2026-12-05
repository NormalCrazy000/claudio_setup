# token-statusline

Claude Code status line that always shows how many tokens you are using and how many
you have left, **without spending any tokens**: the status line is a local script that
Claude Code runs after each event, and its output is never sent to the model.

```
Contesto 182k/1M 18% (82% liberi) │ Ultima richiesta 1.9M │ Sessione 12.4M │ Limite 5h 24% (reset 14:30) │ Limite settimana 41% (reset ven 09:00)
```

| Segment | Meaning |
|---|---|
| `Contesto 182k/1M 18% (82% liberi)` | tokens in the context window / window size; % used relative to the auto-compact threshold, and what is left. Only this conversation; `/clear` resets it |
| `Ultima richiesta 1.9M` | tokens processed for your last prompt: every API call it made (each tool use is a new call that re-reads the context) and its subagents, counting input, cache writes, cache reads and output. Grows while the request runs |
| `Sessione 12.4M` | the same count since the start of the session |
| `Limite 5h 24% (reset 14:30)` | plan usage in the current 5-hour window and when it resets. Whole account |
| `Limite settimana 41% (reset ven 09:00)` | plan usage in the weekly window and when it resets. Whole account |

`Ultima richiesta` and `Sessione` are read from the session transcript that Claude Code
already writes on disk (`transcript_path`, plus its `subagents/` folder). Cache reads
are billed and counted against limits at a much lower rate than fresh input, so these
totals are the volume of tokens processed, not a cost.

Colours (Contesto and limits): green < 50%, yellow < 80%, red ≥ 80%.

The `Limite` segments appear only with a Claude.ai Pro/Max subscription, after the
first reply of the session (Claude Code does not send them otherwise). Missing data
is simply not shown.

## Requirements

`bash`, `jq`, GNU `date` (Linux).

## Install

Add to `~/.claude/settings.json` (absolute path to this folder's script):

```json
"statusLine": {
  "type": "command",
  "command": "/absolute/path/to/token-statusline/statusline.sh"
}
```

No `refreshInterval` on purpose: the line updates on events (new message, `/compact`,
limit reset), so the script does not run when nothing changes.

## Test

```
./test.sh
```
