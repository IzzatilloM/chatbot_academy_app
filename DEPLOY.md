# ChatBot Academy — Deployment Guide (bepul hostlar)

Ikki qism bor: **backend** (Django REST API) va **frontend** (Flutter Web).
Ikkisini ham bepul hostlarga qo'yish mumkin.

```
[ Flutter Web ]  →  Netlify / Vercel / Cloudflare Pages / GitHub Pages   (statik)
       │  REST (JWT)
       ▼
[ Django API  ]  →  Render / Railway / PythonAnywhere                    (+ PostgreSQL)
```

---

## 1. Backend (Django) — Render.com (tavsiya etiladi)

Render bepul **web service + PostgreSQL** beradi va loyihada tayyor `render.yaml` bor.

1. Kodni GitHub repoga yuklang.
2. Render → **New → Blueprint** → reponi tanlang. `backend/render.yaml` avtomatik o'qiladi:
   - `chatbot-academy-api` (web service, free)
   - `chatbot-academy-db` (PostgreSQL, free)
3. Deploy tugagach `build.sh` o'zi: `collectstatic` + `migrate` + `seed_demo` ni bajaradi.
4. API manzili: `https://chatbot-academy-api.onrender.com`
   - Swagger: `/api/docs/`
   - Admin: `/admin/` (superuser: `python manage.py createsuperuser` yoki Shell'dan)

### Muhim env-larlar (Render → Environment)
| Key | Qiymat |
|-----|--------|
| `DJANGO_SETTINGS_MODULE` | `config.settings.production` |
| `SECRET_KEY` | (avtomatik generatsiya) |
| `ALLOWED_HOSTS` | `.onrender.com` (yoki domeningiz) |
| `DATABASE_URL` | (DB'dan avtomatik) |
| `CORS_ALLOW_ALL_ORIGINS` | `true` (yoki `CORS_ALLOWED_ORIGINS` ga web manzilingizni yozing) |
| `SECURE_SSL_REDIRECT` | `true` |

> **Qo'lda (Render'siz):** `Procfile` Railway/Heroku uchun ham tayyor.
> PythonAnywhere uchun: `pip install -r requirements.txt`, `migrate`, `seed_demo`,
> WSGI faylida `DJANGO_SETTINGS_MODULE=config.settings.production`.

---

## 2. Frontend (Flutter Web) — Netlify (tavsiya etiladi)

Flutter Web — bu oddiy statik fayllar (HTML/JS). Build qilib, papkani yuklash kifoya.

### a) Build qilish (backend manzilini ko'rsating)
```bash
cd mobile
flutter build web --release --dart-define=API_BASE_URL=https://chatbot-academy-api.onrender.com/api/v1
# yoki Windows'da:  build_web.bat https://chatbot-academy-api.onrender.com/api/v1
```
Natija: `mobile/build/web/` papkasi.

### b) Netlify'ga yuklash
- **Eng oson:** Netlify Drop (https://app.netlify.com/drop) — `build/web` papkasini sudrab tashlang.
- **CLI:** `npm i -g netlify-cli && netlify deploy --dir=build/web --prod`

`web/_redirects` fayli SPA marshrutlash uchun build ichiga ko'chiriladi (`/* /index.html 200`).

### Boshqa bepul hostlar
| Host | Buyruq / usul |
|------|---------------|
| **Vercel** | `vercel --prod` (root: `mobile/build/web`) |
| **Cloudflare Pages** | papkani ulang, output dir: `build/web` |
| **GitHub Pages** | `build/web` ni `gh-pages` branchga push qiling |
| **Firebase Hosting** | `firebase init hosting` (public: `build/web`) → `firebase deploy` |

> **Eslatma:** build qilishdan oldin `--dart-define=API_BASE_URL=...` ni to'g'ri
> bering — aks holda ilova `127.0.0.1:8013` (lokal) ga ulanadi.

---

## 2.1. Android APK build

Telefon `127.0.0.1` (kompyuterdagi lokal server) ga ulana olmaydi, shuning
uchun APK **faqat deploy qilingan backend bilan** ishlaydi:

```bash
# Avval backend'ni Render'ga deploy qiling (1-bo'lim), keyin:
build_apk.bat https://chatbot-academy-api.onrender.com/api/v1
```

Natija: `mobile/build/app/outputs/flutter-apk/app-release.apk`

> Agar APK'ni lokal backend bilan sinamoqchi bo'lsangiz: kompyuter va telefon
> bitta Wi-Fi'da bo'lsin, server `python manage.py runserver 0.0.0.0:8013`
> bilan ishga tushsin va build'da kompyuterning LAN IP'sini bering:
> `build_apk.bat http://192.168.X.X:8013/api/v1`

---

## 3. Tekshirish ro'yxati (deploydan keyin)
- [ ] `https://<api>/api/docs/` ochiladi (Swagger).
- [ ] Web ilovaga kiriladi: **demo@chatbot.academy / demo1234**.
- [ ] Kurslar va YouTube darslar ko'rinadi.
- [ ] Pullik kurs **qulflangan**, to'lovdan keyin ochiladi.
- [ ] Kurs 100% tugagach **sertifikat** "Sertifikatlarim"da paydo bo'ladi.

## Demo hisoblar (seed_demo)
- Talaba: `demo@chatbot.academy` / `demo1234`
- O'qituvchilar: `aziz@`, `dilshod@`, `madina@`, `jamshid@chatbot.academy` / `demo1234`
