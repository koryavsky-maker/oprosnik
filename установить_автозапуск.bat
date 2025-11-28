@echo off
chcp 65001 >nul
title Установка автозапуска опросника
color 0E

echo ========================================
echo    Установка автозапуска
echo ========================================
echo.

set "SCRIPT_PATH=%~dp0запуск_фоновый.vbs"
set "STARTUP_FOLDER=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
set "SHORTCUT_PATH=%STARTUP_FOLDER%\Опросник.lnk"

echo Создание ярлыка в автозагрузке...
echo.

powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%SHORTCUT_PATH%'); $Shortcut.TargetPath = '%SCRIPT_PATH%'; $Shortcut.WorkingDirectory = '%~dp0'; $Shortcut.Description = 'Опросник Профиль - Автозапуск'; $Shortcut.Save()"

if exist "%SHORTCUT_PATH%" (
    echo ✓ Автозапуск успешно установлен!
    echo.
    echo Опросник будет автоматически запускаться при входе в Windows.
    echo Ярлык создан: %SHORTCUT_PATH%
) else (
    echo ✗ Ошибка установки автозапуска!
)

echo.
pause
