# token-statusline

Claude Code status line that always shows how many tokens you are using and how many
you have left, **without spending any tokens**: the status line is a local script that
Claude Code runs after each event, and its output is never sent to the model.

```
ctx 182k/1M · 18% (82% liberi) │ 5h 24% · reset 14:30 │ 7g 41% · reset ven 09:00
```

| Segment | Meaning |
|---|---|
| `ctx 182k/1M · 18% (82% liberi)` | tokens in the context window / window size; % used relative to the auto-compact threshold, and what is left |
| `5h 24% · reset 14:30` | plan usage in the current 5-hour window and when it resets |
| `7g 41% · reset ven 09:00` | plan usage in the weekly window and when it resets |

Colours: green < 50%, yellow < 80%, red ≥ 80%.

The `5h` and `7g` segments appear only with a Claude.ai Pro/Max subscription, after the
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
