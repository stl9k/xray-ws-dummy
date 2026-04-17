#!/bin/bash
# scripts/cert.sh

source .env

echo -e "${GREEN}Получение SSL сертификата для $DOMAIN...${NC}"

# Останавливаем nginx если запущен
docker compose stop nginx 2>/dev/null || true

# Получаем сертификат
docker run --rm \
    -p 80:80 \
    -v $(pwd)/certbot/conf:/etc/letsencrypt \
    -v $(pwd)/certbot/www:/var/www/certbot \
    certbot/certbot \
    certonly \
    --standalone \
    -d $DOMAIN \
    --email $EMAIL \
    --agree-tos \
    --non-interactive

echo -e "${GREEN}Сертификат получен!${NC}"