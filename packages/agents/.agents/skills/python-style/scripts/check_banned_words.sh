#!/usr/bin/env bash
# Fails if the banned word "smoke" appears in source or tests.
if grep -rniE --include='*.py' --include='*.toml' --include='*.md' 'smoke' src tests 2>/dev/null; then
  echo "Found banned word 'smoke'. Rename it." >&2
  exit 1
fi
