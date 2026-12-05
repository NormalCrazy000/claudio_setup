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
check full "$FULL" "ctx 182k/1M" "18% (82% liberi)" "5h 24%" "reset 23:59" "7g 41%" "reset ven 09:00"

check no-rate-limits '{"context_window":{"total_input_tokens":50000,"context_window_size":200000,"used_percentage":25,"remaining_percentage":75}}' \
  "ctx 50k/200k" "25% (75% liberi)" '!5h' '!7g'

check null-percent '{"context_window":{"total_input_tokens":100000,"context_window_size":200000,"used_percentage":null,"remaining_percentage":null}}' \
  "ctx 100k/200k" "50% (50% liberi)"

check start-of-session '{"context_window":{"total_input_tokens":0,"context_window_size":1000000,"used_percentage":null,"remaining_percentage":null,"current_usage":null}}' \
  "ctx 0/1M" "0% (100% liberi)"

check only-seven-day '{"context_window":{"total_input_tokens":1500000,"context_window_size":2000000,"used_percentage":90,"remaining_percentage":10},"rate_limits":{"seven_day":{"used_percentage":85,"resets_at":'$FRI'}}}' \
  "ctx 1.5M/2M" "90% (10% liberi)" "7g 85%" '!5h'

check empty-stdin '' 
check invalid-json 'not json'

# colours: >=80 red, <50 green
out=$(printf '%s' '{"context_window":{"total_input_tokens":1,"context_window_size":10,"used_percentage":85,"remaining_percentage":15}}' | bash "$SCRIPT")
[[ $out == *$'\e[31m'* ]] || { echo "FAIL colour red"; fail=1; }
out=$(printf '%s' '{"context_window":{"total_input_tokens":1,"context_window_size":10,"used_percentage":10,"remaining_percentage":90}}' | bash "$SCRIPT")
[[ $out == *$'\e[32m'* ]] || { echo "FAIL colour green"; fail=1; }

[[ $fail == 0 ]] && echo "ALL PASSED" || { echo "SOME FAILED"; exit 1; }
