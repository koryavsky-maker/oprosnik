@echo off
chcp 65001 >nul
title Опросник - Сервер
color 0A

echo ========================================
echo    Запуск опросника "Профиль"
echo ========================================
echo.

cd /d "%~dp0"

:start
echo [%date% %time%] Запуск сервера...
dotnet run --urls "http://0.0.0.0:5190"

echo.
echo [%date% %time%] Сервер остановлен!
echo Перезапуск через 5 секунд...
timeout /t 5 /nobreak >nul

goto start
