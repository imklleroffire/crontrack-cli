#!/usr/bin/env bash
# Inspects active OS processes and execution logs for each parsed cron job.
# Outputs lines formatted as: schedule|command|status|exit_code|last_run|message

inspect_jobs() {
  local log_file="${1:-}"
  local line schedule cmd job_name status exit_code last_run message log_match

  while IFS='|' read -r schedule cmd; do
    [[ -z "$schedule" ]] && continue

    # Extract script basename so log matching works regardless of full path
    job_name=$(basename "$(printf '%s' "$cmd" | awk '{print $1}')")
    status="NO_LOGS"
    exit_code="-"
    last_run="Never"
    message="No execution history found"

    # Look up the most recent log entry for this job
    if [[ -n "$log_file" && -f "$log_file" ]]; then
      log_match=$(grep -F "|${job_name}|" "$log_file" | tail -n 1 || true)
      if [[ -n "$log_match" ]]; then
        last_run=$(printf '%s' "$log_match" | cut -d'|' -f1)
        exit_code=$(printf '%s' "$log_match" | cut -d'|' -f3)
        message=$(printf '%s' "$log_match" | cut -d'|' -f4-)
        if [[ "$exit_code" == "0" ]]; then
          status="HEALTHY"
        else
          status="FAILED"
        fi
      fi
    fi

    # Override status if the process is actively running right now
    if ps aux 2>/dev/null | grep -F "$job_name" | grep -v "grep" >/dev/null 2>&1; then
      status="RUNNING"
    fi

    printf '%s|%s|%s|%s|%s|%s\n' "$schedule" "$cmd" "$status" "$exit_code" "$last_run" "$message"
  done
}
