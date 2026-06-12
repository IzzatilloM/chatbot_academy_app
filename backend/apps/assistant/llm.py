"""Thin, dependency-free Claude API client.

The tutor and evaluator both work fully *without* an API key (deterministic
engines). When ``ANTHROPIC_API_KEY`` is configured this module adds a natural
-language layer on top. We call the Messages API with the standard library so
the project needs no extra pip dependency, and every failure degrades to
``None`` so the caller falls back cleanly.
"""
from __future__ import annotations

import json
import logging
import urllib.error
import urllib.request

from django.conf import settings

logger = logging.getLogger(__name__)

_API_URL = "https://api.anthropic.com/v1/messages"
_ANTHROPIC_VERSION = "2023-06-01"


def is_enabled() -> bool:
    return bool(getattr(settings, "ANTHROPIC_API_KEY", ""))


def complete(
    system: str,
    messages: list[dict],
    *,
    max_tokens: int = 700,
    temperature: float = 0.4,
) -> str | None:
    """Return the assistant's text, or ``None`` if the LLM is unavailable.

    ``messages`` is a list of ``{"role": "user"|"assistant", "content": str}``.
    """
    api_key = getattr(settings, "ANTHROPIC_API_KEY", "")
    if not api_key:
        return None

    payload = {
        "model": getattr(settings, "ASSISTANT_LLM_MODEL", "claude-haiku-4-5-20251001"),
        "max_tokens": max_tokens,
        "temperature": temperature,
        "system": system,
        "messages": messages,
    }
    request = urllib.request.Request(
        _API_URL,
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "content-type": "application/json",
            "x-api-key": api_key,
            "anthropic-version": _ANTHROPIC_VERSION,
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            body = json.loads(response.read().decode("utf-8"))
        parts = [b.get("text", "") for b in body.get("content", []) if b.get("type") == "text"]
        text = "".join(parts).strip()
        return text or None
    except (urllib.error.URLError, TimeoutError, ValueError, KeyError) as exc:
        logger.warning("Claude API call failed, falling back: %s", exc)
        return None
