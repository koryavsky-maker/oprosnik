@echo off
chcp 65001 >nul

echo.
echo ═══════════════════════════════════════════════════════════
echo   ОТКРЫТИЕ ПАПКИ С ГОТОВЫМ САЙТОМ
echo ═══════════════════════════════════════════════════════════
echo.

explorer "%~dp0publish"

echo   ✓ Папка открыта!
echo.
timeout /t 2 /nobreak >nul
