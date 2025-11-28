@echo off
chcp 65001 >nul
echo.
echo ═══════════════════════════════════════════════════════════
echo   ПОДГОТОВКА ФАЙЛОВ ДЛЯ ANKETOLOG.RU
echo ═══════════════════════════════════════════════════════════
echo.

set "OUTPUT_DIR=Anketolog_Deploy"
set "ARCHIVE_NAME=Anketolog_Опросник.zip"

echo Создание папки для развертывания...
if exist "%OUTPUT_DIR%" rmdir /s /q "%OUTPUT_DIR%"
mkdir "%OUTPUT_DIR%"

echo.
echo Копирование файлов...
xcopy "publish\*" "%OUTPUT_DIR%\" /E /I /Y >nul

echo.
echo Создание архива...
powershell -Command "Compress-Archive -Path '%OUTPUT_DIR%\*' -DestinationPath '%ARCHIVE_NAME%' -Force"

echo.
echo ═══════════════════════════════════════════════════════════
echo   ✅ ГОТОВО!
echo ═══════════════════════════════════════════════════════════
echo.
echo   Создан архив: %ARCHIVE_NAME%
echo   Размер: 
powershell -Command "(Get-Item '%ARCHIVE_NAME%').Length / 1MB | ForEach-Object { '{0:N2} MB' -f $_ }"
echo.
echo   📤 ЧТО ДАЛЬШЕ:
echo.
echo   1. Загрузите архив %ARCHIVE_NAME% на хостинг
echo   2. Распакуйте на сервере
echo   3. Настройте домен anketolog.ru
echo   4. Готово!
echo.
echo   📖 Подробная инструкция: РАЗВЕРТЫВАНИЕ_НА_ANKETOLOG.md
echo.
pause
