#!/usr/bin/env bash
# Renders a color-coded ANSI/tput terminal dashboard from inspected job rows.

render_dashboard() {
  local green red yellow cyan bold reset
  if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ $(tput colors 2>/dev/null || echo 0) -ge 8 ]]; then
    green=$(tput setaf 2)
    red=$(tput setaf 1)
    yellow=$(tput setaf 3)
    cyan=$(tput setaf 6)
    bold=$(tput bold)
    reset=$(tput sgr0)
  else
    green=$'\033[0;32m'
    red=$'\033[0;31m'
    yellow=$'\033[0;33m'
    cyan=$'\033[0;36m'
    bold=$'\033[1m'
    reset=$'\033[0m'
  fi

  local total=0 healthy=0 failed=0 running=0 no_logs=0
  local rows=()
  local line

  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    rows+=("$line")
  done

  printf '\n%s=== CronTrack CLI — Cron & Background Job Monitor ===%s\n' "$bold$cyan" "$reset"
  printf 'Checked at: %s\n\n' "$(date -u +"%Y-%m-%d %H:%M:%S UTC")"

  if [[ ${#rows[@]} -eq 0 ]]; then
    printf '%sNo cron jobs found.%s Try running with --demo or --crontab <file>.\n\n' "$yellow" "$reset"
    return 0
  fi

  printf '%s%-15s %-10s %-6s %-22s %-28s %s%s\n' \
    "$bold" "SCHEDULE" "STATUS" "EXIT" "LAST RUN" "COMMAND" "MESSAGE" "$reset"
  printf '%s\n' "------------------------------------------------------------------------------------------------------------"

  local schedule cmd status exit_code last_run message color
  for line in "${rows[@]}"; do
    IFS='|' read -r schedule cmd status exit_code last_run message <<< "$line"
    total=$((total + 1))

    case "$status" in
      HEALTHY) color="$green"; healthy=$((healthy + 1)) ;;
      FAILED)  color="$red"; failed=$((failed + 1)) ;;
      RUNNING) color="$cyan"; running=$((running + 1)) ;;
      *)       color="$yellow"; no_logs=$((no_logs + 1)) ;;
    esac

    printf '%-15s %s%-10s%s %-6s %-22s %-28s %s\n' \
      "$schedule" "$color" "$status" "$reset" "$exit_code" "$last_run" "$cmd" "$message"
  done

  printf '%s\n' "------------------------------------------------------------------------------------------------------------"
  printf '%sSummary:%s %d total | %s%d healthy%s | %s%d failed%s | %s%d running%s | %s%d no logs%s\n\n' \
    "$bold" "$reset" "$total" \
    "$green" "$healthy" "$reset" \
    "$red" "$failed" "$reset" \
    "$cyan" "$running" "$reset" \
    "$yellow" "$no_logs" "$reset"
}
