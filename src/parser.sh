#!/usr/bin/env bash
# Parses crontab entries into "schedule|command" lines.
# Skips comments and blank lines so downstream tools only see runnable jobs.

parse_crontab() {
  local crontab_file="${1:-}"
  local raw_lines=""

  if [[ -n "$crontab_file" ]]; then
    if [[ ! -f "$crontab_file" ]]; then
      echo "Error: crontab file not found: $crontab_file" >&2
      return 1
    fi
    raw_lines=$(cat "$crontab_file")
  else
    # Fall back gracefully if the user has no active system crontab yet
    raw_lines=$(crontab -l 2>/dev/null || true)
  fi

  if [[ -z "$raw_lines" ]]; then
    return 0
  fi

  # Strip blank lines, comments, and environment assignments (e.g., PATH=...)
  printf '%s\n' "$raw_lines" | grep -Ev '^\s*(#|$|[A-Za-z_][A-Za-z0-9_]*=)' | awk '{
    sched = $1 " " $2 " " $3 " " $4 " " $5
    cmd = ""
    for (i = 6; i <= NF; i++) {
      cmd = (cmd == "" ? $i : cmd " " $i)
    }
    if (cmd != "") {
      print sched "|" cmd
    }
  }'
}
