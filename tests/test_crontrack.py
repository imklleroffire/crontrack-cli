import json
import subprocess
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
CLI_PATH = REPO_ROOT / "src" / "crontrack.sh"


class TestCronTrackCLI(unittest.TestCase):
    def test_demo_dashboard_runs_cleanly(self):
        result = subprocess.run(
            ["bash", str(CLI_PATH), "--demo"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        self.assertIn("backup-db.sh", result.stdout)
        self.assertIn("HEALTHY", result.stdout)
        self.assertIn("FAILED", result.stdout)
        self.assertIn("NO_LOGS", result.stdout)

    def test_demo_json_report_is_valid_json(self):
        result = subprocess.run(
            ["bash", str(CLI_PATH), "--demo", "--json"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        payload = json.loads(result.stdout)
        self.assertEqual(payload["summary"]["total"], 4)
        self.assertEqual(payload["summary"]["healthy"], 2)
        self.assertEqual(payload["summary"]["failed"], 1)
        self.assertEqual(payload["summary"]["no_logs"], 1)
        self.assertEqual(len(payload["jobs"]), 4)

    def test_webhook_dry_run_alerts_on_failed_jobs(self):
        result = subprocess.run(
            [
                "bash",
                str(CLI_PATH),
                "--demo",
                "--webhook",
                "https://example.com/webhook",
                "--dry-run",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, msg=result.stderr)
        self.assertIn("[DRY-RUN] Webhook target: https://example.com/webhook", result.stderr)
        self.assertIn("cleanup-tmp.sh", result.stderr)

    def test_missing_crontab_exits_with_error(self):
        result = subprocess.run(
            ["bash", str(CLI_PATH), "--crontab", "examples/does-not-exist.crontab"],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("crontab file not found", result.stderr)


if __name__ == "__main__":
    unittest.main()
