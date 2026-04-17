# Makefile
.PHONY: setup cert add-user link logs restart stop clean

setup:
	@chmod +x scripts/*.sh
	@./scripts/setup.sh

cert:
	@./scripts/cert.sh

add-user:
	@./scripts/add-user.sh $(name)

link:
	@./scripts/get-link.sh $(uuid) $(name)

logs:
	@./scripts/logs.sh $(service)

restart:
	docker compose restart $(service)

stop:
	docker compose down

clean:
	docker compose down -v
	rm -rf certbot/conf/* certbot/www/*