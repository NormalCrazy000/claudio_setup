#!/usr/bin/env bash
# Feeds fake statusLine JSON to statusline.sh and checks the output.
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
SCRIPT="$DIR/statusline.sh"
fail=0

run() { printf '%s' "$1" | TZ=UTC bash "$SCRIPT" | sed 's/\x1b\[[0-9;]*m//g'; }

check() { # name, input, expected substring(s)...
  local name=$1 input=$2 out; shift 2
  out=$(run "$input"); local rc=$?
  for exp in "$@"; do
    if [[ $exp == '!'* ]]; then
      [[ $out != *"${exp#!}"* ]] || { echo "FAIL $name: unexpected '${exp#!}' in '$out'"; fail=1; }
    else
      [[ $out == *"$exp"* ]] || { echo "FAIL $name: missing '$exp' in '$out'"; fail=1; }
    fi
  done
  [[ $rc == 0 ]] || { echo "FAIL $name: exit $rc"; fail=1; }
  echo "ok   $name -> $out"
}

NOW=$(date +%s)
SOON=$((NOW - NOW % 86400 + 86400 - 60))       # today 23:59 UTC
FRI=1765530000                                 # 2025-12-12 09:00 UTC, a Friday

FULL='{"context_window":{"total_input_tokens":182000,"context_window_size":1000000,"used_percentage":18,"remaining_percentage":82},
"rate_limits":{"five_hour":{"used_percentage":23.5,"resets_at":'$SOON'},"seven_day":{"used_percentage":41.2,"resets_at":'$FRI'}}}'
check full "$FULL" "Contesto 182k/1M 18% (82% liberi)" "Limite 5h 24% (reset 23:59)" "Limite settimana 41% (reset ven 09:00)" '!Ultima richiesta'

check no-rate-limits '{"context_window":{"total_input_tokens":50000,"context_window_size":200000,"used_percentage":25,"remaining_percentage":75}}' \
  "Contesto 50k/200k 25% (75% liberi)" '!Limite'

check null-percent '{"context_window":{"total_input_tokens":100000,"context_window_size":200000,"used_percentage":null,"remaining_percentage":null}}' \
  "Contesto 100k/200k 50% (50% liberi)"

check start-of-session '{"context_window":{"total_input_tokens":0,"context_window_size":1000000,"used_percentage":null,"remaining_percentage":null,"current_usage":null}}' \
  "Contesto 0/1M 0% (100% liberi)"

check only-seven-day '{"context_window":{"total_input_tokens":1500000,"context_window_size":2000000,"used_percentage":90,"remaining_percentage":10},"rate_limits":{"seven_day":{"used_percentage":85,"resets_at":'$FRI'}}}' \
  "Contesto 1.5M/2M 90% (10% liberi)" "Limite settimana 85%" '!Limite 5h'

check empty-stdin '' 
check invalid-json 'not json'

# transcript: per-request and per-session totals
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/s/subagents"
u() { printf '{"type":"assistant","timestamp":"%s","message":{"id":"%s","usage":{"input_tokens":%s,"cache_creation_input_tokens":0,"cache_read_input_tokens":%s,"output_tokens":%s}}}\n' "$@"; }
{
  echo '{"type":"user","timestamp":"2026-01-01T10:00:00Z","message":{"content":"first prompt"}}'
  u 2026-01-01T10:00:01Z m1 10 1000 90        # new 100, read 1000
  u 2026-01-01T10:00:01Z m1 10 1000 90        # same reply, 2nd content block: not counted again
  echo '{"type":"user","timestamp":"2026-01-01T10:00:02Z","message":{"content":[{"type":"tool_result","content":"x"}]}}'
  u 2026-01-01T10:00:03Z m2 10 2000 90        # new 100, read 2000
  echo '{"type":"user","timestamp":"2026-01-01T11:00:00Z","message":{"content":[{"type":"text","text":"second prompt"}]}}'
  echo '{"type":"user","timestamp":"2026-01-01T11:00:00Z","isMeta":true,"message":{"content":[{"type":"text","text":"skill body"}]}}'
  u 2026-01-01T11:00:01Z m3 12000 500000 0    # new 12000, read 500000
  echo 'not json at all'
} > "$T/s.jsonl"
{
  u 2026-01-01T10:00:02Z a1 0 3000000 50000   # subagent of request 1: session only
  u 2026-01-01T11:00:02Z a2 0 1000000 0       # subagent of request 2
} > "$T/s/subagents/agent-x.jsonl"
check transcript '{"context_window":{"total_input_tokens":1,"context_window_size":10,"used_percentage":10,"remaining_percentage":90},"transcript_path":"'"$T"'/s.jsonl"}' \
  "Ultima richiesta 12k nuovi (1.5M riletti)" "Sessione 62k nuovi (4.5M riletti)"

# colours: >=80 red, <50 green
out=$(printf '%s' '{"context_window":{"total_input_tokens":1,"context_window_size":10,"used_percentage":85,"remaining_percentage":15}}' | bash "$SCRIPT")
[[ $out == *$'\e[31m'* ]] || { echo "FAIL colour red"; fail=1; }
out=$(printf '%s' '{"context_window":{"total_input_tokens":1,"context_window_size":10,"used_percentage":10,"remaining_percentage":90}}' | bash "$SCRIPT")
[[ $out == *$'\e[32m'* ]] || { echo "FAIL colour green"; fail=1; }

[[ $fail == 0 ]] && echo "ALL PASSED" || { echo "SOME FAILED"; exit 1; }
