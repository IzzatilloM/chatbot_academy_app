"""Populate the database with realistic, AI-focused demo content.

Usage:
    python manage.py seed_demo

Idempotent: re-running updates the same records instead of duplicating them.
Every lesson points at a real, well-known YouTube video about AI / ML / LLMs
(3Blue1Brown, Andrej Karpathy, freeCodeCamp, ...), so the curriculum actually
plays. Creates instructors, a demo student with progress + a certificate, and
a completed payment so every screen has live data.

Demo login: demo@chatbot.academy / demo1234
"""
from decimal import Decimal

from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone

from apps.courses.models import (
    Category,
    Certificate,
    Course,
    Difficulty,
    Enrollment,
    Lesson,
    Payment,
    Review,
)

User = get_user_model()

# ── Real, stable YouTube video ids (AI / ML / LLM) ──────────────────────────
# A pool of famous, long-lived educational videos so the player always works.
VIDEOS = {
    "nn1": ("aircAruvnKk", 1140),      # 3B1B — Neyron tarmoq nima?
    "nn2": ("IHZwWFHWa-w", 1260),      # 3B1B — Gradient descent
    "nn3": ("Ilg3gGewQ5U", 840),       # 3B1B — Backpropagation
    "nn4": ("tIeHLnjs5U8", 600),       # 3B1B — Backprop matematikasi
    "attn": ("eMlx5fFNoYc", 1560),     # 3B1B — Transformer Attention
    "llm": ("zjkBMFhNj_g", 3600),      # Karpathy — Intro to LLMs
    "gpt": ("kCc8FmEb1nY", 7020),      # Karpathy — Let's build GPT
    "micrograd": ("VMj-3S1tku0", 8400),  # Karpathy — Neural nets / micrograd
    "py": ("rfscVS0vtbw", 9000),       # freeCodeCamp — Python (chapter)
    "mosh": ("_uQrJ0TkZlc", 6000),     # Mosh — Python for beginners (chapter)
    "ml": ("i_LwzRVP7bg", 7200),       # freeCodeCamp — ML for everybody (chapter)
    "torch": ("V_xro1bcAuA", 5400),    # freeCodeCamp — PyTorch (chapter)
}


def L(title, key, preview=False):
    vid, dur = VIDEOS[key]
    return (title, vid, dur, preview)


CATEGORIES = [
    {"name": "Sun'iy intellekt asoslari", "icon": "sparkles", "color": "#6C63FF", "order": 1},
    {"name": "Neyron tarmoqlar", "icon": "network", "color": "#43E97B", "order": 2},
    {"name": "LLM va GPT", "icon": "robot", "color": "#FF6584", "order": 3},
    {"name": "Machine Learning", "icon": "chart", "color": "#FFB547", "order": 4},
    {"name": "AI dasturlash", "icon": "code", "color": "#4FC3F7", "order": 5},
    {"name": "AI Agentlar va Botlar", "icon": "send", "color": "#229ED9", "order": 6},
]

# Instructors: (key, email, full_name, bio)
INSTRUCTORS = {
    "aziz": (
        "aziz@chatbot.academy",
        "Aziz Karimov",
        "Sun'iy intellekt muhandisi. 7+ yil ML/AI tajriba. 10 000+ o'quvchi.",
    ),
    "dilshod": (
        "dilshod@chatbot.academy",
        "Dilshod Rahimov",
        "Deep Learning bo'yicha tadqiqotchi. Neyron tarmoqlarni soddalashtirib o'rgataman.",
    ),
    "madina": (
        "madina@chatbot.academy",
        "Madina Yusupova",
        "ML tadqiqotchi va ma'ruzachi. Computer Vision va NLP yo'nalishi.",
    ),
    "jamshid": (
        "jamshid@chatbot.academy",
        "Jamshid To'xtayev",
        "Data Scientist. Python va ma'lumotlar tahlili bo'yicha amaliyotchi.",
    ),
}

# (title, category, instructor_key, difficulty, is_free, price, featured, [lessons])
COURSES = [
    (
        "Sun'iy intellektga kirish",
        "Sun'iy intellekt asoslari", "aziz",
        Difficulty.BEGINNER, True, "0", True,
        [
            L("Neyron tarmoq nima?", "nn1", preview=True),
            L("Tarmoq qanday o'rganadi", "nn2", preview=True),
            L("Backpropagation tushunchasi", "nn3"),
            L("Backpropagation matematikasi", "nn4"),
        ],
    ),
    (
        "Chuqur o'rganish (Deep Learning) asoslari",
        "Sun'iy intellekt asoslari", "madina",
        Difficulty.INTERMEDIATE, False, "99000", False,
        [
            L("Gradient descent chuqur", "nn2", preview=True),
            L("Backpropagation amalda", "nn3"),
            L("Hosilalar va zanjir qoidasi", "nn4"),
            L("Attention mexanizmi", "attn"),
        ],
    ),
    (
        "Neyron tarmoqlarni noldan quramiz",
        "Neyron tarmoqlar", "dilshod",
        Difficulty.INTERMEDIATE, False, "149000", True,
        [
            L("Micrograd: avtograd dvigateli", "micrograd", preview=True),
            L("Neyron nima va qanday ishlaydi", "nn1"),
            L("Backpropagationni qo'lda hisoblaymiz", "nn3"),
            L("Yo'qotish funksiyasi va optimizatsiya", "nn4"),
        ],
    ),
    (
        "PyTorch bilan chuqur o'rganish",
        "Neyron tarmoqlar", "dilshod",
        Difficulty.ADVANCED, False, "199000", False,
        [
            L("PyTorch asoslari", "torch", preview=True),
            L("Modelni noldan quramiz", "micrograd"),
            L("Neyron tarmoq qatlamlari", "nn1"),
        ],
    ),
    (
        "Katta til modellari (LLM) chuqur",
        "LLM va GPT", "dilshod",
        Difficulty.INTERMEDIATE, False, "149000", True,
        [
            L("LLMlarга kirish", "llm", preview=True),
            L("GPTni noldan quramiz", "gpt"),
            L("Transformerda Attention", "attn"),
            L("Avtograd va o'qitish jarayoni", "micrograd"),
        ],
    ),
    (
        "ChatGPT va Transformerlar",
        "LLM va GPT", "aziz",
        Difficulty.BEGINNER, True, "0", False,
        [
            L("Til modellari qanday ishlaydi", "llm", preview=True),
            L("Attention vizual tushuntirish", "attn", preview=True),
            L("GPT ichki tuzilishi", "gpt"),
        ],
    ),
    (
        "Machine Learning hammaga",
        "Machine Learning", "jamshid",
        Difficulty.BEGINNER, True, "0", True,
        [
            L("ML ga kirish va tushunchalar", "ml", preview=True),
            L("Klassifikatsiya va regressiya", "ml"),
            L("Modelni o'qitish va baholash", "nn2"),
        ],
    ),
    (
        "AI uchun Python dasturlash",
        "AI dasturlash", "jamshid",
        Difficulty.BEGINNER, True, "0", False,
        [
            L("Python asoslari", "py", preview=True),
            L("Funksiyalar va ma'lumot turlari", "mosh"),
            L("ML kutubxonalari bilan ishlash", "ml"),
        ],
    ),
    (
        "AI Telegram botlar yaratish",
        "AI Agentlar va Botlar", "aziz",
        Difficulty.INTERMEDIATE, False, "129000", False,
        [
            L("Python va API asoslari", "py", preview=True),
            L("LLM ni botga ulaymiz", "llm"),
            L("GPT bilan suhbat dvigateli", "gpt"),
        ],
    ),
    # ── Chatbot qurish yo'nalishi (loyihaviy, bepul flagman) ──────────────
    (
        "Chatbotlar qurish: noldan loyihagacha",
        "AI Agentlar va Botlar", "aziz",
        Difficulty.BEGINNER, True, "0", True,
        [
            L("Chatbot nima va qanday ishlaydi", "llm", preview=True),
            L("Intent va dialog mantig'i", "attn", preview=True),
            L("Suhbat dvigatelini ko'ramiz (GPT)", "gpt"),
            L("Python bilan birinchi bot", "py"),
        ],
    ),
    (
        "No-code chatbot: g'oyadan ishga",
        "AI Agentlar va Botlar", "madina",
        Difficulty.BEGINNER, True, "0", True,
        [
            L("No-code yondashuv nima", "llm", preview=True),
            L("Bloklar bilan mantiq qurish", "attn"),
            L("No-code dan kodga ko'prik", "py"),
        ],
    ),
    (
        "Telegram bot dasturlash (Python)",
        "AI Agentlar va Botlar", "jamshid",
        Difficulty.INTERMEDIATE, False, "129000", False,
        [
            L("BotFather va token olish", "py", preview=True),
            L("Xabarlarni qabul qilish va javob", "mosh"),
            L("LLM ni Telegramga ulaymiz", "llm"),
        ],
    ),
    (
        "LLM bilan suhbat boti (RAG asoslari)",
        "AI Agentlar va Botlar", "dilshod",
        Difficulty.ADVANCED, False, "179000", False,
        [
            L("Til modeli javob dvigateli sifatida", "llm", preview=True),
            L("Kontekst va xotira", "gpt"),
            L("Attention va kontekst oynasi", "attn"),
        ],
    ),
    (
        "Prompt engineering chatbotlar uchun",
        "AI Agentlar va Botlar", "madina",
        Difficulty.BEGINNER, True, "0", False,
        [
            L("Yaxshi prompt qanday yoziladi", "llm", preview=True),
            L("Rol va kontekst berish", "gpt"),
        ],
    ),
    # ── AI dasturlash (chatbot uchun asoslar) ────────────────────────────
    (
        "Python noldan: chatbot uchun",
        "AI dasturlash", "jamshid",
        Difficulty.BEGINNER, True, "0", False,
        [
            L("O'zgaruvchilar va shartlar", "py", preview=True),
            L("Funksiyalar va lug'atlar", "mosh"),
            L("API ga so'rov yuborish", "ml"),
        ],
    ),
    (
        "Chatbotni baholash va sifat nazorati",
        "AI Agentlar va Botlar", "madina",
        Difficulty.INTERMEDIATE, True, "0", False,
        [
            L("Botni qanday test qilamiz", "ml", preview=True),
            L("Intent aniqligi va fallback", "nn2"),
        ],
    ),
    (
        "AI yordamchi (assistant) qurish",
        "AI Agentlar va Botlar", "aziz",
        Difficulty.ADVANCED, False, "199000", True,
        [
            L("Assistant arxitekturasi", "gpt", preview=True),
            L("Avtograd va o'qitish jarayoni", "micrograd"),
            L("LLM ni vositalarga ulash", "llm"),
        ],
    ),
]

REVIEWS = [
    (5, "Ajoyib kurs! Neyron tarmoqlar nihoyat tushunarli bo'ldi."),
    (5, "Eng zo'r AI kursi. Amaliy va sodda tushuntirilgan."),
    (4, "Juda foydali, yana ko'proq misollar bo'lsa zo'r bo'lardi."),
    (5, "O'qituvchi zo'r tushuntiradi, sertifikat ham oldim. Rahmat!"),
]


class Command(BaseCommand):
    help = "Seed AI-focused categories, courses, lessons, users, payments and certificates."

    @transaction.atomic
    def handle(self, *args, **options):
        # ── Instructors ──────────────────────────────────────────────
        instructors = {}
        for key, (email, name, bio) in INSTRUCTORS.items():
            user, _ = User.objects.update_or_create(
                email=email,
                defaults={
                    "username": email.split("@")[0],
                    "full_name": name,
                    "bio": bio,
                    "is_staff": False,
                },
            )
            user.set_password("demo1234")
            user.save()
            instructors[key] = user

        # ── Demo student ─────────────────────────────────────────────
        student, _ = User.objects.update_or_create(
            email="demo@chatbot.academy",
            defaults={
                "username": "demo",
                "full_name": "Izzatillo Musayev",
                "bio": "AI ni o'rganayotgan talaba 🚀",
                "xp": 2480,
                "streak_days": 7,
            },
        )
        student.set_password("demo1234")
        student.save()

        # ── Categories ───────────────────────────────────────────────
        cats = {}
        for data in CATEGORIES:
            cat, _ = Category.objects.update_or_create(name=data["name"], defaults=data)
            cats[data["name"]] = cat

        # ── Courses + lessons ────────────────────────────────────────
        courses_by_title = {}
        for (
            title, cat_name, instr_key, diff, is_free, price, featured, lessons
        ) in COURSES:
            course, _ = Course.objects.update_or_create(
                title=title,
                defaults={
                    "category": cats[cat_name],
                    "instructor": instructors[instr_key],
                    "difficulty": diff,
                    "is_free": is_free,
                    "is_featured": featured,
                    "price": Decimal(price),
                    "trailer_youtube_id": lessons[0][1],
                    "description": (
                        f"{title} — sun'iy intellekt bo'yicha amaliy kurs. "
                        "Har bir dars video orqali, oddiy tilda, noldan "
                        "professional darajagacha. Kursni yakunlab sertifikat oling."
                    ),
                    "telegram_channel_link": "https://t.me/chatbotacademy",
                    "instagram_profile": "chatbot.academy",
                },
            )
            # Replace lessons cleanly to avoid stale ordering on re-seed.
            course.lessons.all().delete()
            for order, (l_title, vid, dur, preview) in enumerate(lessons, start=1):
                Lesson.objects.create(
                    course=course,
                    order=order,
                    title=l_title,
                    youtube_video_id=vid,
                    duration_seconds=dur,
                    is_preview=preview,
                    resources=[
                        {"label": "Slaydlar (PDF)", "url": "https://t.me/chatbotacademy"},
                        {"label": "Manba kodi (GitHub)", "url": "https://github.com"},
                    ],
                )
            courses_by_title[title] = course

            # Reviews from instructors on each other's courses + the student.
            reviewers = [student] + [
                u for k, u in instructors.items() if u != course.instructor
            ]
            for i, reviewer in enumerate(reviewers[:3]):
                rating, comment = REVIEWS[i % len(REVIEWS)]
                Review.objects.update_or_create(
                    course=course,
                    user=reviewer,
                    defaults={"rating": rating, "comment": comment},
                )

        # ── Demo student progress, payment & certificate ─────────────
        self._seed_student_state(student, courses_by_title)

        self.stdout.write(
            self.style.SUCCESS(
                f"Seeded {Category.objects.count()} categories, "
                f"{Course.objects.count()} courses, {Lesson.objects.count()} lessons, "
                f"{Certificate.objects.count()} certificates. "
                "Demo login: demo@chatbot.academy / demo1234"
            )
        )

    def _seed_student_state(self, student, courses):
        """Give the demo student a realistic mix: in-progress, completed, paid."""
        # 1) Free course, half done.
        intro = courses["Sun'iy intellektga kirish"]
        e1, _ = Enrollment.objects.get_or_create(user=student, course=intro)
        intro_lessons = list(intro.lessons.order_by("order"))
        e1.completed_lessons = [lsn.id for lsn in intro_lessons[:2]]
        e1.recalculate_progress()

        # 2) Free course, fully completed -> certificate.
        ml = courses["Machine Learning hammaga"]
        e2, _ = Enrollment.objects.get_or_create(user=student, course=ml)
        e2.completed_lessons = [lsn.id for lsn in ml.lessons.order_by("order")]
        e2.recalculate_progress()  # issues the certificate

        # 3) Paid course: completed payment unlocks it, a couple lessons watched.
        llm = courses["Katta til modellari (LLM) chuqur"]
        Payment.objects.get_or_create(
            user=student,
            course=llm,
            defaults={
                "amount": llm.price,
                "method": "card",
                "status": "completed",
                "transaction_id": "demo-seed-llm-0001",
                "paid_at": timezone.now(),
            },
        )
        e3, _ = Enrollment.objects.get_or_create(user=student, course=llm)
        llm_lessons = list(llm.lessons.order_by("order"))
        e3.completed_lessons = [lsn.id for lsn in llm_lessons[:1]]
        e3.recalculate_progress()
