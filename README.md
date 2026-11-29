# CronTrack CLI

A lightweight Bash command-line monitoring utility that parses cron schedules, inspects active processes and execution logs, renders a live ANSI status dashboard, exports structured JSON reports, and dispatches webhook failure alerts.

## The Problem

Developers and students running recurring automation scripts, backups, and cron jobs often rely on scattered log files or silent email outputs to check whether background tasks succeeded. When a scheduled script fails silently or hangs, diagnosing which job broke requires manually inspecting crontab -l, running ps/grep, and hunting through multiple log paths. CronTrack CLI centralizes schedule parsing, live process checks, log inspection, and failure alerting into a single zero-friction terminal tool.

## How It Works

1. **Crontab Parser (`src/parser.sh`)**: Reads either the active user's `crontab -l` or a custom crontab file, stripping comments, blank lines, and environment variables into normalized `schedule|command` records.
2. **Process & Log Inspector (`src/inspector.sh`)**: Checks live OS processes (`ps aux`) and scans pipe-delimited execution logs (`timestamp|script|exit_code|message`) to classify every job as `HEALTHY`, `FAILED`, `RUNNING`, or `NO_LOGS`.
3. **ANSI Terminal Dashboard (`src/dashboard.sh`)**: Formats job status rows into a color-coded terminal table (`tput` / ANSI escape codes) with an overall health summary.
4. **Structured JSON Engine (`src/json_report.sh`)**: Exports machine-readable JSON health reports (`--json`), using `jq` when installed with an automatic pure-Bash fallback so it runs reliably on fresh systems.
5. **Webhook Failure Alerts (`src/alerts.sh`)**: Sends Slack/Discord-compatible JSON payloads via `curl` whenever failed jobs are detected (`--webhook <url>`), including a `--dry-run` mode for local verification.

## Tech Stack



- **System & Text Utilities**: `crontab`, `ps`, `awk`, `sed`, `grep`, `cut`, `date`, `tput`, `curl`

- **Optional Formatting**: `jq` (with built-in pure-Bash JSON fallback)

- **Automated Testing**: Python `unittest` (`tests/test_crontrack.py`)



## Quick Start (Runs in Under 2 Minutes)



```bash

git clone https://github.com/imklleroffire/crontrack-cli.git

cd crontrack-cli

bash src/crontrack.sh --demo

bash src/crontrack.sh --demo --json

bash src/crontrack.sh --demo --webhook https://example.com/webhook --dry-run

python3 -m unittest discover -s tests

```



## Roadmap



- [x] **Cron Parsing**: Parse system and file-based crontab schedules (`src/parser.sh`)

- [x] **Process & Log Inspection**: Detect running processes and parse exit codes/timestamps (`src/inspector.sh`)

- [x] **ANSI Status Dashboard**: Color-coded terminal status summary (`src/dashboard.sh`)

- [x] **JSON Report Engine**: Structured JSON output with `jq` and pure-Bash fallback (`src/json_report.sh`)

- [x] **Failure Alerts**: Webhook notifications for Slack/Discord on failed jobs (`src/alerts.sh`)

- [ ] **Remote Monitoring**: Multi-host cron inspection over SSH

- [ ] **Interactive TUI**: Keyboard-driven filtering and log drill-down view

- [ ] **Execution Trends**: Historical success-rate and runtime trend summaries



## Demo



- **Video Walkthrough**: *Link will be added here once uploaded (see Ed Submission 4.1)*
