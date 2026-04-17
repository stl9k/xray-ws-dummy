#!/bin/bash
# scripts/get-link.sh

source .env

UUID=${1:-$(jq -r '.users[0].uuid' xray/users.json)}
NAME=${2:-"Hermes"}

LINK="vless://$UUID@$DOMAIN:443?encryption=none&security=tls&sni=$DOMAIN&type=ws&path=%2Fdashboard&host=$DOMAIN#$NAME"

echo -e "${GREEN}=== Ссылка VLESS ===${NC}"
echo -e "${YELLOW}$LINK${NC}\n"

# QR-код если установлен qrencode
if command -v qrencode &> /dev/null; then
    echo -e "${GREEN}QR-код:${NC}"
    echo "$LINK" | qrencode -t UTF8
fi

# Сохраняем в файл
echo "$LINK" > "link_$NAME.txt"
echo -e "\n${GREEN}Ссылка сохранена в link_$NAME.txt${NC}"