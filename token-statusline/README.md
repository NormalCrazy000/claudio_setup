# token-statusline

> **Claude Code only, for now.** Pi, Codex and Copilot are not supported: Codex and
> Copilot CLI have no custom status line, and Pi would need its own extension.
> See [Other agents](#other-agents).

Claude Code status line that always shows how many tokens you are using and how many
you have left, **without spending any tokens**: the status line is a local script that
Claude Code runs after each event, and its output is never sent to the model.

```
Contesto 182k/1M 18% (82% liberi) │ Ultima richiesta 32k nuovi (829k riletti) │ Sessione 143k nuovi (3.7M riletti) │ Limite 5h 24% (reset 14:30) │ Limite settimana 41% (reset ven 09:00)
```

| Segment | Meaning |
|---|---|
| `Contesto 182k/1M 18% (82% liberi)` | tokens in the context window / window size; % used relative to the auto-compact threshold, and what is left. Only this conversation; `/clear` resets it |
| `Ultima richiesta 32k nuovi (829k riletti)` | tokens of your last prompt, over every API call it made and its subagents. **nuovi**: input + cache writes + output, the work actually done. **riletti**: cache reads, the context sent again at each call (each tool use is a new call), ~1/10 the cost. Grows while the request runs |
| `Sessione 143k nuovi (3.7M riletti)` | the same counts since the start of the session |
| `Limite 5h 24% (reset 14:30)` | plan usage in the current 5-hour window and when it resets. Whole account |
| `Limite settimana 41% (reset ven 09:00)` | plan usage in the weekly window and when it resets. Whole account |

`Ultima richiesta` and `Sessione` are read from the session transcript that Claude Code
already writes on disk (`transcript_path`, plus its `subagents/` folder).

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

## Other agents

Not supported yet. What was found in their docs (December 2026):

| Agent | Custom status line | Notes |
|---|---|---|
| Pi | yes, through a TypeScript extension (`ctx.ui.setStatus`) | would need its own extension; session usage is logged, plan limits are not exposed |
| Codex CLI | no, only built-in items (`tui.status_line`) | no custom command |
| Copilot CLI | no | hooks get no token data; only its own `/context` |
