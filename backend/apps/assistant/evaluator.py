"""The evaluator chatbot: it tests another chatbot and grades it.

Given a learner's bot and a test suite (from the project template), it runs
every test case through the runtime and scores the bot on a transparent 100
-point rubric. The score is fully reproducible. When an LLM is available it
appends a short qualitative review, but the number never depends on it.

Rubric (100):
    Intent accuracy ............ 40   matched intent == expected
    Response quality ........... 25   required keywords present in reply
    Required intents defined ... 15   template's must-have intents exist & filled
    Fallback handling .......... 10   out-of-scope inputs fall back correctly
    Robustness ................. 10   intents have >=2 patterns and a response
"""
from __future__ import annotations

from . import bot_runtime, llm

GRADE_BANDS = [
    (90, "A"), (80, "B"), (70, "C"), (60, "D"), (0, "F"),
]


def _grade(score: int) -> str:
    for threshold, letter in GRADE_BANDS:
        if score >= threshold:
            return letter
    return "F"


def _norm_keywords(reply: str) -> str:
    return bot_runtime.normalize(reply)


def evaluate(bot: dict, test_cases: list[dict], required_intents: list[str],
             *, use_llm: bool = True) -> dict:
    """Score ``bot`` against ``test_cases``. Returns a full report dict."""
    intents = bot.get("intents") or []
    intent_names = {i.get("name") for i in intents}

    transcript: list[dict] = []
    intent_hits = 0
    intent_total = 0
    keyword_hits = 0
    keyword_total = 0
    fallback_hits = 0
    fallback_total = 0

    for case in test_cases:
        message = case.get("input", "")
        expected = case.get("expect_intent")  # None => should fall back
        must_include = [k for k in case.get("must_include", []) if k]
        result = bot_runtime.respond(message, bot)
        reply_norm = _norm_keywords(result["reply"])

        if expected is None:
            fallback_total += 1
            ok = not result["matched"]
            fallback_hits += int(ok)
        else:
            intent_total += 1
            ok = result["intent"] == expected
            intent_hits += int(ok)

        missing_kw = []
        if must_include:
            for kw in must_include:
                keyword_total += 1
                if bot_runtime.normalize(kw) in reply_norm:
                    keyword_hits += 1
                else:
                    missing_kw.append(kw)

        transcript.append({
            "input": message,
            "expected_intent": expected,
            "matched_intent": result["intent"],
            "reply": result["reply"],
            "confidence": result["confidence"],
            "ok": ok and not missing_kw,
            "missing_keywords": missing_kw,
        })

    # ── Required-intent completeness ─────────────────────────────────────
    req = required_intents or []
    defined_ok = 0
    missing_required = []
    for name in req:
        intent = next((i for i in intents if i.get("name") == name), None)
        if intent and intent.get("patterns") and intent.get("responses"):
            defined_ok += 1
        else:
            missing_required.append(name)

    # ── Robustness ───────────────────────────────────────────────────────
    robust_ok = 0
    weak_intents = []
    for intent in intents:
        if len(intent.get("patterns", [])) >= 2 and intent.get("responses"):
            robust_ok += 1
        else:
            weak_intents.append(intent.get("name"))

    # ── Weighted score ───────────────────────────────────────────────────
    def pct(hits, total):
        return (hits / total) if total else 1.0

    s_intent = pct(intent_hits, intent_total) * 40
    s_keyword = pct(keyword_hits, keyword_total) * 25
    s_required = pct(defined_ok, len(req)) * 15
    s_fallback = pct(fallback_hits, fallback_total) * 10
    s_robust = pct(robust_ok, len(intents)) * 10 if intents else 0

    score = round(s_intent + s_keyword + s_required + s_fallback + s_robust)
    score = max(0, min(100, score))

    breakdown = [
        _line("Intent aniqligi", s_intent, 40, f"{intent_hits}/{intent_total} test to'g'ri tushunildi"),
        _line("Javob sifati", s_keyword, 25, f"{keyword_hits}/{keyword_total} kalit so'z javobda bor"),
        _line("Majburiy intentlar", s_required, 15, f"{defined_ok}/{len(req)} to'liq aniqlangan"),
        _line("Fallback (begona savol)", s_fallback, 10, f"{fallback_hits}/{fallback_total} to'g'ri rad etildi"),
        _line("Mustahkamlik", s_robust, 10, f"{robust_ok}/{len(intents)} intent yetarli pattern bilan"),
    ]

    passed = sum(1 for t in transcript if t["ok"])
    feedback = _build_feedback(
        score, missing_required, weak_intents, transcript, bot,
    )

    used_llm = False
    if use_llm and llm.is_enabled():
        qualitative = _llm_review(score, breakdown, transcript)
        if qualitative:
            feedback = f"{qualitative}\n\n{feedback}"
            used_llm = True

    return {
        "score": score,
        "grade": _grade(score),
        "passed_cases": passed,
        "total_cases": len(transcript),
        "breakdown": breakdown,
        "transcript": transcript,
        "feedback": feedback,
        "used_llm": used_llm,
    }


def _line(name, earned, maximum, detail):
    return {
        "name": name,
        "earned": round(earned, 1),
        "max": maximum,
        "detail": detail,
    }


def _build_feedback(score, missing_required, weak_intents, transcript, bot) -> str:
    lines = []
    if score >= 90:
        lines.append("🏆 Ajoyib! Botingiz mustahkam va testlardan muvaffaqiyatli o'tdi.")
    elif score >= 70:
        lines.append("👍 Yaxshi natija. Bir nechta nuqtani yaxshilasangiz, a'lo bo'ladi.")
    else:
        lines.append("🛠 Bot ishlayapti, lekin sezilarli yaxshilanish kerak.")

    if missing_required:
        lines.append(
            "• Quyidagi majburiy intentlar to'liq emas: "
            + ", ".join(missing_required)
            + ". Har biriga pattern va javob qo'shing."
        )
    if weak_intents:
        lines.append(
            "• Bu intentlarda pattern kam (kamida 2 ta bo'lsin): "
            + ", ".join(n for n in weak_intents if n)
            + "."
        )

    failed = [t for t in transcript if not t["ok"]]
    for t in failed[:4]:
        if t["expected_intent"] is None:
            lines.append(
                f"• \"{t['input']}\" — bu begona savol edi, bot fallback berishi kerak edi, "
                f"lekin '{t['matched_intent']}' deb tushundi."
            )
        elif t["missing_keywords"]:
            lines.append(
                f"• \"{t['input']}\" — javobda yetishmayotgan so'zlar: "
                + ", ".join(t["missing_keywords"]) + "."
            )
        else:
            lines.append(
                f"• \"{t['input']}\" — kutilgan: '{t['expected_intent']}', "
                f"bot tushundi: '{t['matched_intent']}'. Patternlarni boyiting."
            )
    return "\n".join(lines)


def _llm_review(score, breakdown, transcript) -> str | None:
    system = (
        "Sen o'zbek tilida ishlaydigan chatbot-baholovchi metodistsan. "
        "Talabaning chatboti test natijalarini ko'rib, 2-3 jumlada samimiy, "
        "aniq va rag'batlantiruvchi fikr-mulohaza ber. Faqat o'zbek tilida yoz."
    )
    summary = {
        "score": score,
        "rubric": [{"name": b["name"], "earned": b["earned"], "max": b["max"]} for b in breakdown],
        "failed": [t["input"] for t in transcript if not t["ok"]][:5],
    }
    user = (
        "Quyidagi baholash natijasi asosida qisqa izoh ber:\n"
        + str(summary)
    )
    return llm.complete(system, [{"role": "user", "content": user}], max_tokens=220)
