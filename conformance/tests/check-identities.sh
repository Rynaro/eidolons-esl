#!/usr/bin/env bash
# Both directions of every alias must preserve C4 and advisory C8.
set -eu
cd "$(dirname "$0")/.."
root="$(mktemp -d)"
trap 'rm -rf "$root"' EXIT
for pair in atlas:locke idg:orran forge:ignis vigil:nashu; do
  for maker in "${pair%:*}" "${pair#*:}"; do
    checker="${pair#*:}"
    if [ "$maker" = "$checker" ]; then checker="${pair%:*}"; fi
    for case_name in manifest envelope advisory; do
      jq --arg m "$maker" --arg c "$checker" --arg k "$case_name" \
        '.maker=$m | if $k=="manifest" then .checker=$c else . end' \
        tests/fresh-context-attested/change.json > "$root/change.json"
      jq --arg c "$checker" --arg k "$case_name" \
        'if $k=="envelope" then .from.eidolon=$c elif $k=="advisory" then .ise.verification.checker=$c else . end' \
        tests/fresh-context-attested/verify.envelope.json > "$root/verify.envelope.json"
      ec=0
      bash esl-conformance.sh "$root" --mode block --json > "$root/results.json" 2>/dev/null || ec=$?
      if [ "$case_name" = advisory ]; then
        [ "$ec" = 0 ]
        jq -e '.results[] | select(.id=="C8" and .status=="fail" and .level=="SHOULD")' "$root/results.json" >/dev/null
      else
        [ "$ec" = 3 ]
        jq -e '.results[] | select(.id=="C4" and .status=="fail")' "$root/results.json" >/dev/null
      fi
    done
  done
done
