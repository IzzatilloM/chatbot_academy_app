"""The adaptive AI-tutor.

Two layers:
  * a curated Uzbek knowledge base about building chatbots (always available,
    works offline), and
  * an optional Claude layer that rephrases to the learner's level.

Adaptation: the thread carries a ``level`` (beginner/intermediate/advanced).
After each learner turn we nudge it — signals like "tushunmadim", "sodda" lower
the level; advanced vocabulary ("webhook", "fine-tuning", "regex") raises it.
The level then steers answer depth (KB path) or the system prompt (LLM path).
"""
from __future__ import annotations

from . import bot_runtime, llm

LEVELS = ["beginner", "intermediate", "advanced"]

_SIMPLER_SIGNALS = {
    "tushunmadim", "tushunmayapman", "sodda", "oddiy", "qiyin", "murakkab",
    "qaytadan", "misol", "nima", "tushuntir", "?", "yana",
}
_ADVANCED_SIGNALS = {
    "webhook", "fine-tuning", "finetuning", "embedding", "vektor", "regex",
    "api", "token", "transformer", "rag", "deploy", "async", "optimizatsiya",
    "arxitektura", "neyron",
}

# ── Knowledge base ──────────────────────────────────────────────────────────
# Each entry answers a topic at three depths so the same question scales with
# the learner. ``keywords`` drive retrieval via the shared runtime matcher.
KB = [
    {
        "topic": "chatbot",
        "keywords": ["chatbot nima", "bot nima", "chatbot", "bot qanday"],
        "beginner": "Chatbot — bu odam bilan matn (yoki ovoz) orqali suhbatlashadigan dastur. "
        "U sizning xabaringizni o'qiydi va mos javob qaytaradi. Masalan: do'kon boti narx so'rasangiz narxni aytadi.",
        "intermediate": "Chatbot foydalanuvchi xabarini *intent* (maqsad) va *entity* (muhim ma'lumot) ga ajratadi, "
        "so'ng dialog mantig'i orqali javob tanlaydi. Oddiy botlar qoidaga (rule-based), murakkablari NLU/LLM ga asoslanadi.",
        "advanced": "Arxitektura jihatidan: NLU qatlami (intent classification + entity extraction), dialog manager "
        "(state/policy), va NLG/response selection. LLM asosidagi botlarda bu bosqichlar bitta promptga yig'ilishi yoki "
        "function-calling orqali tashqi tizimlarga ulanishi mumkin.",
    },
    {
        "topic": "intent",
        "keywords": ["intent nima", "intent", "maqsad", "niyat"],
        "beginner": "Intent — foydalanuvchining maqsadi. Masalan 'salom' desa — *salomlashish* intenti, "
        "'narx qancha' desa — *narx so'rash* intenti. Har bir intentga botingiz qanday javob berishini siz yozasiz.",
        "intermediate": "Intent — bir xil maqsadni bildiruvchi turli iboralar to'plami. Har intentga 5-10 ta misol (pattern) "
        "bersangiz, bot 'narxi qancha', 'qancha turadi', 'narxini ayting' kabilarni bitta intentga bog'laydi.",
        "advanced": "Intentlar klassifikatsiya masalasi: pattern overlap (oddiy), TF-IDF/embedding o'xshashligi, yoki LLM "
        "zero-shot. Confidence threshold orqali noaniq holatlarni fallback yoki clarification ga yo'naltiring.",
    },
    {
        "topic": "fallback",
        "keywords": ["fallback", "tushunmasa", "javob topolmasa", "begona savol"],
        "beginner": "Fallback — bot savolni tushunmaganda beradigan javobi. Masalan: 'Kechirasiz, tushunmadim. "
        "Boshqacha so'rab ko'ring.' Har doim fallback yozing, aks holda bot jim qoladi.",
        "intermediate": "Fallback foydalanuvchini yo'naltirishi kerak: nimalar so'rash mumkinligini eslating yoki menyu ko'rsating. "
        "Yaxshi fallback — botingiz imkoniyatlarini ham reklama qiladi.",
        "advanced": "Fallback strategiyasi: confidence past bo'lsa clarification so'rash, ketma-ket 2 fallback'dan keyin "
        "operatorga (human handoff) uzatish. Fallback darajasini metrika sifatida kuzating — u qoplamadagi bo'shliqni ko'rsatadi.",
    },
    {
        "topic": "telegram",
        "keywords": ["telegram bot", "telegram", "botfather", "token"],
        "beginner": "Telegram bot yaratish: Telegramda @BotFather ga yozing, /newbot buyrug'ini bering, nom tanlang — "
        "u sizga *token* beradi. Shu token bilan botingiz Telegramga ulanadi.",
        "intermediate": "BotFather token bergach, Python'da python-telegram-bot yoki aiogram kutubxonasi orqali xabarlarni "
        "qabul qilasiz. Avval polling bilan sinab ko'ring, keyin webhook'ga o'ting.",
        "advanced": "Productionда webhook + HTTPS endpoint, update larни navbat (queue) orqali qayta ishlash, va idempotentlik. "
        "Rate-limit va flood control'ni hisobga oling; long-running ishlarni background task'ga chiqaring.",
    },
    {
        "topic": "nocode",
        "keywords": ["no-code", "nocode", "kodsiz", "vosita", "platforma"],
        "beginner": "No-code — kod yozmasdan, bloklarni surib bot qurish. Masalan 'Agar foydalanuvchi salom desa → "
        "Salom javobini ber'. Tez boshlash uchun ajoyib.",
        "intermediate": "No-code platformalar (masalan, oddiy flow-builderlar) intent→javob bloklarini vizual bog'laydi. "
        "Mantiq bir xil — faqat ko'rinishi grafik. Keyin xuddi shu mantiqni kodda yozsangiz, ko'p narsa tushunarli bo'ladi.",
        "advanced": "No-code tez prototip uchun, lekin murakkab integratsiya, versiyalash va testda cheklangan. "
        "Strategiya: g'oyani no-code'da tekshiring, keyin barqaror qismni kodga (Python+API) ko'chiring.",
    },
    {
        "topic": "python",
        "keywords": ["python", "kod", "dasturlash", "kodlash"],
        "beginner": "Python — o'rganish oson dasturlash tili, chatbotlar uchun eng mashhuri. "
        "Avval o'zgaruvchi, if-else va funksiyalarni o'rganing — botning 'miyasi' shulardan tuziladi.",
        "intermediate": "Bot uchun kerak bo'ladi: lug'at (dict) bilan intent→javob saqlash, funksiyalar bilan mantiqni bo'lish, "
        "va requests kutubxonasi bilan API'ga ulanish.",
        "advanced": "Modullik: NLU, dialog va integratsiyani alohida modulга ajrating, type hints, testlar (pytest), "
        "va konfiguratsiyani env orqali bering. Async I/O webhook yuklamasida foydali.",
    },
    {
        "topic": "api",
        "keywords": ["api", "ulanish", "tashqi", "integratsiya", "llm ulamoq"],
        "beginner": "API — ikki dastur bir-biri bilan 'gaplashish' usuli. Botingiz API orqali ob-havo, narx yoki "
        "AI javobini olishi mumkin. Siz so'rov yuborasiz — javob qaytadi.",
        "intermediate": "REST API'ga so'rov: manzil (URL), metod (GET/POST), va ko'pincha kalit (API key). "
        "Python'da requests.post(url, json=...) bilan yuborasiz, javobни JSON sifatida o'qiysiz.",
        "advanced": "Ishonchli integratsiya: timeout, retry/backoff, xatolarni ushlash, va maxfiy kalitlarni env'da saqlash. "
        "LLM API'da streaming, tool-use va token narxini optimallashtirishni hisobga oling.",
    },
]

WELCOME = (
    "Salom! Men sizning AI-tyutoringizman 🤖 Chatbot qurishni birga o'rganamiz. "
    "Istalgan narsani so'rang: 'intent nima?', 'Telegram bot qanday yarataman?', "
    "yoki o'z loyihangiz haqida."
)


def adjust_level(current: str, message: str) -> str:
    """Nudge the difficulty level based on the learner's latest message."""
    tokens = set(bot_runtime.normalize(message).split()) | {
        w for w in _SIMPLER_SIGNALS if w in (message or "").lower()
    }
    idx = LEVELS.index(current) if current in LEVELS else 0
    if tokens & _ADVANCED_SIGNALS:
        idx = min(idx + 1, len(LEVELS) - 1)
    elif tokens & _SIMPLER_SIGNALS:
        idx = max(idx - 1, 0)
    return LEVELS[idx]


def _kb_lookup(message: str):
    bot = {"intents": [
        {"name": e["topic"], "patterns": e["keywords"], "responses": ["x"]}
        for e in KB
    ]}
    result = bot_runtime.respond(message, bot, threshold=0.34)
    if not result["matched"]:
        return None
    return next((e for e in KB if e["topic"] == result["intent"]), None)


def _suggestions(level: str) -> list[str]:
    base = {
        "beginner": ["Intent nima?", "Telegram bot qanday yarataman?", "No-code nima?"],
        "intermediate": ["Fallback'ni qanday yaxshilayman?", "API'ni botga qanday ulayman?",
                          "Patternlarni qanday boyitaman?"],
        "advanced": ["Webhook vs polling farqi?", "LLM'ni qachon ishlatay?",
                     "Confidence threshold qanday tanlanadi?"],
    }
    return base.get(level, base["beginner"])


def answer(message: str, level: str, history: list[dict] | None = None) -> dict:
    """Produce a tutor reply adapted to ``level``.

    Returns ``{reply, level, suggestions, source}`` where source is
    ``"llm"`` or ``"kb"``.
    """
    new_level = adjust_level(level, message)
    entry = _kb_lookup(message)
    kb_text = entry[new_level] if entry else None

    # LLM layer (optional): grounded by the KB snippet when we have one.
    if llm.is_enabled():
        reply = _llm_answer(message, new_level, kb_text, history or [])
        if reply:
            return {"reply": reply, "level": new_level,
                    "suggestions": _suggestions(new_level), "source": "llm"}

    if kb_text:
        reply = kb_text
    else:
        reply = (
            "Bu yaxshi savol! Men chatbot qurish bo'yicha yordam beraman — "
            "intent, fallback, Telegram bot, Python, API yoki no-code haqida so'rang. "
            "Masalan: \"intent nima?\" yoki \"Telegram bot qanday yarataman?\""
        )
    return {"reply": reply, "level": new_level,
            "suggestions": _suggestions(new_level), "source": "kb"}


def _llm_answer(message, level, kb_text, history) -> str | None:
    depth = {
        "beginner": "Juda sodda tilda, kundalik misollar bilan, texnik jargon'siz tushuntir.",
        "intermediate": "O'rta darajada, amaliy misol va kichik kod parchasi bilan tushuntir.",
        "advanced": "Chuqur, texnik aniq, eng yaxshi amaliyot (best practice) bilan tushuntir.",
    }[level]
    system = (
        "Sen 'Chatbot Academy' ta'lim ilovasining AI-tyutorisan. Faqat o'zbek tilida, "
        "do'stona va rag'batlantiruvchi ohangda javob ber. Mavzu: chatbot qurish "
        "(intent, dialog, Telegram, Python, API, no-code, LLM). " + depth +
        " Javobni qisqa (3-6 jumla) saqla. Agar berilgan 'manba' bo'lsa, unga tayan."
    )
    msgs = []
    for h in history[-6:]:
        role = "assistant" if h.get("role") == "assistant" else "user"
        msgs.append({"role": role, "content": h.get("content", "")})
    grounding = f"\n\n[Manba]: {kb_text}" if kb_text else ""
    msgs.append({"role": "user", "content": message + grounding})
    return llm.complete(system, msgs, max_tokens=400)
