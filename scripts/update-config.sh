#!/bin/bash
# scripts/update-config.sh

cd "$(dirname "$0")/.."

if [ ! -f xray/users.json ]; then
    echo "Ошибка: xray/users.json не найден"
    exit 1
fi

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

echo "Конфиг xray/config.json обновлен"

if docker ps | grep -q xray-ws; then
    docker compose restart xray
fi