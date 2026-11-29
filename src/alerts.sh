#!/usr/bin/env bash
# Sends Slack/Discord-compatible JSON webhook alerts when any inspected cron job
# reports a FAILED status. Supports --dry-run so alerts can be verified safely
# without requiring a live webhook endpoint.

send_failure_alerts() {
  local webhook_url="$1"
  local dry_run="${2:-false}"
  local failed_jobs=()
  local schedule cmd status exit_code last_run message

  while IFS='|' read -r schedule cmd status exit_code last_run message; do
    [[ -z "$schedule" ]] && continue
    if [[ "$status" == "FAILED" ]]; then
      failed_jobs+=("$cmd (schedule: $schedule, exit: $exit_code, last run: $last_run) - $message")
    fi
  done

  if [[ ${#failed_jobs[@]} -eq 0 ]]; then
    return 0
  fi

  local alert_text="CronTrack Alert: ${#failed_jobs[@]} job(s) failed:"
  local entry
  for entry in "${failed_jobs[@]}"; do
    alert_text="${alert_text}\n- ${entry}"
  done

  # Escape quotes so payload remains valid JSON for Slack and Discord webhooks
  local safe_text="${alert_text//\"/\\\"}"
  local payload="{\"text\": \"${safe_text}\", \"content\": \"${safe_text}\"}"

  if [[ "$dry_run" == "true" ]]; then
    printf '\n[DRY-RUN] Webhook target: %s\n[DRY-RUN] Payload: %s\n\n' "$webhook_url" "$payload" >&2
    return 0
  fi

  if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl is required to send webhook alerts." >&2
    return 1
  fi

  curl -fsS -X POST -H "Content-Type: application/json" -d "$payload" "$webhook_url" >/dev/null
}
