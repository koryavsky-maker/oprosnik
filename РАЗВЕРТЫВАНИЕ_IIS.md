# 🌐 Развертывание на IIS (Internet Information Services)

## Требования

- Windows Server 2016+ или Windows 10/11 Pro
- IIS 10.0+
- ASP.NET Core Hosting Bundle 8.0

## 📥 Установка компонентов

### 1. Установка IIS

**Windows Server:**
```powershell
# Запустите PowerShell от имени администратора
Install-WindowsFeature -name Web-Server -IncludeManagementTools
```

**Windows 10/11:**
1. Панель управления → Программы → Включение или отключение компонентов Windows
2. Отметьте:
   - ✅ Internet Information Services
   - ✅ Средства управления веб-сайтом
   - ✅ Службы Интернета → Компоненты разработки приложений → ASP.NET 4.8

### 2. Установка ASP.NET Core Hosting Bundle

1. Скачайте: https://dotnet.microsoft.com/download/dotnet/8.0
2. Найдите "Hosting Bundle" для Windows
3. Установите и перезагрузите сервер

**Проверка установки:**
```powershell
dotnet --list-runtimes
```

Должно быть: `Microsoft.AspNetCore.App 8.0.x`

## 🚀 Развертывание

### Способ 1: Через IIS Manager (GUI)

#### Шаг 1: Подготовка папки

1. Скопируйте папку `publish/` на сервер, например:
   ```
   C:\inetpub\wwwroot\Опросник\
   ```

2. Убедитесь, что папка содержит:
   - `Опросник.exe`
   - `web.config`
   - `wwwroot/`
   - Все DLL файлы

#### Шаг 2: Настройка прав доступа

1. Правой кнопкой на папку → Свойства → Безопасность
2. Добавьте пользователя `IIS_IUSRS` с правами:
   - ✅ Чтение и выполнение
   - ✅ Список содержимого папки
   - ✅ Чтение
3. Добавьте пользователя `IUSR` с теми же правами
4. Для папки с данными добавьте право "Изменение"

#### Шаг 3: Создание пула приложений

1. Откройте IIS Manager (Win+R → `inetmgr`)
2. Пулы приложений → Добавить пул приложений
3. Настройки:
   - **Имя:** `OprosnikAppPool`
   - **Версия .NET CLR:** `Без управляемого кода`
   - **Режим управляемого конвейера:** `Встроенный`
4. Дополнительные параметры пула:
   - **Включить 32-разрядные приложения:** `False`
   - **Удостоверение:** `ApplicationPoolIdentity`

#### Шаг 4: Создание сайта

1. Сайты → Добавить веб-сайт
2. Настройки:
   - **Имя сайта:** `Опросник`
   - **Пул приложений:** `OprosnikAppPool`
   - **Физический путь:** `C:\inetpub\wwwroot\Опросник`
   - **Тип привязки:** `http`
   - **IP-адрес:** `Все неназначенные`
   - **Порт:** `80` (или другой)
   - **Имя узла:** оставьте пустым или укажите домен

3. Нажмите OK

#### Шаг 5: Проверка

1. Откройте браузер
2. Перейдите: `http://localhost` или `http://ваш-домен`
3. Должен открыться опросник

### Способ 2: Через PowerShell

```powershell
# Запустите от имени администратора

# Импорт модуля IIS
Import-Module WebAdministration

# Создание пула приложений
New-WebAppPool -Name "OprosnikAppPool"
Set-ItemProperty IIS:\AppPools\OprosnikAppPool -Name managedRuntimeVersion -Value ""

# Создание сайта
New-Website -Name "Опросник" `
            -Port 80 `
            -PhysicalPath "C:\inetpub\wwwroot\Опросник" `
            -ApplicationPool "OprosnikAppPool"

# Запуск сайта
Start-Website -Name "Опросник"
```

## 🔒 Настройка HTTPS (SSL)

### Получение сертификата

**Вариант 1: Let's Encrypt (бесплатно)**
1. Установите Win-ACME: https://www.win-acme.com/
2. Запустите и следуйте инструкциям

**Вариант 2: Самоподписанный (для тестирования)**
```powershell
New-SelfSignedCertificate -DnsName "localhost" -CertStoreLocation "cert:\LocalMachine\My"
```

### Привязка сертификата

1. IIS Manager → Сайты → Опросник
2. Привязки → Добавить
3. Настройки:
   - **Тип:** `https`
   - **Порт:** `443`
   - **SSL-сертификат:** выберите сертификат
4. OK

### Перенаправление HTTP → HTTPS

Раскомментируйте секцию в `web.config`:
```xml
<rewrite>
  <rules>
    <rule name="HTTP to HTTPS redirect" stopProcessing="true">
      <match url="(.*)" />
      <conditions>
        <add input="{HTTPS}" pattern="off" ignoreCase="true" />
      </conditions>
      <action type="Redirect" url="https://{HTTP_HOST}/{R:1}" redirectType="Permanent" />
    </rule>
  </rules>
</rewrite>
```

## 🌍 Доступ из интернета

### 1. Настройка брандмауэра

```powershell
# Разрешить HTTP
New-NetFirewallRule -DisplayName "Опросник HTTP" -Direction Inbound -LocalPort 80 -Protocol TCP -Action Allow

# Разрешить HTTPS
New-NetFirewallRule -DisplayName "Опросник HTTPS" -Direction Inbound -LocalPort 443 -Protocol TCP -Action Allow
```

### 2. Настройка роутера

1. Войдите в настройки роутера (обычно 192.168.1.1)
2. Найдите "Проброс портов" или "Port Forwarding"
3. Добавьте правила:
   - **Внешний порт:** 80 → **Внутренний порт:** 80 → **IP:** IP вашего сервера
   - **Внешний порт:** 443 → **Внутренний порт:** 443 → **IP:** IP вашего сервера

### 3. Настройка DNS

1. Зарегистрируйте домен (например, на reg.ru, nic.ru)
2. Создайте A-запись:
   - **Имя:** @ или www
   - **Тип:** A
   - **Значение:** Ваш внешний IP-адрес

## 📊 Мониторинг и логи

### Просмотр логов

**Логи IIS:**
```
C:\inetpub\logs\LogFiles\W3SVC1\
```

**Логи приложения:**
Создайте папку `logs` в корне приложения и включите логирование в `web.config`:
```xml
<aspNetCore ... stdoutLogEnabled="true" stdoutLogFile=".\logs\stdout" ... />
```

### Мониторинг производительности

1. Диспетчер задач → Подробности
2. Найдите процесс `Опросник.exe`
3. Следите за использованием CPU и памяти

## ⚙️ Оптимизация

### 1. Настройка пула приложений

```powershell
# Увеличение лимита памяти
Set-ItemProperty IIS:\AppPools\OprosnikAppPool -Name recycling.periodicRestart.privateMemory -Value 0

# Отключение простоя
Set-ItemProperty IIS:\AppPools\OprosnikAppPool -Name processModel.idleTimeout -Value ([TimeSpan]::FromMinutes(0))

# Режим AlwaysRunning
Set-ItemProperty IIS:\AppPools\OprosnikAppPool -Name startMode -Value "AlwaysRunning"
```

### 2. Включение сжатия

Уже настроено в `web.config`:
```xml
<urlCompression doStaticCompression="true" doDynamicCompression="true" />
```

### 3. Кэширование

Настроено в `web.config` для статических файлов (7 дней).

## 🔧 Решение проблем

### Ошибка 500.19 - Ошибка конфигурации

**Причина:** Не установлен ASP.NET Core Hosting Bundle

**Решение:**
1. Установите Hosting Bundle
2. Перезагрузите сервер
3. Перезапустите IIS: `iisreset`

### Ошибка 502.5 - Process Failure

**Причина:** Приложение не запускается

**Решение:**
1. Проверьте логи в папке `logs/`
2. Убедитесь, что все файлы скопированы
3. Проверьте права доступа к папке
4. Проверьте, что установлен .NET 8.0 Runtime

### Ошибка 403 - Forbidden

**Причина:** Недостаточно прав доступа

**Решение:**
1. Добавьте пользователей `IIS_IUSRS` и `IUSR`
2. Дайте права "Чтение и выполнение"

### Приложение не сохраняет данные

**Причина:** Нет прав на запись

**Решение:**
1. Дайте пользователю `IIS_IUSRS` право "Изменение" на папку приложения
2. Или создайте отдельную папку для данных с правами записи

## 📱 Настройка для мобильных

IIS автоматически обслуживает адаптивную версию. Просто откройте сайт на мобильном устройстве.

## 🔄 Обновление приложения

1. Остановите сайт в IIS Manager
2. Замените файлы в папке приложения
3. Запустите сайт

**Или через PowerShell:**
```powershell
Stop-Website -Name "Опросник"
# Скопируйте новые файлы
Start-Website -Name "Опросник"
```

## 📋 Чек-лист развертывания

- [ ] IIS установлен
- [ ] ASP.NET Core Hosting Bundle 8.0 установлен
- [ ] Файлы скопированы в `C:\inetpub\wwwroot\Опросник\`
- [ ] Права доступа настроены (IIS_IUSRS, IUSR)
- [ ] Пул приложений создан (без управляемого кода)
- [ ] Сайт создан и запущен
- [ ] Брандмауэр настроен (порты 80, 443)
- [ ] Сайт открывается в браузере
- [ ] Опрос проходится успешно
- [ ] Данные сохраняются
- [ ] Статистика работает

## 🎯 Готовые команды

### Быстрое развертывание

```powershell
# Запустите от имени администратора

# 1. Создание папки
New-Item -ItemType Directory -Path "C:\inetpub\wwwroot\Опросник" -Force

# 2. Копирование файлов (замените путь на свой)
Copy-Item -Path "C:\путь\к\publish\*" -Destination "C:\inetpub\wwwroot\Опросник\" -Recurse -Force

# 3. Настройка прав
$acl = Get-Acl "C:\inetpub\wwwroot\Опросник"
$rule = New-Object System.Security.AccessControl.FileSystemAccessRule("IIS_IUSRS","ReadAndExecute","ContainerInherit,ObjectInherit","None","Allow")
$acl.SetAccessRule($rule)
Set-Acl "C:\inetpub\wwwroot\Опросник" $acl

# 4. Создание пула и сайта
Import-Module WebAdministration
New-WebAppPool -Name "OprosnikAppPool"
Set-ItemProperty IIS:\AppPools\OprosnikAppPool -Name managedRuntimeVersion -Value ""
New-Website -Name "Опросник" -Port 80 -PhysicalPath "C:\inetpub\wwwroot\Опросник" -ApplicationPool "OprosnikAppPool"
Start-Website -Name "Опросник"

# 5. Настройка брандмауэра
New-NetFirewallRule -DisplayName "Опросник HTTP" -Direction Inbound -LocalPort 80 -Protocol TCP -Action Allow

Write-Host "Готово! Откройте http://localhost" -ForegroundColor Green
```

## 📞 Поддержка

Если возникли проблемы:
1. Проверьте логи в `C:\inetpub\logs\LogFiles\`
2. Включите подробное логирование в `web.config`
3. Проверьте Event Viewer (Журнал событий Windows)
