# Laravel Boilerplate (Laravel + Vue + PHP-FPM + Apache (TCP) + PostgreSQL + Redis)

Универсальный boilerplate для проектов, где **Laravel** отвечает как API, а сайт сделан на **Vue**. Всё работает в Docker.

## 🚀 Основные возможности

*   **Современный стек:**
    *   **Vue 3** — одностраничное приложение (SPA): Vite, Vue Router, Pinia, TypeScript, Vitest, ESLint и Prettier.
    *   **Nginx 1.31** — только production: отдаёт готовые файлы сайта и передаёт `/api/**` в Laravel.
    *   **Laravel 13** на **PHP 8.5** — PHP-FPM и Apache, связаны через TCP.
    *   **PostgreSQL 18.7** — основная база данных.
    *   **Redis 8.12** — кеш, сессии и очередь.
*   **Один адрес для браузера:** запросы `/api/**` сайт сам передаёт в Laravel. CORS не нужен.
*   **Вход через Sanctum:** обычные сессии и cookie Laravel, без токенов в браузере.
*   **Очередь и планировщик** — отдельные контейнеры.
*   **Разделение окружений:** **Development** (правки видны сразу, pgAdmin, Xdebug) и **Production** (multi-stage сборка, только рабочие зависимости, запуск не от root).
*   **Миграции отдельным шагом:** в production выполняются один раз перед запуском новой версии.
*   **Загруженные файлы не пропадают** при деплое: они лежат в отдельном томе.

## 🎯 Для каких проектов

| Что делаете | Что брать |
|---|---|
| Приложение за логином: админка, CRM, дашборд, личный кабинет | **`laravel-starter-apache-tcp-vue` (этот)** |
| Сайт, который должны видеть поисковики: магазин, блог, лендинг | `laravel-starter-apache-tcp-nuxt` |
| Сайт и личный кабинет в одном проекте | `laravel-starter-apache-tcp-nuxt`, для кабинета `ssr: false` |
| Vue внутри Laravel, без отдельного API (Inertia), или Livewire | `laravel-starter-apache-tcp` |

Страницы здесь рисует браузер, а сервер отдаёт почти пустой HTML. Для приложения за логином это не важно, а для сайта из поиска это минус.

## 📂 Структура проекта

*   `api/` — Laravel: код, Dockerfile, настройки PHP, `.env`.
*   `web/` — Vue: страницы, Dockerfile.
*   `docker-compose.yml` — разработка.
*   `docker-compose.prod.yml` — production на сервере.
*   `docker-compose.prod.local.yml` — добавка для запуска production на своей машине.
*   `Makefile` — главный пульт управления проектом.

Это не готовое приложение: файлы копируются в новый проект.

## 🛠 Быстрый старт (Development)

1.  Создайте проекты Laravel и Vue — шаг 1 в [SETUP.md](SETUP.md).
2.  Скопируйте в папку проекта файлы boilerplate — шаг 2 в [SETUP.md](SETUP.md).
3.  Настройте окружение и запустите:
    ```bash
    cp api/.env.example api/.env
    make setup
    ```

## 💻 Основные команды (Makefile)

*   `make up` / `make down` — запустить и остановить проект.
*   `make up-prod` — запустить production локально.
*   `make artisan CMD="make:model Post -mc"` — выполнить команду artisan.
*   `make migrate` — выполнить миграции.
*   `make composer-require PACKAGE=vendor/package` — установить пакет Laravel.
*   `make npm-web-require PACKAGE=@vueuse/core` — установить пакет для сайта.
*   `make test`, `make lint`, `make test-web`, `make lint-web` — тесты и линтеры.
*   `make logs-web`, `make logs-app`, `make logs-queue` — логи.
*   `make shell` — войти в контейнер приложения.
*   `make validate` — проверить, что всё отвечает.
*   `make help` — все команды.

## 🔗 Доступы (Default)

*   **Сайт:** [http://localhost:3000](http://localhost:3000)
*   **Laravel напрямую:** [http://localhost:8050/api/health](http://localhost:8050/api/health)
*   **pgAdmin:** [http://localhost:8080](http://localhost:8080) — `admin@example.com` / `admin`
*   **PostgreSQL:** `localhost:5432` — `postgres` / `password`
*   **Redis:** `localhost:6379` — пароль `password`

---
*Подробная инструкция по установке и настройке находится в [SETUP.md](SETUP.md).*
