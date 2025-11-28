@echo off
chcp 65001 >nul
title Создание службы Windows
color 0E

echo ========================================
echo    Создание службы Windows
echo ========================================
echo.
echo ВНИМАНИЕ: Требуются права администратора!
echo.
pause

set "SERVICE_NAME=OprosnikService"
set "SERVICE_DISPLAY=Опросник Профиль"
set "SERVICE_DESC=Профориентационный опросник - веб-сервер"
set "EXE_PATH=%~dp0bin\Release\net8.0\publish\Опросник.exe"

echo Проверка наличия опубликованного приложения...
if not exist "%EXE_PATH%" (
    echo.
    echo ✗ Приложение не опубликовано!
    echo.
    echo Сначала выполните команду:
    echo dotnet publish -c Release
    echo.
    pause
    exit /b 1
)

echo Создание службы...
sc create "%SERVICE_NAME%" binPath= "\"%EXE_PATH%\" --urls \"http://0.0.0.0:5190\"" DisplayName= "%SERVICE_DISPLAY%" start= auto

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ✓ Служба успешно создана!
    echo.
    sc description "%SERVICE_NAME%" "%SERVICE_DESC%"
    
    echo Запуск службы...
    sc start "%SERVICE_NAME%"
    
    echo.
    echo ========================================
    echo Служба установлена и запущена!
    echo.
    echo Управление службой:
    echo - Запуск:   sc start %SERVICE_NAME%
    echo - Остановка: sc stop %SERVICE_NAME%
    echo - Удаление: sc delete %SERVICE_NAME%
    echo ========================================
) else (
    echo.
    echo ✗ Ошибка создания службы!
    echo Убедитесь, что запустили от имени администратора.
)

echo.
pause
