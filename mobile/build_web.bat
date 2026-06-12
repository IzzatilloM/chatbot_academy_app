@echo off
REM Build the Flutter web app pointed at your deployed backend.
REM Usage:  build_web.bat https://your-api.onrender.com/api/v1
set API=%1
if "%API%"=="" set API=http://127.0.0.1:8013/api/v1
echo Building web with API_BASE_URL=%API%
flutter build web --release --dart-define=API_BASE_URL=%API% --no-tree-shake-icons
echo.
echo Done. Deploy the folder:  build\web
