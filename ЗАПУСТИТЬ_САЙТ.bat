@echo off
chcp 65001 >nul

echo.
echo ═══════════════════════════════════════════════════════════
echo   БЫСТРЫЙ ЗАПУСК ОПРОСНИКА
echo ═══════════════════════════════════════════════════════════
echo.
echo   Запуск сервера...
echo.

cd /d "%~dp0publish"
start "" "ЗАПУСК.bat"

timeout /t 3 /nobreak >nul

echo   Открытие браузера...
start http://localhost:5190

echo.
echo   ✓ Опросник запущен!
echo   ✓ Браузер открыт!
echo.
echo   Адрес: http://localhost:5190
echo.
