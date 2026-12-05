#!/usr/bin/env bash
# Claude Code status line: context window, tokens of the last request and of the
# session, plan usage (5h / 7 days).
# Runs locally on each status update; its output never reaches the model: 0 tokens.
# Reads the statusLine JSON on stdin, prints one line, always exits 0.

input=$(cat)

# Token count -> "950", "182k", "1.4M".
TOK='def tok: if . >= 1000000 then ((. / 100000 | round) / 10 | tostring) + "M"
              elif . >= 1000 then ((. / 1000 | round) | tostring) + "k"
              else tostring end;'

# One jq call: all values, \x1f-separated (a non-whitespace IFS keeps empty fields).
# Missing fields become empty strings.
IFS=$'\x1f' read -r ctx_used ctx_size ctx_pct h5_pct h5_reset d7_pct d7_reset transcript < <(
  jq -r "$TOK"'
    def pct: if . == null then "" else (. + 0.5 | floor | tostring) end;
    (.context_window // {}) as $c
    | ($c.total_input_tokens // 0) as $u
    | ($c.context_window_size // 0) as $s
    | [ ($u | tok),
        (if $s > 0 then ($s | tok) else "" end),
        ($c.used_percentage // (if $s > 0 then $u * 100 / $s else null end) | pct),
        (.rate_limits.five_hour.used_percentage | pct),
        (.rate_limits.five_hour.resets_at // "" | tostring),
        (.rate_limits.seven_day.used_percentage | pct),
        (.rate_limits.seven_day.resets_at // "" | tostring),
        (.transcript_path // "") ]
    | join("\u001f")
  ' <<<"$input" 2>/dev/null
) || exit 0
[[ -n $ctx_size ]] || exit 0

# Tokens of every API call, split into new (input + cache writes + output) and
# re-read from cache (cache reads: the context sent again at each call, ~1/10 the
# cost), read line by line (a half-written last line is skipped) from the session transcript
# and its subagents' transcripts. Each API reply is logged once per content block, so
# calls are counted once by message id.
# "req" restarts at each prompt typed by the user (not tool results, not meta).
req='' req_read='' ses='' ses_read=''
if [[ -f $transcript ]]; then
  files=("$transcript")
  for f in "${transcript%.jsonl}"/subagents/*.jsonl; do [[ -f $f ]] && files+=("$f"); done
  read -r req req_read ses ses_read < <(jq -rRn "$TOK"'
    reduce (inputs | fromjson? | objects) as $e ({seen: {}, ses: 0, ses_read: 0, req: 0, req_read: 0, ts: ""};
      if $e.type == "user" and ($e.isMeta | not) and ($e.isSidechain | not)
         and (input_filename | test("/subagents/") | not)
         and ($e.message.content | if type == "string" then true
              else (map(.type) | index("tool_result") | not) end)
      then .req = 0 | .req_read = 0 | .ts = ($e.timestamp // "")
      elif $e.type == "assistant" and $e.message.usage != null
           and (.seen[$e.message.id // ""] | not)
      then ($e.message.usage | (.input_tokens // 0) + (.cache_creation_input_tokens // 0)
            + (.output_tokens // 0)) as $n
         | ($e.message.usage.cache_read_input_tokens // 0) as $r
         | .seen[$e.message.id // ""] = true
         | .ses += $n | .ses_read += $r
         | if ($e.timestamp // "") >= .ts then .req += $n | .req_read += $r else . end
      else . end)
    | "\(.req | tok) \(.req_read | tok) \(.ses | tok) \(.ses_read | tok)"
  ' -- "${files[@]}" 2>/dev/null)
fi

colour() { # pct -> ANSI colour code
  if (( $1 >= 80 )); then printf '31'; elif (( $1 >= 50 )); then printf '33'; else printf '32'; fi
}

when() { # epoch -> "14:30" today, "ven 09:00" otherwise
  local days=(lun mar mer gio ven sab dom) d t
  read -r d t < <(date -d "@$1" '+%F %H:%M' 2>/dev/null) || return
  if [[ $d == "$(date +%F)" ]]; then printf '%s' "$t"
  else printf '%s %s' "${days[$(date -d "@$1" +%u) - 1]}" "$t"; fi
}

limit() { # label pct reset
  local s=$'\e['"$(colour "$2")m$1 $2%"$'\e[0m'
  [[ -n $3 ]] && s+=" (reset $(when "$3"))"
  printf '%s' "$s"
}

ctx_pct=${ctx_pct:-0}
line=$'\e['"$(colour "$ctx_pct")mContesto $ctx_used/$ctx_size $ctx_pct% ($((100 - ctx_pct))% liberi)"$'\e[0m'
[[ -n $req ]] && line+=" │ Ultima richiesta $req nuovi ($req_read riletti) │ Sessione $ses nuovi ($ses_read riletti)"
[[ -n $h5_pct ]] && line+=" │ $(limit 'Limite 5h' "$h5_pct" "$h5_reset")"
[[ -n $d7_pct ]] && line+=" │ $(limit 'Limite settimana' "$d7_pct" "$d7_reset")"
printf '%s\n' "$line"
exit 0
