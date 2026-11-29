#!/usr/bin/env bash
# Converts inspected job lines ("schedule|command|status|exit_code|last_run|message")
# into a structured JSON report. Uses jq when available, with a pure-Bash fallback
# so fresh environments without jq still get valid JSON output.

escape_json() {
  local str="$1"
  str="${str//\\/\\\\}"
  str="${str//\"/\\\"}"
  str="${str//$'\n'/\\n}"
  str="${str//$'\r'/}"
  str="${str//$'\t'/\\t}"
  printf '%s' "$str"
}

generate_json_report() {
  local generated_at
  generated_at=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

  local total=0 healthy=0 failed=0 running=0 no_logs=0
  local items=""
  local schedule cmd status exit_code last_run message item

  while IFS='|' read -r schedule cmd status exit_code last_run message; do
    [[ -z "$schedule" ]] && continue
    total=$((total + 1))

    case "$status" in
      HEALTHY) healthy=$((healthy + 1)) ;;
      FAILED)  failed=$((failed + 1)) ;;
      RUNNING) running=$((running + 1)) ;;
      *)       no_logs=$((no_logs + 1)) ;;
    esac

    item=$(printf '    {"schedule": "%s", "command": "%s", "status": "%s", "exit_code": "%s", "last_run": "%s", "message": "%s"}' \
      "$(escape_json "$schedule")" \
      "$(escape_json "$cmd")" \
      "$(escape_json "$status")" \
      "$(escape_json "$exit_code")" \
      "$(escape_json "$last_run")" \
      "$(escape_json "$message")")

    if [[ -z "$items" ]]; then
      items="$item"
    else
      items="${items},"$'\n'"${item}"
    fi
  done

  local raw_json
  raw_json=$(printf '{\n  "generated_at": "%s",\n  "summary": {\n    "total": %d,\n    "healthy": %d,\n    "failed": %d,\n    "running": %d,\n    "no_logs": %d\n  },\n  "jobs": [\n%s\n  ]\n}\n' \
    "$generated_at" "$total" "$healthy" "$failed" "$running" "$no_logs" "$items")

  if command -v jq >/dev/null 2>&1; then
    printf '%s\n' "$raw_json" | jq .
  else
    printf '%s\n' "$raw_json"
  fi
}
