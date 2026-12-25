# ==========================================
# Laravel + Vue + PHP-FPM + Apache (TCP) (Boilerplate)
# ==========================================

.PHONY: \
	help check-files check-files-prod up up-prod down down-prod restart build build-prod rebuild \
	rebuild-prod logs logs-prod logs-web logs-web-prod logs-app logs-app-prod logs-apache \
	logs-apache-prod logs-queue logs-queue-prod logs-scheduler logs-scheduler-prod logs-migrate-prod \
	logs-postgres logs-postgres-prod logs-redis logs-redis-prod logs-pgadmin status status-prod \
	shell-web shell-web-prod shell shell-prod shell-apache shell-apache-prod shell-queue \
	shell-queue-prod shell-scheduler shell-scheduler-prod shell-postgres shell-postgres-prod \
	shell-redis shell-redis-prod setup key composer-install composer-update composer-require composer \
	artisan tinker npm-web-install npm-web-require npm-web migrate migrate-status rollback fresh test \
	test-coverage lint test-web lint-web permissions info validate clean clean-all dev-reset \
	clean-prod clean-all-prod prod-reset

# Цвета для вывода
YELLOW=\033[0;33m
GREEN=\033[0;32m
RED=\033[0;31m
NC=\033[0m

# Переменные Compose
COMPOSE = docker compose --env-file api/.env -f docker-compose.yml
COMPOSE_PROD = docker compose --env-file .env.production -f docker-compose.prod.yml -f docker-compose.prod.local.yml

# Прочитать значение из env-файла: $(call env,ФАЙЛ,ПЕРЕМЕННАЯ,ПО УМОЛЧАНИЮ)
env = $(or $(shell grep '^$(2)=' $(1) 2>/dev/null | cut -d '=' -f 2- | tr -d '[:space:]'),$(3))

# Проверить адрес: $(call check,НАЗВАНИЕ,АДРЕС)
check = printf "$(1) ($(2)): "; curl -s -o /dev/null -w "%{http_code}" --fail $(2) && printf " $(GREEN)✓$(NC)\n" || printf " $(RED)✗$(NC)\n"

WEB_PORT := $(call env,api/.env,WEB_PORT,3000)
APP_PORT := $(call env,api/.env,APP_PORT,8050)
PGADMIN_PORT := $(call env,api/.env,PGADMIN_PORT,8080)
DB_FORWARD_PORT := $(call env,api/.env,DB_FORWARD_PORT,5432)
REDIS_FORWARD_PORT := $(call env,api/.env,REDIS_FORWARD_PORT,6379)
WEB_PORT_PROD := $(call env,.env.production,WEB_PORT,3000)

# Сервисы (имена сервисов из compose-файлов)
WEB_SERVICE=laravel-web-apache-tcp-vue
SERVER_SERVICE=laravel-apache-tcp-vue
APP_SERVICE=laravel-php-apache-tcp-vue
QUEUE_SERVICE=laravel-queue-apache-tcp-vue
SCHEDULER_SERVICE=laravel-scheduler-apache-tcp-vue
MIGRATE_SERVICE=laravel-migrate-apache-tcp-vue
POSTGRES_SERVICE=laravel-postgres-apache-tcp-vue
REDIS_SERVICE=laravel-redis-apache-tcp-vue
PGADMIN_SERVICE=laravel-pgadmin-apache-tcp-vue

help: ## Показать справку
	@printf "$(YELLOW)Laravel + Vue + PHP-FPM + Apache (TCP)$(NC)\n"
	@echo "======================================"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(GREEN)%-22s$(NC) %s\n", $$1, $$2}'

check-files: ## Проверить наличие всех необходимых файлов
	@test -f docker-compose.yml || (printf "$(RED)✗ docker-compose.yml не найден$(NC)\n" && exit 1)
	@test -f api/artisan || (printf "$(RED)✗ api/artisan не найден. Выполните шаг 1 из SETUP.md$(NC)\n" && exit 1)
	@test -f api/docker/php.Dockerfile || (printf "$(RED)✗ api/docker/php.Dockerfile не найден. Выполните шаг 2 из SETUP.md$(NC)\n" && exit 1)
	@test -f api/.env || (printf "$(RED)✗ api/.env не найден. Создайте его: cp api/.env.example api/.env$(NC)\n" && exit 1)
	@test -f web/package-lock.json || (printf "$(RED)✗ web/package-lock.json не найден. Выполните шаг 1 из SETUP.md$(NC)\n" && exit 1)
	@test -f web/docker/node.Dockerfile || (printf "$(RED)✗ web/docker/node.Dockerfile не найден. Выполните шаг 2 из SETUP.md$(NC)\n" && exit 1)
	@printf "$(GREEN)✓ Все файлы на месте$(NC)\n"

check-files-prod: ## Проверить наличие файлов для production
	@test -f docker-compose.prod.yml || (printf "$(RED)✗ docker-compose.prod.yml не найден$(NC)\n" && exit 1)
	@test -f docker-compose.prod.local.yml || (printf "$(RED)✗ docker-compose.prod.local.yml не найден$(NC)\n" && exit 1)
	@test -f api/docker/php.Dockerfile || (printf "$(RED)✗ api/docker/php.Dockerfile не найден$(NC)\n" && exit 1)
	@test -f web/docker/nginx.Dockerfile || (printf "$(RED)✗ web/docker/nginx.Dockerfile не найден$(NC)\n" && exit 1)
	@test -f .env.production || (printf "$(RED)✗ .env.production не найден. Создайте его: cp .env.production.example .env.production$(NC)\n" && exit 1)
	@printf "$(GREEN)✓ Все файлы на месте$(NC)\n"

up: check-files ## Запустить контейнеры (Dev)
	$(COMPOSE) up -d
	@printf "$(GREEN)✓ Проект запущен на http://localhost:$(WEB_PORT)$(NC)\n"

up-prod: check-files-prod ## Собрать и запустить контейнеры (Prod)
	$(COMPOSE_PROD) up -d --build
	@printf "$(GREEN)✓ Проект (Prod) запущен на http://localhost:$(WEB_PORT_PROD)$(NC)\n"

down: ## Остановить контейнеры
	$(COMPOSE) down

down-prod: ## Остановить контейнеры (Prod)
	$(COMPOSE_PROD) down

restart: ## Перезапустить контейнеры
	$(COMPOSE) restart

build: ## Собрать образы (Dev)
	$(COMPOSE) build

build-prod: ## Собрать образы (Prod)
	$(COMPOSE_PROD) build

rebuild: ## Пересобрать образы без кэша (Dev)
	$(COMPOSE) build --no-cache

rebuild-prod: ## Пересобрать prod образы без кэша
	$(COMPOSE_PROD) build --no-cache

logs: ## Показать логи всех сервисов
	$(COMPOSE) logs -f

logs-prod: ## Показать логи всех сервисов (Prod)
	$(COMPOSE_PROD) logs -f

logs-web: ## Просмотр логов сайта (Vue)
	$(COMPOSE) logs -f $(WEB_SERVICE)

logs-web-prod: ## Просмотр логов сайта (Prod)
	$(COMPOSE_PROD) logs -f $(WEB_SERVICE)

logs-app: ## Просмотр логов приложения
	$(COMPOSE) logs -f $(APP_SERVICE)

logs-app-prod: ## Просмотр логов приложения (Prod)
	$(COMPOSE_PROD) logs -f $(APP_SERVICE)

logs-apache: ## Просмотр логов Apache
	$(COMPOSE) logs -f $(SERVER_SERVICE)

logs-apache-prod: ## Просмотр логов Apache (Prod)
	$(COMPOSE_PROD) logs -f $(SERVER_SERVICE)

logs-queue: ## Просмотр логов очереди
	$(COMPOSE) logs -f $(QUEUE_SERVICE)

logs-queue-prod: ## Просмотр логов очереди (Prod)
	$(COMPOSE_PROD) logs -f $(QUEUE_SERVICE)

logs-scheduler: ## Просмотр логов планировщика
	$(COMPOSE) logs -f $(SCHEDULER_SERVICE)

logs-scheduler-prod: ## Просмотр логов планировщика (Prod)
	$(COMPOSE_PROD) logs -f $(SCHEDULER_SERVICE)

logs-migrate-prod: ## Просмотр логов миграций (Prod)
	$(COMPOSE_PROD) logs -f $(MIGRATE_SERVICE)

logs-postgres: ## Просмотр логов PostgreSQL
	$(COMPOSE) logs -f $(POSTGRES_SERVICE)

logs-postgres-prod: ## Просмотр логов PostgreSQL (Prod)
	$(COMPOSE_PROD) logs -f $(POSTGRES_SERVICE)

logs-redis: ## Просмотр логов Redis
	$(COMPOSE) logs -f $(REDIS_SERVICE)

logs-redis-prod: ## Просмотр логов Redis (Prod)
	$(COMPOSE_PROD) logs -f $(REDIS_SERVICE)

logs-pgadmin: ## Просмотр логов pgAdmin
	$(COMPOSE) logs -f $(PGADMIN_SERVICE)

status: ## Статус контейнеров
	$(COMPOSE) ps

status-prod: ## Статус контейнеров (Prod)
	$(COMPOSE_PROD) ps -a

shell-web: ## Войти в контейнер сайта (Vue)
	$(COMPOSE) exec $(WEB_SERVICE) bash

shell-web-prod: ## Войти в контейнер сайта (Prod)
	$(COMPOSE_PROD) exec $(WEB_SERVICE) sh

shell: ## Войти в контейнер приложения
	$(COMPOSE) exec $(APP_SERVICE) sh

shell-prod: ## Войти в контейнер приложения (Prod)
	$(COMPOSE_PROD) exec $(APP_SERVICE) sh

shell-apache: ## Войти в контейнер Apache
	$(COMPOSE) exec $(SERVER_SERVICE) sh

shell-apache-prod: ## Войти в контейнер Apache (Prod)
	$(COMPOSE_PROD) exec $(SERVER_SERVICE) sh

shell-queue: ## Войти в контейнер очереди
	$(COMPOSE) exec $(QUEUE_SERVICE) sh

shell-queue-prod: ## Войти в контейнер очереди (Prod)
	$(COMPOSE_PROD) exec $(QUEUE_SERVICE) sh

shell-scheduler: ## Войти в контейнер планировщика
	$(COMPOSE) exec $(SCHEDULER_SERVICE) sh

shell-scheduler-prod: ## Войти в контейнер планировщика (Prod)
	$(COMPOSE_PROD) exec $(SCHEDULER_SERVICE) sh

shell-postgres: ## Подключиться к PostgreSQL CLI
	$(COMPOSE) exec $(POSTGRES_SERVICE) sh -c 'PGPASSWORD="$$POSTGRES_PASSWORD" psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

shell-postgres-prod: ## Подключиться к PostgreSQL CLI (Prod)
	$(COMPOSE_PROD) exec $(POSTGRES_SERVICE) sh -c 'PGPASSWORD="$$POSTGRES_PASSWORD" psql -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"'

shell-redis: ## Подключиться к Redis CLI
	$(COMPOSE) exec $(REDIS_SERVICE) redis-cli

shell-redis-prod: ## Подключиться к Redis CLI (Prod)
	$(COMPOSE_PROD) exec $(REDIS_SERVICE) redis-cli

# --- Установка ---

setup: check-files ## Полная инициализация проекта с нуля
	$(COMPOSE) build
	$(COMPOSE) run --rm --no-deps $(APP_SERVICE) composer install
	@grep -qE '^APP_KEY=.+' api/.env || $(COMPOSE) run --rm --no-deps $(APP_SERVICE) php artisan key:generate
	$(COMPOSE) up -d --wait
	$(COMPOSE) exec $(APP_SERVICE) php artisan storage:link --force
	@$(MAKE) migrate
	@printf "$(GREEN)✓ Проект готов: http://localhost:$(WEB_PORT)$(NC)\n"

key: ## Напечатать новый APP_KEY для .env.production
	@$(COMPOSE) run --rm --no-deps $(APP_SERVICE) php artisan key:generate --show

# --- Команды Composer и Artisan ---

composer-install: ## Установить зависимости через Composer
	$(COMPOSE) exec $(APP_SERVICE) composer install

composer-update: ## Обновить зависимости через Composer
	$(COMPOSE) exec $(APP_SERVICE) composer update

composer-require: ## Установить пакет в api (make composer-require PACKAGE=vendor/package)
	$(COMPOSE) exec $(APP_SERVICE) composer require $(PACKAGE)

composer: ## Запустить команду composer (make composer CMD="outdated")
	$(COMPOSE) exec $(APP_SERVICE) composer $(CMD)

artisan: ## Запустить команду artisan (make artisan CMD="make:model Post -mc")
	$(COMPOSE) exec $(APP_SERVICE) php artisan $(CMD)

tinker: ## Запустить Laravel Tinker
	$(COMPOSE) exec $(APP_SERVICE) php artisan tinker

# --- Команды NPM (сайт) ---

npm-web-install: ## Установить NPM зависимости в web
	$(COMPOSE) exec $(WEB_SERVICE) npm install
	$(COMPOSE) restart $(WEB_SERVICE)

npm-web-require: ## Установить пакет в web (make npm-web-require PACKAGE=@vueuse/core)
	$(COMPOSE) exec $(WEB_SERVICE) npm install $(PACKAGE)

npm-web: ## Запустить команду npm в web (make npm-web CMD="outdated")
	$(COMPOSE) exec $(WEB_SERVICE) npm $(CMD)

# --- Миграции ---

migrate: ## Запустить миграции
	$(COMPOSE) exec $(APP_SERVICE) php artisan migrate

migrate-status: ## Показать, какие миграции выполнены
	$(COMPOSE) exec $(APP_SERVICE) php artisan migrate:status

rollback: ## Откатить миграции
	$(COMPOSE) exec $(APP_SERVICE) php artisan migrate:rollback

fresh: ## Пересоздать базу и запустить сиды
	$(COMPOSE) exec $(APP_SERVICE) php artisan migrate:fresh --seed

# --- Тесты ---

test: ## Запустить тесты Laravel (PHPUnit)
	$(COMPOSE) exec $(APP_SERVICE) php artisan test

test-coverage: ## Запустить тесты с покрытием кода
	$(COMPOSE) exec -e XDEBUG_MODE=coverage $(APP_SERVICE) php artisan test --coverage

lint: ## Проверить и исправить стиль кода Laravel (Pint)
	$(COMPOSE) exec $(APP_SERVICE) vendor/bin/pint

test-web: ## Запустить тесты сайта (Vitest)
	$(COMPOSE) exec $(WEB_SERVICE) npm run test:unit -- --run

lint-web: ## Проверить и исправить код сайта линтером
	$(COMPOSE) exec $(WEB_SERVICE) npm run lint

# --- Утилиты ---

permissions: ## Исправить права на storage и bootstrap/cache
	$(COMPOSE) exec -u root $(APP_SERVICE) chown -R www-data:www-data storage bootstrap/cache

info: ## Показать информацию о проекте
	@printf "$(YELLOW)Laravel + Vue + PHP-FPM + Apache (TCP)$(NC)\n"
	@echo "======================================"
	@printf "$(GREEN)Сервисы:$(NC)\n"
	@echo "  • Vue 3 + Vite (сайт)"
	@echo "  • Apache"
	@echo "  • Laravel, PHP-FPM 8.5"
	@echo "  • Очередь и планировщик"
	@echo "  • PostgreSQL 18.7"
	@echo "  • Redis 8.12"
	@echo "  • pgAdmin 4 (dev only)"
	@echo ""
	@printf "$(GREEN)Структура:$(NC)\n"
	@echo "  • api/        - Laravel"
	@echo "  • api/docker/ - образы и настройки PHP"
	@echo "  • api/.env    - единый файл настроек (Laravel + Docker)"
	@echo "  • web/        - сайт на Vue"
	@echo ""
	@printf "$(GREEN)Порты:$(NC)\n"
	@echo "  • $(WEB_PORT) - сайт (Vue)"
	@echo "  • $(APP_PORT) - Laravel напрямую (dev only)"
	@echo "  • $(DB_FORWARD_PORT) - PostgreSQL (dev forwarded)"
	@echo "  • $(REDIS_FORWARD_PORT) - Redis (dev forwarded)"
	@echo "  • $(PGADMIN_PORT) - pgAdmin (dev only)"

validate: ## Проверить доступность сервисов по HTTP
	@printf "$(YELLOW)Проверка работы сервисов...$(NC)\n"
	@$(call check,Сайт,http://localhost:$(WEB_PORT)/)
	@$(call check,API через сайт,http://localhost:$(WEB_PORT)/api/health)
	@$(call check,Laravel напрямую,http://localhost:$(APP_PORT)/api/health)
	@$(call check,pgAdmin,http://localhost:$(PGADMIN_PORT)/misc/ping)
	@echo ""
	@printf "$(YELLOW)Статус контейнеров:$(NC)\n"
	@$(COMPOSE) ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}"

clean: ## Удалить контейнеры и тома
	$(COMPOSE) down -v
	@printf "$(RED)! Контейнеры и данные БД удалены$(NC)\n"

clean-all: ## Полная очистка (контейнеры, образы, тома)
	$(COMPOSE) down -v --rmi all
	@printf "$(GREEN)✓ Выполнена полная очистка$(NC)\n"

dev-reset: clean-all setup ## Сброс среды разработки
	@printf "$(GREEN)✓ Среда разработки сброшена и перезапущена!$(NC)\n"

clean-prod: ## Удалить prod контейнеры и тома
	$(COMPOSE_PROD) down -v
	@printf "$(RED)! Prod контейнеры и данные БД удалены$(NC)\n"

clean-all-prod: ## Полная очистка prod (контейнеры, образы, тома)
	$(COMPOSE_PROD) down -v --rmi all
	@printf "$(GREEN)✓ Выполнена полная очистка prod$(NC)\n"

prod-reset: clean-all-prod rebuild-prod up-prod ## Сброс prod среды
	@printf "$(GREEN)✓ Prod среда сброшена и перезапущена!$(NC)\n"

.DEFAULT_GOAL := help
