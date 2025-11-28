@echo off
chcp 65001 >nul
title Удаление автозапуска опросника
color 0C

echo ========================================
echo    Удаление автозапуска
echo ========================================
echo.

set "STARTUP_FOLDER=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
set "SHORTCUT_PATH=%STARTUP_FOLDER%\Опросник.lnk"

if exist "%SHORTCUT_PATH%" (
    del "%SHORTCUT_PATH%"
    echo ✓ Автозапуск успешно удален!
) else (
    echo ℹ Автозапуск не был установлен.
)

echo.
pause
