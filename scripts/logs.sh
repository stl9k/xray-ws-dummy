#!/bin/bash
# scripts/logs.sh

SERVICE=${1:-all}

case $SERVICE in
    nginx)
        docker compose logs nginx -f --tail=50
        ;;
    xray)
        docker compose logs xray -f --tail=50
        ;;
    all)
        docker compose logs -f --tail=50
        ;;
    *)
        echo "Использование: $0 [nginx|xray|all]"
        ;;
esac