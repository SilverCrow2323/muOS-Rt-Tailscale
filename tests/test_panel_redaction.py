import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "app" / "RtTailscale" / "panel"))

from redaction import redact_config, redact_sensitive_text


class DiagnosticRedactionTests(unittest.TestCase):
    def test_redacts_tailscale_auth_keys_and_flag_values(self):
        value = "tailscale up --auth-key=tskey-auth-123456 --token abcdef"
        redacted = redact_sensitive_text(value)
        self.assertNotIn("tskey-auth-123456", redacted)
        self.assertNotIn("--token abcdef", redacted)
        self.assertEqual(redacted.count("[REDACTED]"), 2)

    def test_redacts_sensitive_url_query_values(self):
        value = "https://control.example/api?token=abc123&mode=read"
        redacted = redact_sensitive_text(value)
        self.assertNotIn("abc123", redacted)
        self.assertIn("mode=read", redacted)
        self.assertIn("token=[REDACTED]", redacted)

    def test_config_redaction_is_non_mutating_and_preserves_safe_values(self):
        original = {
            "TS_EXTRA": "--auth-key tskey-auth-abc",
            "LOGIN_SERVER": "https://login.example?secret=hidden",
            "PANEL": "1",
        }
        sanitized = redact_config(original)
        self.assertEqual(original["TS_EXTRA"], "--auth-key tskey-auth-abc")
        self.assertIn("[REDACTED]", sanitized["TS_EXTRA"])
        self.assertIn("[REDACTED]", sanitized["LOGIN_SERVER"])
        self.assertEqual(sanitized["PANEL"], "1")


if __name__ == "__main__":
    unittest.main()
