# 🤖 ChatBot Academy

Sun'iy intellektni o'rgatuvchi professional ta'lim platformasi.
**Flutter (mobil/web)** + **Django REST API** monorepo. Video darslar (YouTube),
pullik kurslar (to'lov darvozasi), yakunlash sertifikatlari va gamifikatsiya.

```
Chatbot Academy/
├── backend/   # Django 5.1 + DRF + JWT  (REST API)
└── mobile/    # Flutter 3.x  (Clean Architecture + BLoC)
```

> Bepul hostga qo'yish bo'yicha: **[DEPLOY.md](DEPLOY.md)** ga qarang.

---

## 🎨 Design system

| Token | Value |
|------|-------|
| Background | `#0D0D1A` |
| Surface | `#1A1A2E` |
| Primary | `#6C63FF` |
| Secondary (pink) | `#FF6584` |
| Accent (green) | `#43E97B` |
| Fonts | Poppins (heading), Inter (body), JetBrains Mono (code) |

Style: **dark-first glassmorphism**. All tokens live in
`mobile/lib/core/theme/`.

---

## 🚀 Backend — ishga tushirish

```bash
cd backend
python -m venv venv
venv\Scripts\activate            # Windows
pip install -r requirements.txt
python manage.py migrate
python manage.py seed_demo       # demo kurslar + foydalanuvchi
python manage.py runserver 8013
```

- API: <http://127.0.0.1:8013/api/v1/>
- Swagger: <http://127.0.0.1:8013/api/docs/>
- Demo login: `demo@chatbot.academy` / `demo1234`
- Tests: `python manage.py test`  → **17 passing**

### Asosiy endpointlar
| Method | Path | Tavsif |
|--------|------|--------|
| POST | `/auth/register/` | Ro'yxatdan o'tish |
| POST | `/auth/login/` | JWT token + profil (+ stats) |
| POST | `/auth/token/refresh/` | Token yangilash |
| GET/PATCH | `/auth/me/` | Joriy foydalanuvchi (profilni tahrirlash) |
| GET | `/courses/` | Kurslar (filter/search) |
| GET | `/courses/{slug}/` | Kurs tafsiloti + darslar (qulflanish bilan) |
| POST | `/courses/{slug}/enroll/` | Kursga yozilish (pullik → 402) |
| POST | `/courses/{slug}/checkout/` | To'lov (kursni ochadi) |
| POST | `/courses/{slug}/progress/` | Darsni belgilash (100% → sertifikat) |
| POST | `/courses/{slug}/review/` | Sharh qoldirish |
| GET | `/courses/enrollments/` | Mening kurslarim (progress) |
| GET | `/courses/certificates/` | Mening sertifikatlarim |
| GET | `/courses/payments/` | To'lovlar tarixi |

**To'lov darvozasi:** pullik kursda faqat `is_preview` darslari ochiq; qolganlari
backend tomonidan qulflanadi (video ID berilmaydi) — to'lovsiz ko'rib bo'lmaydi.

---

## 📱 Mobile — ishga tushirish

```bash
cd mobile
flutter pub get
flutter run -d chrome           # web preview
# yoki
flutter run                     # ulangan qurilma / emulyator
```

Boshqa API manzili uchun:
```bash
flutter run --dart-define=API_BASE_URL=https://api.chatbot.academy/api/v1
```

### Arxitektura (Clean Architecture)
```
lib/
├── core/         # theme, widgets, network, constants
├── data/         # models, datasources, repositories
├── presentation/ # cubits, pages, widgets, routes
└── injection/    # get_it service locator
```

---

## ✅ Holat (progress) — TUGALLANGAN

- [x] Backend: custom email User + JWT, courses, **Payment + Certificate**, profil statistikasi
- [x] AI kurslar katalogi (real YouTube darslar: 3Blue1Brown, Karpathy, freeCodeCamp...)
- [x] To'lov darvozasi — pullik kurs to'lovsiz ochilmaydi
- [x] 100% yakunlaganda avtomatik **sertifikat**
- [x] Design system + reusable widgets
- [x] **Auth**: splash / onboarding / login / register (+ token storage, refresh)
- [x] **Home** (hero, mashhur kurslar, real statistika)
- [x] **Kurslar katalogi** (kategoriya filtri + qidiruv)
- [x] **Kurs tafsiloti** (dastur, o'qituvchi, sharhlar, narx/yozilish CTA)
- [x] **Lesson player** (web-safe YouTube iframe, darsni belgilash, playlist)
- [x] **Checkout** (Payme/Click/Karta — mock to'lov, kursni ochadi)
- [x] **Progress** (mening kurslarim, davom etish, yakunlangan)
- [x] **Profil** (level/XP, statistika grid, sozlamalar, tahrirlash)
- [x] **Sertifikatlarim** + professional sertifikat ko'rinishi (ulashish)
- [x] **Jamoa** (reyting + ijtimoiy kanallar)

> **Deploy:** `backend/` → Render (`render.yaml`, free PostgreSQL),
> `mobile/` → Netlify/Vercel statik. To'liq: **[DEPLOY.md](DEPLOY.md)**.
