@echo off
REM ChatBot Academy - backend serverni ishga tushirish (port 8013).
REM Ilova (login/register/kurslar) ishlashi uchun BU OYNA OCHIQ TURISHI KERAK.
cd /d "%~dp0backend"
echo ============================================
echo   ChatBot Academy API ishga tushyapti...
echo   http://127.0.0.1:8013/api/v1/
echo   Swagger: http://127.0.0.1:8013/api/docs/
echo   Demo: demo@chatbot.academy / demo1234
echo ============================================
echo   Yopish uchun: Ctrl+C
echo.
venv\Scripts\python.exe manage.py runserver 127.0.0.1:8013
pause
