"""Seed the 5 local-context project templates for the no-code → code bridge.

Each template carries ONE bot in three forms: starter intents (no-code editor
seed), nocode_blocks (visual representation), and python_code (real Python +
Telegram API). Plus a test suite for the evaluator chatbot. Idempotent.

Usage:  python manage.py seed_assistant
"""
import json

from django.core.management.base import BaseCommand

from apps.assistant.models import Difficulty, ProjectTemplate


def intent(name, display, patterns, responses, required=True):
    return {
        "name": name,
        "display": display,
        "patterns": patterns,
        "responses": responses,
        "required": required,
    }


def nocode_from_intents(intents):
    """Visual block view of the same logic shown in the no-code editor."""
    return [
        {
            "id": i["name"],
            "title": i["display"],
            "when": i["patterns"],
            "then": i["responses"],
        }
        for i in intents
    ]


def telegram_python(name, intents, fallback):
    """Real, runnable Python + Telegram API mirroring the no-code logic."""
    intents_src = json.dumps(intents, ensure_ascii=False, indent=4)
    return f'''"""{name} — Chatbot Academy.
No-code loyihangizning HAQIQIY Python + Telegram API ko'rinishi.

O'rnatish:   pip install requests
Token oling: Telegram'da @BotFather -> /newbot
Ishga tush. python bot.py
"""
import re
import time
import zlib

import requests

TOKEN = "BU_YERGA_BOTFATHER_TOKENINGIZ"
API = f"https://api.telegram.org/bot{{TOKEN}}"

INTENTS = {intents_src}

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
        return responses[zlib.crc32(normalize(message).encode()) % len(responses)]
    return FALLBACK


def send(chat_id, text):
    requests.post(f"{{API}}/sendMessage", json={{"chat_id": chat_id, "text": text}})


def main():
    print("{name} ishga tushdi. To'xtatish: Ctrl+C")
    offset = None
    while True:
        resp = requests.get(f"{{API}}/getUpdates",
                            params={{"offset": offset, "timeout": 30}}).json()
        for update in resp.get("result", []):
            offset = update["update_id"] + 1
            message = update.get("message", {{}})
            text, chat = message.get("text"), message.get("chat", {{}}).get("id")
            if text and chat:
                send(chat, reply(text))
        time.sleep(0.5)


if __name__ == "__main__":
    main()
'''


# ── Template definitions ────────────────────────────────────────────────────
def build_templates():
    salom = lambda extra="": intent(  # noqa: E731
        "salom", "Salomlashish",
        ["salom", "assalomu alaykum", "hi", "hello", "salom alaykum"],
        [f"Assalomu alaykum! {extra}".strip()],
    )

    templates = []

    # 1) Online do'kon yordamchisi ------------------------------------------
    do_intents = [
        salom("Online do'konimizga xush kelibsiz. Sizga qanday yordam beray?"),
        intent("ish_vaqti", "Ish vaqti",
               ["ish vaqti", "qachon ochiq", "soat nechigacha", "ishlaysizlarmi", "qachongacha ishlaysiz"],
               ["Biz har kuni 9:00 dan 21:00 gacha ishlaymiz. Yakshanba ham ochiqmiz!"]),
        intent("yetkazib_berish", "Yetkazib berish",
               ["yetkazib berasizmi", "dostavka", "yetkazib berish", "uyga olib kelasizmi", "qancha vaqtda yetkazasiz"],
               ["Toshkent bo'ylab 1-2 soatda yetkazamiz. 200 000 so'mdan yuqori xaridlar — bepul yetkazib berish."]),
        intent("tolov", "To'lov turlari",
               ["to'lov", "qanday to'layman", "payme", "click", "naqd", "karta orqali"],
               ["To'lovni Payme, Click, plastik karta yoki yetkazib berishda naqd qilishingiz mumkin."]),
        intent("manzil", "Manzil",
               ["manzil", "qayerdasiz", "do'kon qayerda", "lokatsiya", "adres"],
               ["Do'konimiz: Toshkent sh., Chilonzor 9-kvartal. Mo'ljal — Chilonzor metrosi."]),
        intent("rahmat", "Minnatdorchilik",
               ["rahmat", "tashakkur", "raxmat", "katta rahmat"],
               ["Arzimaydi! Xaridingiz uchun rahmat 😊 Yana savolingiz bo'lsa, yozing."], required=False),
    ]
    templates.append({
        "title": "Online do'kon yordamchisi",
        "slug": "online-dokon-yordamchisi",
        "summary": "Telegram do'kon boti: ish vaqti, yetkazib berish, to'lov, manzil.",
        "description": "Mahalliy online do'kon uchun mijozlarning eng ko'p so'raydigan savollariga "
                       "javob beradigan Telegram bot. No-code'da quramiz, keyin Python + Telegram API'da ko'ramiz.",
        "local_context": "O'zbekistonda Telegram orqali savdo keng tarqalgan. Kichik do'konlar mijozlarga "
                         "qo'lda javob berishga ulgurmaydi — bu bot eng ko'p beriladigan savollarni avtomatlashtiradi.",
        "difficulty": Difficulty.BEGINNER,
        "platform": "Telegram",
        "icon": "storefront",
        "color": "#6C63FF",
        "intents": do_intents,
        "fallback": "Kechirasiz, tushunmadim. Ish vaqti, yetkazib berish, to'lov yoki manzil haqida so'rashingiz mumkin.",
        "tests": [
            {"input": "Assalomu alaykum", "expect_intent": "salom", "must_include": []},
            {"input": "soat nechigacha ishlaysiz", "expect_intent": "ish_vaqti", "must_include": ["21"]},
            {"input": "uyga yetkazib berasizmi", "expect_intent": "yetkazib_berish", "must_include": []},
            {"input": "payme bilan to'lasam bo'ladimi", "expect_intent": "tolov", "must_include": ["Payme"]},
            {"input": "do'koningiz qayerda joylashgan", "expect_intent": "manzil", "must_include": ["Chilonzor"]},
            {"input": "bugun ob-havo qanday", "expect_intent": None, "must_include": []},
        ],
    })

    # 2) Klinika qabul boti -------------------------------------------------
    kl_intents = [
        salom("Shifoxonamizga murojaatingiz uchun rahmat. Sizga qanday yordam beraman?"),
        intent("ish_vaqti", "Ish vaqti",
               ["ish vaqti", "qachon ishlaysiz", "soat nechida ochiladi", "dam olish kuni bormi"],
               ["Klinika dushanba-shanba 8:00–18:00 da ishlaydi. Yakshanba — dam olish kuni."]),
        intent("shifokorlar", "Shifokorlar",
               ["qanaqa shifokorlar bor", "qaysi shifokorlar", "mutaxassislar", "kardiolog bormi", "shifokorlar ro'yxati"],
               ["Bizда terapevt, kardiolog, nevrolog, LOR va pediatr qabul qiladi."]),
        intent("navbat", "Navbatga yozilish",
               ["navbatga yozilish", "qabulga yozilmoqchiman", "navbat olish", "qanday yozilaman"],
               ["Navbatga yozilish uchun ism va telefon raqamingizni qoldiring yoki +998 71 200-00-00 ga qo'ng'iroq qiling."]),
        intent("narx", "Qabul narxi",
               ["qabul narxi", "qancha turadi", "konsultatsiya narxi", "to'lovli mi"],
               ["Dastlabki qabul 80 000 so'm. Aniq narxni mutaxassis turiga qarab administrator aytadi."]),
        intent("manzil", "Manzil",
               ["manzil", "qayerdasiz", "klinika qayerda", "lokatsiya"],
               ["Manzilimiz: Toshkent sh., Yunusobod 4-mavze. Mo'ljal — Shahriston metrosi."]),
    ]
    templates.append({
        "title": "Klinika qabul boti",
        "slug": "klinika-qabul-boti",
        "summary": "Bemorlar uchun: ish vaqti, shifokorlar, navbat, narx, manzil.",
        "description": "Xususiy klinika uchun bemorlarning savollariga javob beradigan va navbatga yozilishga "
                       "yordam beradigan bot.",
        "local_context": "Xususiy tibbiyot markazlari kun davomida ko'plab bir xil qo'ng'iroqlarni qabul qiladi. "
                         "Bot administrator yukini kamaytiradi va navbatni soddalashtiradi.",
        "difficulty": Difficulty.BEGINNER,
        "platform": "Telegram",
        "icon": "health",
        "color": "#43E97B",
        "intents": kl_intents,
        "fallback": "Uzr, tushunmadim. Ish vaqti, shifokorlar, navbat yoki narx haqida so'rang.",
        "tests": [
            {"input": "salom", "expect_intent": "salom", "must_include": []},
            {"input": "dam olish kuningiz bormi", "expect_intent": "ish_vaqti", "must_include": ["Yakshanba"]},
            {"input": "kardiolog qabul qiladimi", "expect_intent": "shifokorlar", "must_include": ["kardiolog"]},
            {"input": "qabulga qanday yozilsam bo'ladi", "expect_intent": "navbat", "must_include": []},
            {"input": "konsultatsiya qancha turadi", "expect_intent": "narx", "must_include": ["80 000"]},
            {"input": "kino tavsiya qiling", "expect_intent": None, "must_include": []},
        ],
    })

    # 3) Abituriyent yordamchisi -------------------------------------------
    ab_intents = [
        salom("Universitetimizga qiziqishingiz uchun rahmat! Qabul bo'yicha savollaringizga javob beraman."),
        intent("hujjatlar", "Kerakli hujjatlar",
               ["qanday hujjatlar kerak", "hujjatlar ro'yxati", "nima topshiraman", "kerakli hujjatlar"],
               ["Kerak: pasport nusxasi, attestat/diplom, 3x4 rasm (6 dona), tibbiy ma'lumotnoma (086)."]),
        intent("yonalishlar", "Yo'nalishlar",
               ["qanday yo'nalishlar bor", "fakultetlar", "mutaxassisliklar", "qaysi yo'nalishlar"],
               ["Yo'nalishlar: Axborot texnologiyalari, Iqtisodiyot, Filologiya, Pedagogika, Huquqshunoslik."]),
        intent("kontrakt", "Kontrakt narxi",
               ["kontrakt narxi", "to'lov qancha", "o'qish qancha turadi", "kontrakt summasi"],
               ["Kontrakt yo'nalishga qarab 14–22 mln so'm/yil. Aniq summa qabul komissiyasida e'lon qilinadi."]),
        intent("imtihon", "Imtihon/test sanasi",
               ["imtihon qachon", "test sanasi", "qabul qachon", "qachon topshiraman"],
               ["Hujjat qabuli iyun-iyul oylarida, test imtihonlari avgust oyida o'tkaziladi."]),
        intent("manzil", "Manzil",
               ["manzil", "universitet qayerda", "qabul komissiyasi qayerda", "lokatsiya"],
               ["Qabul komissiyasi: Toshkent sh., Universitet ko'chasi 4-bino, 1-qavat."]),
    ]
    templates.append({
        "title": "Abituriyent yordamchisi",
        "slug": "abituriyent-yordamchisi",
        "summary": "Qabul bo'yicha: hujjatlar, yo'nalishlar, kontrakt, imtihon sanasi.",
        "description": "Universitet qabul komissiyasi uchun abituriyentlarning savollariga javob beruvchi bot.",
        "local_context": "Qabul mavsumida universitetlarga minglab bir xil savollar keladi. Bot 24/7 javob berib, "
                         "komissiya yukini kamaytiradi.",
        "difficulty": Difficulty.INTERMEDIATE,
        "platform": "Telegram",
        "icon": "school",
        "color": "#FFB547",
        "intents": ab_intents,
        "fallback": "Kechirasiz, bu savolga javobim yo'q. Hujjatlar, yo'nalishlar, kontrakt yoki imtihon sanasi haqida so'rang.",
        "tests": [
            {"input": "assalomu alaykum", "expect_intent": "salom", "must_include": []},
            {"input": "qanaqa hujjatlar topshirishim kerak", "expect_intent": "hujjatlar", "must_include": ["pasport"]},
            {"input": "qaysi mutaxassisliklar bor", "expect_intent": "yonalishlar", "must_include": []},
            {"input": "o'qish to'lovi qancha", "expect_intent": "kontrakt", "must_include": []},
            {"input": "test imtihoni qachon bo'ladi", "expect_intent": "imtihon", "must_include": ["avgust"]},
            {"input": "futbol natijalari", "expect_intent": None, "must_include": []},
        ],
    })

    # 4) Restoran / taom yetkazib berish -----------------------------------
    re_intents = [
        salom("Restoranimizga xush kelibsiz! Buyurtma yoki menyu bo'yicha yordam beraman."),
        intent("menyu", "Menyu",
               ["menyu", "taomlar", "nima bor", "ovqatlar ro'yxati", "menyuни ko'rsat"],
               ["Menyu: milliy taomlar (osh, manti, lag'mon), fastfud (burger, lavash) va ichimliklar. To'liq menyu: /menyu"]),
        intent("yetkazib_berish", "Yetkazib berish",
               ["yetkazib berasizmi", "dostavka", "uyga olib kelasizmi", "qancha vaqtda keladi"],
               ["Toshkent bo'ylab 30-45 daqiqada yetkazamiz. Yetkazib berish — 15 000 so'm."]),
        intent("ish_vaqti", "Ish vaqti",
               ["ish vaqti", "qachongacha ochiq", "soat nechigacha", "kechqurun ishlaysizmi"],
               ["Har kuni 10:00 dan 23:00 gacha ochiqmiz."]),
        intent("buyurtma", "Buyurtma berish",
               ["buyurtma bermoqchiman", "qanday buyurtma beraman", "zakaz", "buyurtma qilish"],
               ["Buyurtma uchun taom nomi, manzil va telefon raqamingizni yozing yoki +998 90 123-45-67 ga qo'ng'iroq qiling."]),
    ]
    templates.append({
        "title": "Restoran yetkazib berish boti",
        "slug": "restoran-yetkazib-berish-boti",
        "summary": "Menyu, yetkazib berish, ish vaqti va buyurtma qabul qilish.",
        "description": "Restoran yoki taomlar yetkazib berish xizmati uchun buyurtma va menyu boti.",
        "local_context": "Taom yetkazib berish bozori O'zbekistonda tez o'smoqda. Kichik restoranlar uchun "
                         "Telegram bot — arzon va tezkor buyurtma kanali.",
        "difficulty": Difficulty.BEGINNER,
        "platform": "Telegram",
        "icon": "restaurant",
        "color": "#FF6584",
        "intents": re_intents,
        "fallback": "Tushunmadim. Menyu, yetkazib berish yoki buyurtma haqida so'rashingiz mumkin.",
        "tests": [
            {"input": "salom", "expect_intent": "salom", "must_include": []},
            {"input": "qanday taomlar bor", "expect_intent": "menyu", "must_include": []},
            {"input": "uyga yetkazib berasizlarmi", "expect_intent": "yetkazib_berish", "must_include": []},
            {"input": "kechqurun soat nechigacha ishlaysiz", "expect_intent": "ish_vaqti", "must_include": ["23"]},
            {"input": "buyurtma bermoqchiman", "expect_intent": "buyurtma", "must_include": []},
            {"input": "valyuta kursi qancha", "expect_intent": None, "must_include": []},
        ],
    })

    # 5) Kommunal xizmatlar murojaat boti ----------------------------------
    ko_intents = [
        salom("Kommunal xizmatlar markaziga murojaatingiz uchun rahmat. Sizga qanday yordam beray?"),
        intent("suv", "Suv ta'minoti",
               ["suv yo'q", "suv kelmayapti", "suv muammosi", "vodokanal"],
               ["Suv ta'minoti bo'yicha murojaatni qabul qildik. Manzilingizni yozing — brigada yo'naltiramiz."]),
        intent("elektr", "Elektr energiyasi",
               ["svet yo'q", "elektr yo'q", "tok yo'q", "chiroq o'chdi", "elektr muammosi"],
               ["Elektr uzilishi bo'yicha murojaat qabul qilindi. Manzil va telefon raqamingizni qoldiring."]),
        intent("gaz", "Gaz ta'minoti",
               ["gaz yo'q", "gaz kelmayapti", "gaz muammosi", "gaz past"],
               ["Gaz ta'minoti bo'yicha shikoyatingiz qayd etildi. Xavfsizlik uchun gaz hidi kelsa 104 ga qo'ng'iroq qiling."]),
        intent("murojaat", "Murojaat qoldirish",
               ["shikoyat qoldirmoqchiman", "murojaat qilish", "ariza berish", "shikoyat yozish"],
               ["Murojaat uchun: muammo turi, manzil va telefon raqamingizni bitta xabarda yuboring."]),
        intent("ish_vaqti", "Qabul vaqti",
               ["ish vaqti", "qachon ishlaysiz", "qabul vaqti"],
               ["Markaz dushanba-juma 9:00–18:00 ishlaydi. Avariya xizmati — 24/7."]),
    ]
    templates.append({
        "title": "Kommunal murojaat boti",
        "slug": "kommunal-murojaat-boti",
        "summary": "Suv, elektr, gaz muammolari bo'yicha murojaatlarni yo'naltirish.",
        "description": "Mahalla yoki kommunal xizmat markazi uchun aholi murojaatlarini turkumlab qabul qiluvchi bot.",
        "local_context": "Aholi kommunal muammolar bilan tez-tez murojaat qiladi. Bot murojaatni turkumlaydi "
                         "(suv/elektr/gaz) va kerakli xizmatga yo'naltiradi — bu davlat xizmatlarini raqamlashtirishga mos.",
        "difficulty": Difficulty.INTERMEDIATE,
        "platform": "Telegram",
        "icon": "support",
        "color": "#229ED9",
        "intents": ko_intents,
        "fallback": "Murojaatingizni tushunmadim. Suv, elektr yoki gaz muammosi haqida yozing.",
        "tests": [
            {"input": "assalomu alaykum", "expect_intent": "salom", "must_include": []},
            {"input": "uyimda suv kelmayapti", "expect_intent": "suv", "must_include": []},
            {"input": "svet o'chib qoldi", "expect_intent": "elektr", "must_include": []},
            {"input": "gaz bosimi past", "expect_intent": "gaz", "must_include": ["104"]},
            {"input": "shikoyat qoldirmoqchiman", "expect_intent": "murojaat", "must_include": []},
            {"input": "eng yaqin oshxona qayerda", "expect_intent": None, "must_include": []},
        ],
    })

    return templates


class Command(BaseCommand):
    help = "Seed local-context chatbot project templates (no-code ↔ code)."

    def handle(self, *args, **options):
        for order, t in enumerate(build_templates(), start=1):
            ProjectTemplate.objects.update_or_create(
                slug=t["slug"],
                defaults={
                    "title": t["title"],
                    "summary": t["summary"],
                    "description": t["description"],
                    "local_context": t["local_context"],
                    "difficulty": t["difficulty"],
                    "platform": t["platform"],
                    "icon": t["icon"],
                    "color": t["color"],
                    "starter_intents": t["intents"],
                    "fallback_response": t["fallback"],
                    "nocode_blocks": nocode_from_intents(t["intents"]),
                    "python_code": telegram_python(t["title"], t["intents"], t["fallback"]),
                    "test_cases": t["tests"],
                    "order": order,
                },
            )
        self.stdout.write(
            self.style.SUCCESS(
                f"Seeded {ProjectTemplate.objects.count()} project templates."
            )
        )
