@echo off
REM ChatBot Academy - hammasini bitta bosishda ishga tushirish:
REM   1) backend API (yangi oynada)   2) Flutter ilova (Chrome'da)
echo Backend yangi oynada ishga tushyapti...
start "ChatBot Academy API" cmd /k "cd /d "%~dp0backend" && venv\Scripts\python.exe manage.py runserver 127.0.0.1:8013"

echo Backend tayyor bo'lishini kutyapmiz (5s)...
timeout /t 5 /nobreak >nul

echo Flutter ilova Chrome'da ochilyapti...
cd /d "%~dp0mobile"
flutter run -d chrome
pause
