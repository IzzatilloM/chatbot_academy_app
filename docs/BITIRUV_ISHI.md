# Chatbotlarni yaratish bo'yicha ta'lim resursini ishlab chiqish

**Bitiruv malakaviy ishi uchun ilmiy-uslubiy material**

Resurs nomi: **ChatBot Academy** — loyihaviy (project-based), adaptiv ta'lim platformasi.
Texnologiyalar: Flutter (mobil/web) + Django REST API. Til: o'zbek.

> Ushbu hujjatdagi barcha yangiliklar real ishlaydigan dasturiy tizimda
> amalga oshirilgan: adaptiv AI-tyutor, botni avtomatik baholovchi chatbot va
> "no-code → kod" ko'prigi. Ya'ni ish nafaqat nazariy, balki amaliy
> isbotlangan (working prototype).

---

## 1. Loyihaning dolzarbligi (aktualligi)

So'nggi yillarda sun'iy intellekt va suhbat agentlari (chatbotlar) ta'lim,
biznes va davlat xizmatlarining ajralmas qismiga aylandi. O'zbekistonda
raqamli iqtisodiyotni rivojlantirish strategiyasi doirasida IT-ta'limga
talab keskin oshdi. Biroq chatbot qurishni **o'zbek tilida, loyihaviy va
o'rganuvchiga moslashadigan** tarzda o'rgatadigan tizimli ta'lim resurslari
deyarli yo'q. Mavjud kurslar ko'pincha ingliz tilida, nazariy va statik —
o'rganuvchi passiv tinglovchi bo'lib qoladi, real ishlaydigan mahsulot
qurmaydi. Ushbu loyiha shu bo'shliqni uchta ilmiy yangilik orqali to'ldiradi.

**1-yangilik. Resurs ichiga o'rnatilgan adaptiv AI-tyutor (meta-o'qitish).**
Chatbot qurishni o'rganishning eng tabiiy usuli — buni chatbot bilan
o'rganishdir ("learning by teaching machine"). Konstruktivizm va Vygotskiyning
"yaqin rivojlanish zonasi" (ZPD) nazariyasiga ko'ra, o'qitish o'rganuvchining
joriy darajasiga moslashganda eng samarali bo'ladi. An'anaviy video kurs har
bir o'rganuvchiga bir xil tezlikda materialn beradi; bizning AI-tyutor esa
o'rganuvchining savollari va xatti-harakatidan darajani aniqlab (boshlang'ich /
o'rta / yuqori), tushuntirish chuqurligini avtomatik moslaydi. Bu — shaxsiy
repetitor effektini ommaviy resursda qayta yaratish imkoni. Tadqiqotlar
(Bloom, "2 sigma muammosi", 1984) shaxsiy mentor o'qitishni o'rtacha 2
standart og'ishga yaxshilashini ko'rsatadi — adaptiv AI-tyutor aynan shu
samarani arzonlashtiradi.

**2-yangilik. "Chatbot chatbotni baholaydi" — avtomatik baholovchi agent.**
Loyihaviy ta'limda eng katta muammo — o'nlab o'quvchi qurgan loyihani sifatli,
tez va xolis baholash. Inson-o'qituvchi buni qo'lda qilsa, sekin va
sub'yektiv bo'ladi. Bizning tizim o'rganuvchi qurgan botni **avtomatik test
to'plami** orqali sinaydi va shaffof 100 ballik mezon (rubrika) bo'yicha
baholaydi: intent aniqligi, javob sifati, fallback ishlashi va h.k. Natija
**reproduktiv** (bir xil bot doim bir xil ball oladi) — bu baholashni ilmiy
asoslangan va adolatli qiladi. Bu yondashuv dasturlash ta'limidagi "avtomatik
grader" (masalan, unit-test asosidagi baholash) g'oyasini suhbat agentlariga
ko'chiradi.

**3-yangilik. "No-code → kod" ko'prigi.**
Yangi boshlovchilar uchun kod yozish to'siq bo'ladi; faqat no-code'da qolish
esa chuqur tushunchani bermaydi. Biz bitta loyihani **ikki ko'rinishda** —
avval vizual bloklar (no-code), keyin xuddi shu mantiqni haqiqiy Python +
Telegram API kodida — ko'rsatamiz. Ikkalasi bitta manbadan (intentlar)
generatsiya qilingani uchun o'rganuvchi "blok" va "kod" o'rtasidagi bog'liqni
to'g'ridan-to'g'ri ko'radi. Bu kognitiv yuklamani kamaytiradi (Sweller,
Cognitive Load Theory) va "scaffolding"ni amalga oshiradi: o'rganuvchi
qulaylikdan murakkablikka bosqichma-bosqich o'tadi. Bundan tashqari, barcha
loyihalar **mahalliy (O'zbekiston) kontekstida** — online do'kon, klinika,
abituriyent yordamchisi va h.k. — bu motivatsiya va amaliy qiymatni oshiradi.

**Xulosa.** Uchala yangilik birgalikda ta'lim resursini *statik kontentdan*
*adaptiv, o'lchanadigan va amaliy* tizimga aylantiradi. Bu O'zbekistonda
o'zbek tilidagi EdTech kontentini va IT-kadrlar tayyorlashni rivojlantirishga
xizmat qiladigan dolzarb ilmiy-amaliy ish.

---

## 2. Resursning to'liq tuzilmasi

Resurs **loyihaviy yondashuv** asosida qurilgan: har bir modul aniq o'quv
natijalari (learning outcomes) bilan yakunlanadi va o'rganuvchi real ishlaydigan
mahsulot quradi. Quyida modullar, ularning o'quv natijalari va taxminiy
davomiyligi keltirilgan.

| № | Modul | O'quv natijalari (o'rganuvchi qodir bo'ladi) | Davomiyligi |
|---|-------|----------------------------------------------|-------------|
| 0 | **Kirish: chatbotlar dunyosi** | Chatbot turlarini (rule-based, NLU, LLM) farqlash; qo'llanish sohalarini sanab berish | 1 soat |
| 1 | **Suhbat mantig'i asoslari** | Intent, pattern, javob va fallback tushunchalarini izohlash; oddiy dialog daraxtini chizish | 2 soat |
| 2 | **No-code'da birinchi bot** | AI Lab'da andoza tanlash, intentlarni tahrirlash va botni jonli sinab ko'rish | 3 soat |
| 3 | **Botni baholash va sifat** | Baholovchi chatbotdan foydalanish; intent aniqligi va fallbackni yaxshilash; 90+ ball olish | 2 soat |
| 4 | **No-code → kod ko'prigi** | Vizual mantiqni Python kodi bilan bog'lash; generatsiya qilingan `bot.py`ni o'qish | 2 soat |
| 5 | **Python asoslari (chatbot uchun)** | O'zgaruvchi, shart, funksiya, lug'at (dict) bilan ishlash | 4 soat |
| 6 | **Telegram bot dasturlash** | BotFather'dan token olish; xabarlarni qabul qilish va javob berish; botni serverga ulash | 4 soat |
| 7 | **API integratsiyasi** | REST API'ga so'rov yuborish; tashqi xizmat (ob-havo, narx) javobini botga ulash | 3 soat |
| 8 | **LLM bilan kuchaytirilgan bot** | Til modelini javob dvigateli sifatida ishlatish; prompt va kontekst boshqaruvi | 4 soat |
| 9 | **Yakuniy loyiha (Capstone)** | Mahalliy muammoni hal qiluvchi to'liq botni mustaqil qurish, baholatish va himoya qilish | 6 soat |

**Jami:** ~31 soat (8–10 haftalik o'quv kursi). Har bir modul: qisqa video
(YouTube'ga ulangan) + AI-tyutor bilan amaliyot + baholovchi chatbot orqali
o'z-o'zini tekshirish. Adaptivlik: o'rganuvchi 3-modulda 90+ ball olsa, tizim
uni 5–6 modullarning chuqurroq topshiriqlariga yo'naltiradi; qiynalsa,
qo'shimcha amaliyot va soddalashtirilgan tushuntirishlar beriladi.

---

## 3. AI-tyutorning ishlash mantig'i

AI-tyutor — resurs ichiga o'rnatilgan, o'zbek tilida suhbatlashuvchi va
o'rganuvchi darajasiga moslashuvchi agent. U ikki qatlamda ishlaydi:

1. **Bilimlar bazasi (knowledge base) qatlami** — har doim, internet/LLM'siz
   ham ishlaydi. Chatbot qurishning asosiy mavzulari (intent, fallback,
   Telegram, Python, API, no-code, LLM) har biri **uch chuqurlikda** —
   boshlang'ich, o'rta, yuqori — yozilgan.
2. **LLM qatlami (ixtiyoriy)** — `ANTHROPIC_API_KEY` sozlangan bo'lsa, Claude
   modeli bilim bazasidagi javobni o'rganuvchi darajasiga moslab, tabiiy tilda
   qayta ifodalaydi.

### 3.1. Adaptatsiya qanday amalga oshadi

Har bir suhbat (`TutorThread`) `level` (daraja) maydoniga ega. Daraja
o'rganuvchining XP (tajriba ballari) asosida boshlanadi, so'ng har bir xabardan
keyin **avtomatik moslanadi**:

- Agar o'rganuvchi *"tushunmadim", "sodda qilib", "qiyin", "yana", "misol"*
  kabi signallar bersa → daraja **pasayadi** (tushuntirish soddalashadi).
- Agar o'rganuvchi *"webhook", "fine-tuning", "embedding", "regex", "RAG",
  "arxitektura"* kabi ilg'or atamalardan foydalansa → daraja **ko'tariladi**
  (tushuntirish chuqurlashadi).

Daraja keyingi javobning chuqurligini boshqaradi. Bu — sodda, ammo shaffof va
izohlanadigan adaptatsiya mexanizmi (qora quti emas).

### 3.2. Promptlar bilan ishlash (LLM qatlami)

LLM qatlamida tizimli (system) prompt darajaga qarab dinamik quriladi:

**System prompt asosi:**
```
Sen 'Chatbot Academy' ta'lim ilovasining AI-tyutorisan. Faqat o'zbek tilida,
do'stona va rag'batlantiruvchi ohangda javob ber. Mavzu: chatbot qurish
(intent, dialog, Telegram, Python, API, no-code, LLM). <DARAJA YO'RIQNOMASI>
Javobni qisqa (3-6 jumla) saqla. Agar berilgan 'manba' bo'lsa, unga tayan.
```

**Darajaga qarab qo'shiladigan yo'riqnoma:**
- *Boshlang'ich:* "Juda sodda tilda, kundalik misollar bilan, texnik jargon'siz tushuntir."
- *O'rta:* "O'rta darajada, amaliy misol va kichik kod parchasi bilan tushuntir."
- *Yuqori:* "Chuqur, texnik aniq, eng yaxshi amaliyot (best practice) bilan tushuntir."

Bundan tashqari, bilimlar bazasidan topilgan tegishli parcha promptga
**"[Manba]"** sifatida qo'shiladi (grounding/RAG usuli) — bu modelning
"to'qib chiqarish" (hallucination) ehtimolini kamaytiradi va javoblarni kurs
mazmuniga bog'laydi. Suhbatning oxirgi 6 ta xabari kontekst sifatida uzatiladi
(suhbat xotirasi).

### 3.3. Ishlash sxemasi

```
O'rganuvchi xabari
      │
      ▼
[1] Darajani moslash (signal tahlili)  ──► level: beginner/intermediate/advanced
      │
      ▼
[2] Bilimlar bazasidan mavzuni topish (intent-matcher)
      │
      ├──► LLM yoqilgan?  ── ha ──► [3a] Claude: system(level) + manba + tarix ──► javob
      │                   ── yo'q ─► [3b] Bilimlar bazasidagi (level) javob
      ▼
[4] Javob + keyingi savol-takliflar (suggestions) + yangilangan daraja
```

Har bir javob bilan birga darajaga mos **savol-takliflar** beriladi (masalan,
yuqori darajada: "Webhook vs polling farqi?", "Confidence threshold qanday
tanlanadi?") — bu o'rganuvchini keyingi qadamga yo'naltiradi.

---

## 4. "Chatbot baholaydi" tizimining ishlash sxemasi

Baholovchi chatbot — o'rganuvchi qurgan botni avtomatik test qilib, shaffof
mezon bo'yicha ball va fikr-mulohaza beradigan agent. Asosiy tamoyil:
**reproduktivlik** — bir xil bot va bir xil test to'plami doim bir xil natija
beradi, demak baholash adolatli va ilmiy asoslangan.

### 4.1. Qanday test qiladi

Har bir loyiha andozasi bilan birga **test to'plami** (test suite) keladi —
foydalanuvchi yozishi mumkin bo'lgan real iboralar va kutilgan natijalar:

```json
[
  {"input": "soat nechigacha ishlaysiz", "expect_intent": "ish_vaqti", "must_include": ["21"]},
  {"input": "payme bilan to'lasam bo'ladimi", "expect_intent": "tolov", "must_include": ["Payme"]},
  {"input": "bugun ob-havo qanday", "expect_intent": null, "must_include": []}
]
```

Baholovchi har bir test xabarini o'rganuvchining boti dvigatelidan o'tkazadi:
bot qaysi intentni tanladi, qanday javob berdi — yozib boradi (transcript).
`expect_intent: null` bo'lgan holatlar — **begona savollar**; bot ularni
to'g'ri rad etishi (fallback berishi) kerak.

### 4.2. Baholash mezonlari (100 ballik rubrika)

| Mezon | Ball | Nimani o'lchaydi |
|-------|------|------------------|
| **Intent aniqligi** | 40 | Bot test savolini to'g'ri intentга bog'laganmi (matched == expected) |
| **Javob sifati** | 25 | Javobda kerakli kalit so'zlar (must_include) bormi |
| **Majburiy intentlar** | 15 | Andozaning shart bo'lgan intentlari to'liq (pattern + javob) aniqlanganmi |
| **Fallback (begona savol)** | 10 | Begona savollar to'g'ri rad etilganmi |
| **Mustahkamlik** | 10 | Har intentda kamida 2 pattern va 1 javob bormi |

Yakuniy ball ushbu mezonlarning vaznli yig'indisi (0–100), unga harf bahosi
beriladi: **A** (≥90), **B** (≥80), **C** (≥70), **D** (≥60), **F** (<60).

### 4.3. Fikr-mulohaza (feedback)

Baholash faqat ball emas — **amaliy maslahat** ham beradi. Tizim qaysi
testlar yiqilganini aniqlab, aniq tavsiyalar yozadi, masalan:

- *"qabulga qanday yozilsam bo'ladi" — kutilgan: 'navbat', bot tushundi:
  'fallback'. Patternlarni boyiting."*
- *"Quyidagi majburiy intentlar to'liq emas: tolov. Pattern va javob qo'shing."*

`ANTHROPIC_API_KEY` sozlangan bo'lsa, raqamli baho ustiga **sifatiy AI
tahlili** (2-3 jumla rag'batlantiruvchi izoh) qo'shiladi — lekin ball hech
qachon LLM'ga bog'liq emas (faqat deterministik mezon). Bu baholashni ham
foydali, ham ishonchli qiladi.

### 4.4. Pedagogik effekt

Andozalardan klonlangan boshlang'ich bot ataylab ~92% ball oladi (1 ta test
yiqiladi) — masalan, *"berasizmi"* va *"berasizlarmi"* kabi qo'shimcha
variantlari qoplanmagan. Shu "kamchilik" o'rganuvchiga **aniq vazifa** beradi:
patternlarni boyitib, 92 → 100 ballga ko'tarish. Bu — baholovchini shunchaki
nazoratchi emas, **o'qituvchi-murabbiy** qiladi.

---

## 5. "No-code → kod" ko'prigi: aniq misol

Quyida **online do'kon yordamchisi** boti — bitta loyihaning ikkala
ko'rinishi keltirilgan. Ikkalasi ham tizimda bitta manbadan (intentlar
ro'yxati) generatsiya qilinadi, shuning uchun mantiq aynan bir xil.

### 5.1. No-code ko'rinishi (vizual bloklar)

O'rganuvchi AI Lab'da quyidagi bloklarni ko'radi va surib tahrirlaydi:

```
┌──────────────────────────────────────────────┐
│ ⚡ Salomlashish                                │
│ AGAR foydalanuvchi yozsa:                      │
│   [salom] [assalomu alaykum] [hi] [hello]      │
│ ↳ JAVOB BER:                                   │
│   • Assalomu alaykum! Online do'konimizga      │
│     xush kelibsiz. Sizga qanday yordam beray?  │
└──────────────────────────────────────────────┘
┌──────────────────────────────────────────────┐
│ ⚡ Ish vaqti                                    │
│ AGAR: [ish vaqti] [qachon ochiq]               │
│       [soat nechigacha] [ishlaysizlarmi]       │
│ ↳ JAVOB: Biz har kuni 9:00 dan 21:00 gacha...  │
└──────────────────────────────────────────────┘
   ... (yetkazib berish, to'lov, manzil) ...
┌──────────────────────────────────────────────┐
│ ❓ Tushunmasa (fallback):                       │
│   Kechirasiz, tushunmadim. Ish vaqti,          │
│   yetkazib berish, to'lov yoki manzil haqida...│
└──────────────────────────────────────────────┘
```

### 5.2. Kod ko'rinishi (haqiqiy Python + Telegram API)

Xuddi shu bot ilova tomonidan quyidagi **ishlaydigan** Python kodiga
aylantiriladi (qisqartirilgan):

```python
"""Online do'kon yordamchisi — Chatbot Academy.
No-code loyihangizning HAQIQIY Python + Telegram API ko'rinishi.
O'rnatish: pip install requests   |   Token: @BotFather -> /newbot
"""
import re, time, zlib
import requests

TOKEN = "BU_YERGA_BOTFATHER_TOKENINGIZ"
API = f"https://api.telegram.org/bot{TOKEN}"

INTENTS = [
    {"name": "salom",
     "patterns": ["salom", "assalomu alaykum", "hi", "hello"],
     "responses": ["Assalomu alaykum! Online do'konimizga xush kelibsiz..."]},
    {"name": "ish_vaqti",
     "patterns": ["ish vaqti", "qachon ochiq", "soat nechigacha"],
     "responses": ["Biz har kuni 9:00 dan 21:00 gacha ishlaymiz..."]},
    # ... yetkazib_berish, tolov, manzil ...
]
FALLBACK = "Kechirasiz, tushunmadim. Ish vaqti, yetkazib berish, ..."

def normalize(text):
    text = (text or "").lower().strip()
    text = re.sub(r"[^\w\s']", " ", text)
    return re.sub(r"\s+", " ", text).strip()

def score(message, intent):
    msg_tokens = normalize(message).split()
    best = 0.0
    for pattern in intent["patterns"]:
        pat_tokens = normalize(pattern).split()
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
    requests.post(f"{API}/sendMessage", json={"chat_id": chat_id, "text": text})

def main():
    offset = None
    while True:
        resp = requests.get(f"{API}/getUpdates",
                            params={"offset": offset, "timeout": 30}).json()
        for update in resp.get("result", []):
            offset = update["update_id"] + 1
            m = update.get("message", {})
            if m.get("text") and m.get("chat"):
                send(m["chat"]["id"], reply(m["text"]))

if __name__ == "__main__":
    main()
```

### 5.3. Ko'prikning ahamiyati

O'rganuvchi `salom` blokidagi patternlar to'g'ridan-to'g'ri kodning
`INTENTS` ro'yxatidagi `"patterns"` ekanini ko'radi. "Blok" va "kod"
o'rtasidagi bog'liq aniq bo'lgani uchun, no-code bilan ishonch orttirgan
o'rganuvchi kodga qo'rqmasdan o'tadi. Ilovada kod **"Nusxalash"** tugmasi
bilan beriladi — o'rganuvchi uni o'z kompyuterida `python bot.py` bilan
ishga tushirib, haqiqiy Telegram botini olishi mumkin.

---

## 6. Mahalliy kontekstli amaliy loyiha g'oyalari

Resursda **5 ta tayyor loyiha andozasi** mavjud — har biri O'zbekiston
sharoitidagi real muammoni hal qiladi. Har bir andoza intentlar, test to'plami,
no-code bloklari va Python kodi bilan to'liq jihozlangan.

| № | Loyiha | Muammo (mahalliy kontekst) | Asosiy intentlar | Daraja |
|---|--------|----------------------------|------------------|--------|
| 1 | **Online do'kon yordamchisi** | Telegram orqali savdo keng tarqalgan; kichik do'kon mijozlarga qo'lda ulgurmaydi | ish vaqti, yetkazib berish, to'lov, manzil | Boshlang'ich |
| 2 | **Klinika qabul boti** | Xususiy klinikalar kuniga ko'p bir xil qo'ng'iroq oladi; administrator yuki katta | shifokorlar, navbat, narx, ish vaqti | Boshlang'ich |
| 3 | **Abituriyent yordamchisi** | Qabul mavsumida universitetga minglab bir xil savol keladi | hujjatlar, yo'nalishlar, kontrakt, imtihon sanasi | O'rta |
| 4 | **Restoran/yetkazib berish boti** | Taom yetkazib berish bozori tez o'smoqda; arzon buyurtma kanali kerak | menyu, yetkazib berish, ish vaqti, buyurtma | Boshlang'ich |
| 5 | **Kommunal murojaat boti** | Aholi suv/elektr/gaz muammolari bilan tez murojaat qiladi; murojaatni turkumlash kerak | suv, elektr, gaz, murojaat qoldirish | O'rta |

**Qo'shimcha g'oyalar (capstone uchun):** mahalla yo'riqnoma boti, taksi/dostavka
narx kalkulyatori boti, til o'rganish (ingliz/rus) mashq boti, davlat xizmatlari
(soliq, ERP) FAQ boti, fermer uchun ob-havo va bozor narxi boti.

Har bir loyiha "muammo → no-code yechim → kod → baholash" tsiklidan o'tadi, bu
esa o'rganuvchini real mahsulot yaratuvchi sifatida tayyorlaydi.

---

## 7. Ilmiy ishga mos kirish qismi

### 7.1. Muammoning qo'yilishi

Sun'iy intellekt va chatbot texnologiyalariga talab ortib borayotgan bir
paytda, O'zbekistonda bu sohani **o'zbek tilida, amaliy va o'rganuvchiga
moslashgan** tarzda o'rgatadigan ta'lim resurslari yetishmaydi. Mavjud
resurslarning kamchiliklari:

1. **Tilga oid to'siq** — kontentning aksariyati ingliz tilida; bu boshlovchilar
   uchun jiddiy to'siq.
2. **Passivlik va statiklik** — video kurslar bir xil tezlikda, individual
   ehtiyojni hisobga olmaydi; o'rganuvchi real loyiha qurmaydi.
3. **Baholash muammosi** — loyihaviy ta'limda o'quvchi ishini tez, xolis va
   tizimli baholash mexanizmi yo'q.
4. **No-code va kod uzilishi** — boshlovchi no-code'da qoladi yoki kodning
   murakkabligidan cho'chiydi; ikkalasi orasidagi ko'prik ko'rsatilmaydi.

### 7.2. Tadqiqotning maqsadi

O'zbek tilida, loyihaviy va adaptiv tarzda chatbot qurishni o'rgatadigan,
o'rganuvchining real ishlaydigan mahsulot yaratishini ta'minlaydigan ta'lim
resursini (ChatBot Academy) ishlab chiqish va uning samaradorligini
oshiruvchi uchta innovatsion komponentni amalga oshirish.

### 7.3. Tadqiqotning vazifalari

1. Chatbot qurish bo'yicha mavjud ta'lim resurslari va metodikalarini tahlil
   qilish, ularning kamchiliklarini aniqlash.
2. Loyihaviy va adaptiv ta'lim tamoyillariga asoslangan resurs tuzilmasini
   (modullar, o'quv natijalari) ishlab chiqish.
3. O'rganuvchi darajasiga moslashuvchi, o'zbek tilidagi AI-tyutorni loyihalash
   va dasturiy amalga oshirish.
4. O'rganuvchi qurgan botni avtomatik, reproduktiv tarzda baholaydigan
   "baholovchi chatbot" tizimini (mezonlar/rubrika bilan) ishlab chiqish.
5. Bitta loyihani no-code va kod ko'rinishida sinxron ko'rsatuvchi
   "no-code → kod" ko'prigini amalga oshirish.
6. Mahalliy (O'zbekiston) kontekstidagi amaliy loyiha andozalarini yaratish.
7. Tizimni dasturiy ravishda ishlab chiqish (Flutter + Django), sinovdan
   o'tkazish va natijalarni baholash.

### 7.4. Tadqiqot ob'yekti va predmeti

- **Ob'yekt:** chatbot qurishni o'rgatish jarayoni va elektron ta'lim resursi.
- **Predmet:** adaptiv AI-tyutor, avtomatik baholovchi agent va no-code→kod
  ko'prigi yordamida o'qitish samaradorligini oshirish usullari.

### 7.5. Ilmiy yangiligi

Tadqiqotning ilmiy yangiligi quyidagilardan iborat:

1. **Meta-o'qitish modeli:** chatbot qurishni resurs ichiga o'rnatilgan,
   o'rganuvchi darajasiga avtomatik moslashuvchi o'zbek tilidagi suhbat-agent
   (AI-tyutor) yordamida o'rgatish metodikasi taklif etildi va amalga oshirildi.
2. **Avtomatik, reproduktiv baholash:** o'rganuvchi qurgan suhbat agentini
   shaffof 100 ballik mezon va test to'plami orqali baholaydigan "chatbot
   baholaydi" mexanizmi ishlab chiqildi (LLM'siz ham ishlaydigan deterministik
   yadro + ixtiyoriy sifatiy AI tahlili).
3. **No-code → kod ko'prigi:** bitta manbadan (intentlar) ham vizual bloklar,
   ham haqiqiy Python+API kodini sinxron generatsiya qiluvchi va shu orqali
   kognitiv yuklamani kamaytiruvchi pedagogik vosita yaratildi.
4. **Mahalliylashtirish:** barcha o'quv loyihalari O'zbekiston ijtimoiy-iqtisodiy
   konteksti (online savdo, tibbiyot, ta'lim, kommunal xizmat) asosida
   ishlab chiqildi.

### 7.6. Amaliy ahamiyati

Resurs O'zbekiston oliy va o'rta-maxsus ta'lim muassasalarida, IT-kurslarda va
mustaqil o'rganuvchilar uchun qo'llanilishi mumkin. U o'zbek tilidagi EdTech
kontentini boyitadi, IT-kadrlar tayyorlashni tezlashtiradi va loyihaviy ta'lim
metodikasini avtomatlashtirish bo'yicha boshqa fanlarga ham namuna bo'ladi.

### 7.7. Tadqiqot metodlari

Adabiyotlar tahlili; pedagogik loyihalash (instructional design — ADDIE
modeli); dasturiy injiniring (Agile); tizimni sinovdan o'tkazish (avtomatik
testlar, end-to-end sinov); qiyosiy tahlil.

---

## Ilova: tizimning texnik amalga oshirilishi (qisqacha)

| Komponent | Texnologiya | Holati |
|-----------|-------------|--------|
| Backend API | Django 5.1 + DRF + JWT | ✅ ishlaydi (30 avtomatik test) |
| AI-tyutor | Bilimlar bazasi + Claude API (ixtiyoriy) | ✅ adaptiv, o'zbek tilida |
| Baholovchi chatbot | Deterministik rubrika + test-suite | ✅ reproduktiv, 100 ballik |
| No-code→kod | Intent → Python+Telegram generator | ✅ ishlaydigan kod |
| Mobil/web ilova | Flutter 3 (BLoC, Clean Architecture) | ✅ AI Lab moduli bilan |
| Kontent | 17 kurs (YouTube), 5 loyiha andozasi | ✅ |

> Demo: `demo@chatbot.academy` / `demo1234`. AI Lab → andoza tanlash → no-code
> tahrirlash → jonli sinov → "Botni baholash" → Python kodi.
