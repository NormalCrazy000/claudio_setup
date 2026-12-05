# token-statusline

Claude Code status line (`statusline.sh`, bash + jq) showing context window and plan
usage (5h / 7 days). Self-contained: never depend on other folders of the repo.

- The whole point is zero token cost: never turn this into a plugin, hook or skill
  that writes into the model's context.
- The script must always exit 0 and print nothing on bad/missing input.
- Input fields: https://code.claude.com/docs/en/statusline (`context_window`, `rate_limits`).
- Run `./test.sh` after every change.
