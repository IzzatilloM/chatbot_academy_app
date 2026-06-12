"""Deterministic intent-matching runtime.

A "bot" is ``{"intents": [...], "fallback_response": "..."}``. Each intent is
``{"name", "display", "patterns": [...], "responses": [...], "required"}``.

Matching is intentionally simple and transparent (token overlap + substring),
because learners must be able to reason about *why* their bot answered the way
it did — and because the evaluator needs reproducible behaviour. Response
selection is stable (crc32 of the message) so the same input always yields the
same reply across processes and test runs.
"""
from __future__ import annotations

import re
import zlib

_WORD_RE = re.compile(r"[^\w\s']", re.UNICODE)
_SPACE_RE = re.compile(r"\s+")

# Lowercase noise words that shouldn't drive intent matching.
_STOPWORDS = {
    "men", "sen", "u", "biz", "siz", "ular", "bu", "shu", "va", "ham", "uchun",
    "qanday", "qaysi", "nima", "necha", "bormi", "bor", "yoq", "the", "a", "is",
    "to", "i", "you", "me", "my",
}


def normalize(text: str) -> str:
    text = (text or "").lower().strip()
    text = _WORD_RE.sub(" ", text)
    return _SPACE_RE.sub(" ", text).strip()


def _tokens(text: str) -> set[str]:
    return {t for t in normalize(text).split() if t and t not in _STOPWORDS}


def _token_match(a: str, b: str) -> bool:
    """Whole-token match that tolerates Uzbek suffixes (narx ~ narxi)."""
    if a == b:
        return True
    return len(a) >= 4 and len(b) >= 4 and (a.startswith(b) or b.startswith(a))


def _contains_phrase(haystack: list[str], needle: list[str]) -> bool:
    """True if ``needle`` tokens appear as a contiguous run in ``haystack``.

    Word-boundary aware, so the pattern "hi" never matches inside "nechigacha".
    """
    if not needle or len(needle) > len(haystack):
        return False
    for start in range(len(haystack) - len(needle) + 1):
        if all(_token_match(haystack[start + j], needle[j]) for j in range(len(needle))):
            return True
    return False


def score_intent(message: str, intent: dict) -> float:
    """0..1 confidence that ``message`` belongs to ``intent``."""
    msg_norm = normalize(message)
    msg_token_list = msg_norm.split()
    msg_tokens = _tokens(message)
    best = 0.0
    for pattern in intent.get("patterns", []):
        pat_norm = normalize(pattern)
        if not pat_norm:
            continue
        if pat_norm == msg_norm:
            return 1.0
        # Whole-phrase (word-boundary) containment is a strong signal.
        if _contains_phrase(msg_token_list, pat_norm.split()):
            best = max(best, 0.85)
        pat_tokens = _tokens(pattern)
        if pat_tokens:
            # Suffix-aware coverage of the pattern's keywords by the message.
            covered = sum(
                1 for pt in pat_tokens if any(_token_match(mt, pt) for mt in msg_tokens)
            )
            best = max(best, round(covered / len(pat_tokens) * 0.8, 4))
    return best


def _pick(responses: list[str], message: str) -> str:
    if not responses:
        return ""
    idx = zlib.crc32(normalize(message).encode("utf-8")) % len(responses)
    return responses[idx]


def respond(message: str, bot: dict, threshold: float = 0.5) -> dict:
    """Run one turn. Returns intent name, reply, confidence and match flag."""
    intents = bot.get("intents") or []
    ranked = sorted(
        ((score_intent(message, i), i) for i in intents),
        key=lambda pair: pair[0],
        reverse=True,
    )
    if ranked and ranked[0][0] >= threshold:
        confidence, intent = ranked[0]
        return {
            "intent": intent.get("name"),
            "display": intent.get("display", intent.get("name")),
            "reply": _pick(intent.get("responses", []), message)
            or "(javob matni kiritilmagan)",
            "confidence": round(confidence, 2),
            "matched": True,
        }
    fallback = bot.get("fallback_response") or "Kechirasiz, tushunmadim."
    return {
        "intent": None,
        "display": None,
        "reply": fallback,
        "confidence": round(ranked[0][0], 2) if ranked else 0.0,
        "matched": False,
    }
