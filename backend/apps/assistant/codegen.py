"""No-code → code bridge: turn a bot (intents) into runnable Python.

The learner builds intents visually; this prints the *same* logic as a real,
self-contained Python script they can read, run and extend. The generated
matcher mirrors ``bot_runtime`` so behaviour is identical in app and in code.
"""
from __future__ import annotations

import json


def _py(value) -> str:
    return json.dumps(value, ensure_ascii=False, indent=8)


def to_python(bot: dict, name: str = "Mening botim") -> str:
    intents = bot.get("intents") or []
    fallback = bot.get("fallback_response") or "Kechirasiz, tushunmadim."

    intents_src = "INTENTS = [\n"
    for intent in intents:
        intents_src += "    {\n"
        intents_src += f"        \"name\": {json.dumps(intent.get('name',''), ensure_ascii=False)},\n"
        intents_src += f"        \"patterns\": {_py(intent.get('patterns', []))},\n"
        intents_src += f"        \"responses\": {_py(intent.get('responses', []))},\n"
        intents_src += "    },\n"
    intents_src += "]"

    return f'''"""{name} — Chatbot Academy "no-code -> kod" eksporti.

Bu skript ilovadagi botingiz bilan AYNAN bir xil ishlaydi.
Ishga tushirish:  python bot.py
"""
import re
import zlib

{intents_src}

FALLBACK = {json.dumps(fallback, ensure_ascii=False)}


def normalize(text):
    text = (text or "").lower().strip()
    text = re.sub(r"[^\\w\\s']", " ", text)
    return re.sub(r"\\s+", " ", text).strip()


def token_match(a, b):
    if a == b:
        return True
    return len(a) >= 4 and len(b) >= 4 and (a.startswith(b) or b.startswith(a))


def contains_phrase(haystack, needle):
    if not needle or len(needle) > len(haystack):
        return False
    for start in range(len(haystack) - len(needle) + 1):
        if all(token_match(haystack[start + j], needle[j]) for j in range(len(needle))):
            return True
    return False


def score(message, intent):
    msg_tokens = normalize(message).split()
    best = 0.0
    for pattern in intent["patterns"]:
        pat_tokens = normalize(pattern).split()
        if not pat_tokens:
            continue
        if pat_tokens == msg_tokens:
            return 1.0
        if contains_phrase(msg_tokens, pat_tokens):
            best = max(best, 0.85)
        covered = sum(1 for pt in pat_tokens
                      if any(token_match(mt, pt) for mt in msg_tokens))
        best = max(best, covered / len(pat_tokens) * 0.8)
    return best


def reply(message):
    ranked = sorted(((score(message, i), i) for i in INTENTS),
                    key=lambda p: p[0], reverse=True)
    if ranked and ranked[0][0] >= 0.5:
        responses = ranked[0][1]["responses"]
        idx = zlib.crc32(normalize(message).encode()) % len(responses)
        return responses[idx]
    return FALLBACK


if __name__ == "__main__":
    print("{name} ishga tushdi. Chiqish uchun: chiqish")
    while True:
        text = input("Siz: ")
        if text.strip().lower() in ("chiqish", "exit", "quit"):
            break
        print("Bot:", reply(text))
'''
