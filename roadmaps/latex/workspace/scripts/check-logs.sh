#!/bin/sh
# Print every warning, overfull box and undefined reference in the lab's logs.
# Exits with status 1 when anything is found, so CI fails on new warnings.
root=${1:-quests}
found=0
for log in $(find "$root" -path '*/build/*.log'); do
  hits=$(grep -nE 'Warning|Overfull|Underfull|undefined' "$log")
  if [ -n "$hits" ]; then
    found=1
    printf '== %s\n%s\n' "$log" "$hits"
  fi
done
exit $found
