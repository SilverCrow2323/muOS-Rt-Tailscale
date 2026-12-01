"""Redact credentials from configuration values before diagnostic exposure."""

import re

_KEY_VALUE_PATTERNS = (
    re.compile(
        r"(?i)(--?(?:auth[-_]?key|access[-_]?token|token|password|secret|api[-_]?key)(?:=|\s+))([^\s,]+)"
    ),
    re.compile(r"(?i)([?&](?:authkey|auth_key|token|password|secret|api_key)=)([^&\s]+)"),
)
_TAILSCALE_KEY = re.compile(r"(?i)\btskey-[A-Za-z0-9_-]+\b")


def redact_sensitive_text(value):
    text = str(value)
    for pattern in _KEY_VALUE_PATTERNS:
        text = pattern.sub(lambda match: match.group(1) + "[REDACTED]", text)
    return _TAILSCALE_KEY.sub("[REDACTED]", text)


def redact_config(config):
    """Return a copy suitable for diagnostics without changing live settings."""
    sanitized = dict(config)
    for key, value in sanitized.items():
        if isinstance(value, str):
            sanitized[key] = redact_sensitive_text(value)
    return sanitized
