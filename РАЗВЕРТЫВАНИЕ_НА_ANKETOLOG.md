# 🌐 Развертывание опросника на Anketolog.ru

## 📋 Что нужно для размещения

### 1. Требования к хостингу:
- ✅ Поддержка ASP.NET Core 8.0
- ✅ Windows Server или Linux
- ✅ Минимум 512 MB RAM
- ✅ Доступ по FTP/SFTP или панель управления

### 2. Варианты хостинга в России:
- **Timeweb** - от 150₽/мес (поддержка .NET)
- **Beget** - от 200₽/мес
- **REG.RU** - от 300₽/мес
- **VPS/VDS** - от 300₽/мес (полный контроль)

---

## 🚀 Способ 1: Через хостинг с поддержкой .NET

### Шаг 1: Подготовка файлов

Все файлы уже готовы в папке `publish/`:
```
publish/
├── Опросник.exe
├── Опросник.dll
├── wwwroot/
├── appsettings.json
├── web.config
└── данные_опроса.json
```

### Шаг 2: Загрузка на хостинг

**Через FTP:**
1. Подключитесь к FTP хостинга
2. Загрузите ВСЮ папку `publish/` в корень сайта
3. Убедитесь, что загружены все файлы

**Через панель управления:**
1. Создайте архив папки `publish/`
2. Загрузите через файловый менеджер
3. Распакуйте на сервере

### Шаг 3: Настройка домена

В панели управления хостингом:
1. Привяжите домен `anketolog.ru` к папке с файлами
2. Настройте SSL-сертификат (Let's Encrypt - бесплатно)
3. Перезапустите сайт

### Шаг 4: Проверка

Откройте в браузере:
- `https://anketolog.ru` - главная страница
- `https://anketolog.ru/statistics.html` - статистика

---

## 🖥️ Способ 2: Через VPS/VDS (рекомендуется)

### Преимущества VPS:
- ✅ Полный контроль
- ✅ Можно использовать Cloudflare Tunnel
- ✅ Не нужно платить за .NET хостинг
- ✅ Больше производительности

### Шаг 1: Аренда VPS

Рекомендуемые провайдеры:
- **Timeweb VPS** - от 300₽/мес
- **REG.RU VDS** - от 350₽/мес
- **Selectel** - от 400₽/мес

Минимальные характеристики:
- 1 CPU
- 1 GB RAM
- 10 GB SSD
- Windows Server 2019/2022 или Ubuntu 20.04+

### Шаг 2: Настройка Windows Server

```powershell
# 1. Установите .NET Runtime
winget install Microsoft.DotNet.Runtime.8

# 2. Загрузите файлы через RDP
# Скопируйте папку publish/ на сервер

# 3. Запустите опросник
cd C:\inetpub\wwwroot
.\Опросник.exe

# 4. Настройте автозапуск
schtasks /create /tn "Опросник" /tr "C:\inetpub\wwwroot\Опросник.exe" /sc onstart /ru SYSTEM
```

### Шаг 3: Настройка Linux (Ubuntu)

```bash
# 1. Установите .NET Runtime
wget https://dot.net/v1/dotnet-install.sh
chmod +x dotnet-install.sh
./dotnet-install.sh --channel 8.0

# 2. Загрузите файлы
scp -r publish/* user@server:/var/www/oprosnik/

# 3. Создайте systemd service
sudo nano /etc/systemd/system/oprosnik.service
```

Содержимое файла:
```ini
[Unit]
Description=Oprosnik Survey Application
After=network.target

[Service]
WorkingDirectory=/var/www/oprosnik
ExecStart=/usr/bin/dotnet /var/www/oprosnik/Опросник.dll
Restart=always
RestartSec=10
SyslogIdentifier=oprosnik
User=www-data
Environment=ASPNETCORE_ENVIRONMENT=Production
Environment=ASPNETCORE_URLS=http://0.0.0.0:5190

[Install]
WantedBy=multi-user.target
```

Запуск:
```bash
sudo systemctl enable oprosnik
sudo systemctl start oprosnik
sudo systemctl status oprosnik
```

### Шаг 4: Настройка Nginx (для Linux)

```bash
sudo apt install nginx
sudo nano /etc/nginx/sites-available/anketolog.ru
```

Конфигурация:
```nginx
server {
    listen 80;
    server_name anketolog.ru www.anketolog.ru;

    location / {
        proxy_pass http://localhost:5190;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection keep-alive;
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

Активация:
```bash
sudo ln -s /etc/nginx/sites-available/anketolog.ru /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Шаг 5: SSL-сертификат (Let's Encrypt)

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d anketolog.ru -d www.anketolog.ru
```

---

## 🔧 Способ 3: Cloudflare Tunnel + VPS (самый простой)

### Преимущества:
- ✅ Автоматический SSL
- ✅ Не нужно настраивать Nginx
- ✅ Защита от DDoS
- ✅ Бесплатно

### Шаг 1: Создайте аккаунт Cloudflare

1. Зарегистрируйтесь на https://cloudflare.com
2. Добавьте домен `anketolog.ru`
3. Измените NS-записи у регистратора домена

### Шаг 2: Создайте туннель

```bash
# На VPS установите cloudflared
wget https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
sudo dpkg -i cloudflared-linux-amd64.deb

# Авторизуйтесь
cloudflared tunnel login

# Создайте туннель
cloudflared tunnel create oprosnik

# Настройте маршрутизацию
cloudflared tunnel route dns oprosnik anketolog.ru
```

Создайте конфиг `/etc/cloudflared/config.yml`:
```yaml
tunnel: <TUNNEL_ID>
credentials-file: /root/.cloudflared/<TUNNEL_ID>.json

ingress:
  - hostname: anketolog.ru
    service: http://localhost:5190
  - hostname: www.anketolog.ru
    service: http://localhost:5190
  - service: http_status:404
```

Запустите как службу:
```bash
sudo cloudflared service install
sudo systemctl start cloudflared
sudo systemctl enable cloudflared
```

---

## 📊 Настройка базы данных (опционально)

Сейчас данные хранятся в JSON-файле. Для продакшена рекомендуется использовать базу данных.

### Вариант 1: SQLite (простой)
- Не требует отдельного сервера
- Подходит для небольшого количества пользователей

### Вариант 2: PostgreSQL (рекомендуется)
- Надежнее для продакшена
- Поддержка большого количества пользователей

---

## 🔒 Безопасность

### 1. Смените пароль администратора

Отредактируйте `wwwroot/statistics.html`:
```javascript
if (username === 'admin' && password === 'ВАШ_НОВЫЙ_ПАРОЛЬ') {
```

### 2. Настройте HTTPS

Обязательно используйте SSL-сертификат для защиты данных.

### 3. Резервное копирование

Настройте автоматическое резервное копирование файла `данные_опроса.json`:

**Linux (cron):**
```bash
# Добавьте в crontab
0 2 * * * cp /var/www/oprosnik/данные_опроса.json /backup/данные_$(date +\%Y\%m\%d).json
```

**Windows (Task Scheduler):**
```powershell
$source = "C:\inetpub\wwwroot\данные_опроса.json"
$dest = "C:\backup\данные_$(Get-Date -Format 'yyyyMMdd').json"
Copy-Item $source $dest
```

---

## 📞 Поддержка

Если возникнут проблемы:

1. **Проверьте логи:**
   - Linux: `sudo journalctl -u oprosnik -f`
   - Windows: Event Viewer

2. **Проверьте порты:**
   ```bash
   netstat -tulpn | grep 5190
   ```

3. **Проверьте файрвол:**
   - Откройте порт 5190 (если используете напрямую)
   - Или порт 80/443 (если через Nginx)

---

## ✅ Чек-лист развертывания

- [ ] Выбран хостинг/VPS
- [ ] Загружены файлы
- [ ] Настроен домен anketolog.ru
- [ ] Установлен SSL-сертификат
- [ ] Изменен пароль администратора
- [ ] Настроено резервное копирование
- [ ] Проверена работа опросника
- [ ] Проверена работа статистики

---

## 🎯 Быстрый старт (рекомендация)

**Самый простой способ:**

1. Арендуйте VPS на Timeweb (300₽/мес)
2. Установите Ubuntu 22.04
3. Используйте Cloudflare Tunnel
4. Готово! Не нужно настраивать Nginx, SSL и т.д.

**Время развертывания:** 15-20 минут

