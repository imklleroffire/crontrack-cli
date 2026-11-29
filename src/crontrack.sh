#!/usr/bin/env bash
# Main entrypoint for CronTrack CLI.
# Coordinates crontab parsing, process/log inspection, dashboard/JSON output,
# and optional webhook failure alerts.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

source "$SCRIPT_DIR/parser.sh"
source "$SCRIPT_DIR/inspector.sh"
source "$SCRIPT_DIR/json_report.sh"
source "$SCRIPT_DIR/dashboard.sh"
source "$SCRIPT_DIR/alerts.sh"

usage() {
  cat << 'USAGE'
Usage: crontrack.sh [OPTIONS]

Monitor configured cron jobs, active processes, and execution logs.

Options:
  --demo              Run using built-in sample crontab and log fixtures
  --crontab <file>    Path to a custom crontab file (defaults to system crontab)
  --log <file>        Path to execution log file (pipe-delimited)
  --json              Output structured JSON instead of the ANSI dashboard
  --webhook <url>     Send a Slack/Discord webhook alert if any job failed
  --dry-run           Print the webhook payload instead of sending an HTTP request
  -h, --help          Show this help message and exit
USAGE
}

CRONTAB_FILE=""
LOG_FILE=""
OUTPUT_JSON=false
WEBHOOK_URL=""
DRY_RUN=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    --demo)
      CRONTAB_FILE="$REPO_ROOT/examples/sample.crontab"
      LOG_FILE="$REPO_ROOT/examples/sample.log"
      shift
      ;;
    --crontab)
      [[ $# -lt 2 ]] && { echo "Error: --crontab requires a file path" >&2; exit 1; }
      CRONTAB_FILE="$2"
      shift 2
      ;;
    --log)
      [[ $# -lt 2 ]] && { echo "Error: --log requires a file path" >&2; exit 1; }
      LOG_FILE="$2"
      shift 2
      ;;
    --json)
      OUTPUT_JSON=true
      shift
      ;;
    --webhook)
      [[ $# -lt 2 ]] && { echo "Error: --webhook requires a URL" >&2; exit 1; }
      WEBHOOK_URL="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option '$1'" >&2
      usage >&2
      exit 1
      ;;
  esac
done

inspected_data=$(parse_crontab "$CRONTAB_FILE" | inspect_jobs "$LOG_FILE")

if [[ "$OUTPUT_JSON" == true ]]; then
  printf '%s\n' "$inspected_data" | generate_json_report
else
  printf '%s\n' "$inspected_data" | render_dashboard
fi

if [[ -n "$WEBHOOK_URL" ]]; then
  printf '%s\n' "$inspected_data" | send_failure_alerts "$WEBHOOK_URL" "$DRY_RUN"
fi
