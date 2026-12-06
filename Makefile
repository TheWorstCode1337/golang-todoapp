include .env
export

export PROJECT_ROOT=$(shell pwd)

env-up:
	@docker compose up -d todoapp-postgres

env-down:
	@docker compose down todoapp-postgres

env-cleanup:
	@read -p "Очистить все voilume файлы? Опасность утери данных. [y/N]: " ans; \
	if [ "$$ans" = "y" ]; then \
		docker compose down -v todoapp-postgres port-fowarder && \
		sudo rm -rf out/pgdata && \
		echo "Все volume файлы удалены"; \
	else \
		echo "Очистка volume файлов отменена"; \
	fi

env-port-foward:
	@docker compose up -d port-fowarder

env-port-close:
	@docker compose down port-fowarder

migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "Отсутствует необходимый параметр seq. Пример использования: make migrate-create seq=1"; \
		exit 1;\
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir /migrations \
		-seq "$(seq)"

migrate-up:
	@make migrate-action action=up

migrate-down:
	@make migrate-action action=down

migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Отсутствует необходимый параметр action. Пример использования: make migrate-action action=up"; \
		exit 1;\
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database "postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable" \
		"$(action)"

todoapp-run:
	@export LOGGER_FOLDER=${PROJECT_ROOT}/out/logs && \
	export POSTGRES_HOST=localhost && \
	go run cmd/todoapp/main.go

hold-start:
	@make env-up && \
	make env-port-foward && \
	make migrate-up && \
	make todoapp-run