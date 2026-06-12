@echo off
REM ChatBot Academy - Release APK build
REM Foydalanish:  build_apk.bat https://chatbot-academy-api.onrender.com/api/v1
REM Agar manzil berilmasa, Render'dagi standart API manzili ishlatiladi.
cd /d "%~dp0mobile"

set API=%1
if "%API%"=="" (
  set API=https://chatbot-academy-api.onrender.com/api/v1
  echo [!] API manzil berilmadi - standart Render manzili ishlatiladi.
  echo     Boshqa server uchun:  build_apk.bat https://sizning-api.onrender.com/api/v1
)

echo === ChatBot Academy: Release APK build ===
echo     API_BASE_URL=%API%
call flutter build apk --release --dart-define=API_BASE_URL=%API%
echo.
if exist "build\app\outputs\flutter-apk\app-release.apk" (
  echo APK tayyor: %~dp0mobile\build\app\outputs\flutter-apk\app-release.apk
) else (
  echo APK topilmadi - yuqoridagi xatolarni tekshiring.
)
pause
