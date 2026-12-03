#!/usr/bin/env bash
# Git commit-msg hook: summary line, blank line, then bullet details.
mapfile -t lines < <(grep -v '^#' "$1")
summary="${lines[0]}"

if [[ -z "$summary" ]]; then
  echo "commit-msg: summary line is empty" >&2; exit 1
fi
if (( ${#summary} > 72 )); then
  echo "commit-msg: summary is longer than 72 characters" >&2; exit 1
fi
if (( ${#lines[@]} < 3 )); then
  echo "commit-msg: add a blank line and at least one '- ' bullet" >&2; exit 1
fi
if [[ -n "${lines[1]}" ]]; then
  echo "commit-msg: second line must be blank" >&2; exit 1
fi
for line in "${lines[@]:2}"; do
  [[ -z "$line" || "$line" == "- "* || "$line" == "  "* ]] && continue
  echo "commit-msg: detail lines must start with '- '" >&2; exit 1
done
