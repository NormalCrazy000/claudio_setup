#!/usr/bin/env bash
# Claude Code status line: context window and plan usage (5h / 7 days).
# Runs locally on each status update; its output never reaches the model: 0 tokens.
# Reads the statusLine JSON on stdin, prints one line, always exits 0.

input=$(cat)

# One jq call: all values, \x1f-separated (a non-whitespace IFS keeps empty fields). Missing fields become empty strings.
IFS=$'\x1f' read -r ctx_used ctx_size ctx_pct h5_pct h5_reset d7_pct d7_reset < <(
  jq -r '
    def tok: if . >= 1000000 then ((. / 100000 | round) / 10 | tostring) + "M"
             elif . >= 1000 then ((. / 1000 | round) | tostring) + "k"
             else tostring end;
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
        (.rate_limits.seven_day.resets_at // "" | tostring) ]
    | join("\u001f")
  ' <<<"$input" 2>/dev/null
) || exit 0
[[ -n $ctx_size ]] || exit 0

colour() { # pct -> ANSI colour code
  if (( $1 >= 80 )); then printf '31'; elif (( $1 >= 50 )); then printf '33'; else printf '32'; fi
}

when() { # epoch -> "14:30" today, "ven 09:00" otherwise
  local days=(lun mar mer gio ven sab dom) d t
  read -r d t < <(date -d "@$1" '+%F %H:%M' 2>/dev/null) || return
  if [[ $d == "$(date +%F)" ]]; then printf '%s' "$t"
  else printf '%s %s' "${days[$(date -d "@$1" +%u) - 1]}" "$t"; fi
}

seg() { # label pct reset
  local s=$'\e['"$(colour "$2")m$1 $2%"$'\e[0m'
  [[ -n $3 ]] && s+=" · reset $(when "$3")"
  printf '%s' "$s"
}

ctx_pct=${ctx_pct:-0}
line=$'\e['"$(colour "$ctx_pct")mctx $ctx_used/$ctx_size · $ctx_pct% ($((100 - ctx_pct))% liberi)"$'\e[0m'
[[ -n $h5_pct ]] && line+=" │ $(seg 5h "$h5_pct" "$h5_reset")"
[[ -n $d7_pct ]] && line+=" │ $(seg 7g "$d7_pct" "$d7_reset")"
printf '%s\n' "$line"
exit 0
