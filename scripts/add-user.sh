#!/bin/bash
# scripts/add-user.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."

source .env 2>/dev/null || true

USER_NAME=${1:-"default"}
UUID=$(docker run --rm teddysun/xray:latest xray uuid 2>/dev/null || cat /proc/sys/kernel/random/uuid)

echo -e "\033[0;32mДобавление пользователя: $USER_NAME\033[0m"
echo -e "UUID: \033[1;33m$UUID\033[0m"

# Создаем xray директорию если нет
mkdir -p xray

# Инициализируем users.json если нет
if [ ! -f xray/users.json ]; then
    echo '{"users": []}' > xray/users.json
fi

# Добавляем пользователя в users.json
jq ".users += [{\"name\": \"$USER_NAME\", \"uuid\": \"$UUID\", \"created\": \"$(date -Iseconds)\"}]" xray/users.json > xray/users.tmp && mv xray/users.tmp xray/users.json

# Генерируем config.json из users.json
CLIENTS=$(jq -c '[.users[] | {id: .uuid, flow: ""}]' xray/users.json)

cat > xray/config.json << EOF
{
  "log": { "loglevel": "warning" },
  "inbounds": [
    {
      "port": 10000,
      "listen": "0.0.0.0",
      "protocol": "vless",
      "settings": {
        "clients": $CLIENTS,
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "security": "none",
        "wsSettings": {
          "path": "/dashboard"
        }
      }
    }
  ],
  "outbounds": [{ "protocol": "freedom", "settings": {} }]
}
EOF

echo -e "\033[0;32mКонфиг xray/config.json обновлен\033[0m"

# Перезапускаем Xray если он запущен
if docker ps | grep -q xray-ws; then
    docker compose restart xray
    echo -e "\033[0;32mXray перезапущен\033[0m"
fi

# Показываем ссылку
./scripts/get-link.sh "$UUID" "$USER_NAME"