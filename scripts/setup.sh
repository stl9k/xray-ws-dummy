#!/bin/bash
# scripts/setup.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== Hermes VLESS Setup ===${NC}"

# Загрузка переменных
if [ ! -f .env ]; then
    echo -e "${YELLOW}Создаем .env файл...${NC}"
    cp .env.example .env
    
    read -p "Введите домен (например, chat.gayautism.club): " DOMAIN
    read -p "Введите email для Let's Encrypt: " EMAIL
    
    sed -i "s/DOMAIN=.*/DOMAIN=$DOMAIN/" .env
    sed -i "s/EMAIL=.*/EMAIL=$EMAIL/" .env
fi

source .env

# Создаем директории
mkdir -p nginx/conf.d xray www certbot/{conf,www} scripts

# Создаем сайт-пустышку если нет
if [ ! -f www/index.html ]; then
    cat > www/index.html << 'HTML'
<!DOCTYPE html>
<html>
<head>
    <title>Secure Gateway</title>
    <style>
        body { background: #0d1117; color: #c9d1d9; font-family: system-ui; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .box { background: #161b22; padding: 40px; border-radius: 8px; text-align: center; border: 1px solid #30363d; }
        h1 { color: #58a6ff; }
    </style>
</head>
<body>
    <div class="box"><h1>Gateway</h1><p>Secure connection established</p></div>
</body>
</html>
HTML
fi

# Создаем конфиг Nginx из шаблона если есть шаблон
if [ -f nginx/conf.d/site.conf.template ]; then
    sed "s/{{DOMAIN}}/$DOMAIN/g" nginx/conf.d/site.conf.template > nginx/conf.d/$DOMAIN.conf
fi

# Добавляем первого пользователя (создаст config.json)
if [ ! -f xray/users.json ]; then
    echo -e "${YELLOW}Создаем первого пользователя...${NC}"
    ./scripts/add-user.sh "default"
else
    echo -e "${GREEN}Пользователи уже существуют${NC}"
fi

# Получаем сертификат если его нет
if [ ! -d "certbot/conf/live/$DOMAIN" ]; then
    ./scripts/cert.sh
fi

# Запускаем сервисы
docker compose up -d

echo -e "${GREEN}=== Установка завершена! ===${NC}"
echo -e "Домен: ${YELLOW}https://$DOMAIN${NC}"
echo -e "Для получения ссылки выполните: ${YELLOW}./scripts/get-link.sh${NC}"