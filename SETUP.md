# Инструкция по работе с Laravel Boilerplate

Boilerplate для быстрого старта проекта на **Laravel + Vue + PHP-FPM + Apache (TCP) + PostgreSQL 18.7 + Redis 8.12**.

---

## Содержание

1. [Для каких приложений подходит](#для-каких-приложений-подходит)
2. [Структура проекта](#структура-проекта)
3. [Быстрый старт (Development)](#быстрый-старт-development)
4. [Работа с окружениями](#работа-с-окружениями)
5. [Сайт на Vue](#сайт-на-vue)
6. [Вход через Sanctum](#вход-через-sanctum)
7. [Очередь и расписание](#очередь-и-расписание)
8. [Команды Makefile](#команды-makefile)
9. [Тестирование](#тестирование)
10. [Production-деплой](#production-деплой)
11. [Архитектура Docker](#архитектура-docker)
12. [Конфигурация сервисов](#конфигурация-сервисов)
13. [Отличия от варианта без Vue](#отличия-от-варианта-без-vue)
14. [Troubleshooting](#troubleshooting)

---

## Для каких приложений подходит

- **Приложения за логином:** админка, CRM, дашборд, личный кабинет.
- **Проекты, где у API несколько клиентов:** сайт, мобильное приложение, бот.

Не подходит для сайта, который должны находить поисковики: страницы рисует браузер, и в исходном HTML их нет. Для него берите `laravel-starter-apache-tcp-nuxt`.

Если отдельный API не нужен (Blade, Livewire, Inertia), берите `laravel-starter-apache-tcp`: там Laravel сам отдаёт страницы.

Сайт только показывает страницы, вся логика и база — в Laravel.

---

## Структура проекта

```text
├── api/                              # Laravel
│   ├── .env.example                  # Готовый .env для разработки
│   ├── app/Http/Controllers/HealthController.php  # Проверка базы и Redis
│   ├── bootstrap/app.php             # Настройки приложения: Sanctum, прокси
│   ├── docker/php.Dockerfile         # Образы PHP для разработки и production
│   ├── docker/httpd.Dockerfile       # Образ Apache
│   ├── docker/httpd/conf/            # Настройки Apache
│   ├── docker/php/                   # php.ini, php.prod.ini, www.conf (PHP-FPM)
│   ├── routes/api.php                # Маршруты API
│   └── tests/Feature/HealthTest.php  # Пример теста
├── web/                              # Vue, свой package.json
│   ├── docker/node.Dockerfile        # Образ для разработки
│   ├── docker/nginx.Dockerfile       # Образ для production
│   ├── docker/nginx/templates/       # Настройки Nginx
│   ├── src/views/HomeView.vue        # Страница: показывает ответ API
│   ├── src/router/index.ts           # Адреса страниц
│   └── vite.config.ts                # Сборка и передача /api/** в разработке
├── docker-compose.yml                # Разработка
├── docker-compose.prod.yml           # Production (сервер, Dokploy)
├── docker-compose.prod.local.yml     # Добавка к prod: открытый порт на своей машине
├── .env.docker                       # Docker-переменные, если api/.env в проекте уже есть
├── .env.production.example           # Пример production-переменных
├── Makefile                          # Все команды
└── README.md / SETUP.md              # Документация
```

`api/` и `web/` независимы: у каждой папки свои зависимости и свой образ.

---

## Быстрый старт (Development)

### Предварительные требования

- **Docker** и **Docker Compose** >= 2.24
- **PHP 8.3+**, **Composer** и **Node.js 24** с **npm** — только чтобы создать проект (шаг 1)
- **Make** и **Git**

### Шаг 1. Создание проектов Laravel и Vue

```bash
mkdir my-project
cd my-project
composer create-project laravel/laravel api
cd api
composer config platform.php 8.5.14
php artisan install:api --without-migration-prompt
rm -rf database/database.sqlite package.json vite.config.js .npmrc resources/css resources/js
cd ..
npm create vue@latest web -- --ts --router --pinia --vitest --eslint --prettier --bare
(cd web && npm install)
git init
```

- `composer config platform.php` — подбирать пакеты под PHP из контейнера, даже если на компьютере другая версия.
- `install:api` ставит Sanctum и файл `routes/api.php`.
- `rm` убирает SQLite и сборку фронтенда из Laravel: база здесь PostgreSQL, а сайт живёт в `web/`.
- Флаги `create vue`: TypeScript, Vue Router, Pinia, Vitest, ESLint и Prettier. `--bare` — без страниц-примеров.
- `npm install` в `web/` создаёт `package-lock.json`: без него образ не соберётся.

### Шаг 2. Копирование файлов boilerplate

Выполните в папке проекта:

```bash
rsync -a --exclude .git --exclude .idea --exclude .DS_Store --exclude /README.md --exclude /SETUP.md \
  ~/WorkSpace/boilerplates/laravel/laravel-starter-apache-tcp-vue/ ./
```

Команда добавит новые файлы и заменит три файла Laravel: `.env.example`, `bootstrap/app.php` и `routes/api.php`, и четыре, созданных Vue: `vite.config.ts`, `src/App.vue`, `src/router/index.ts` и `src/__tests__/App.spec.ts`. Копируйте сразу после шага 1, пока своего кода в проекте нет.

### Шаг 3. Настройка .env

```bash
cp api/.env.example api/.env
```

Файл один на всё: его читают и Laravel, и Docker Compose. Значения для разработки уже готовы. Если порт занят другим проектом, поменяйте его в начале файла.

### Шаг 4. Запуск

```bash
make setup
```

Эта команда:
1. соберёт образы и установит зависимости;
2. создаст `APP_KEY`, если его ещё нет;
3. запустит контейнеры и дождётся их готовности;
4. выполнит `storage:link` и миграции.

**Готово!** Проект доступен:
- **Сайт:** http://localhost:3000
- **API через сайт:** http://localhost:3000/api/health
- **Laravel напрямую:** http://localhost:8050/api/health
- **pgAdmin:** http://localhost:8080

В pgAdmin при добавлении сервера укажите host `laravel-postgres-apache-tcp-vue`, порт `5432`, а логин и пароль — из `api/.env`.

### Шаг 5. Установка Laravel Boost

[Laravel Boost](https://laravel.com/docs/boost) помогает ИИ-агентам (Claude Code, Codex и другим): даёт им правила и скиллы по Laravel и MCP-сервер, через который видно базу и логи. Это пакет для разработки, в production он не ставится.

Контейнеры должны быть запущены (шаг 4). Выполните в папке проекта:

```bash
make composer-require PACKAGE="laravel/boost --dev"

EXEC="docker compose --env-file api/.env exec -T laravel-php-apache-tcp-vue"
docker compose --env-file api/.env exec \
  -e BOOST_PHP_EXECUTABLE_PATH="$EXEC php" \
  -e BOOST_COMPOSER_EXECUTABLE_PATH="$EXEC composer" \
  -e BOOST_VENDOR_BIN_EXECUTABLE_PATH="$EXEC vendor/bin/" \
  laravel-php-apache-tcp-vue php artisan boost:install
```

Установщик спросит, что включить и для каких агентов.

- **Зачем переменные `BOOST_*`.** Агент работает на вашем компьютере, а PHP — в контейнере. С ними Boost запишет в правила и `.mcp.json` команды через Docker. В `.env` их не добавляйте: MCP-сервер работает внутри контейнера, где команды `docker` нет.
- **После обновления пакетов** обновите правила той же командой, заменив `boost:install` на `boost:update`.

Boost создаёт файлы в `api/`, а агента обычно открывают в корне проекта. Скопируйте настройку MCP в корень — для того агента, которым пользуетесь:

```bash
cp api/.mcp.json .                                        # Claude Code
mkdir -p .codex && cp api/.codex/config.toml .codex/      # Codex
```

Правила и скиллы остаются в `api/`: Claude Code подхватывает их, когда работает с файлами в этой папке.

---

## Работа с окружениями

### Development

```bash
make up          # Запустить
make down        # Остановить
make logs        # Логи всех сервисов
```

- Код монтируется с хоста: правка в `api/` видна при следующем запросе, а в `web/` — сразу, без перезагрузки страницы (HMR). Очередь тоже замечает правки сама.
- Правка расписания в `routes/console.php` тоже подхватывается сама: каждую минуту оно читается заново.
- `node_modules` сайта живут в томе Docker, а не в папке проекта. Новый пакет ставьте через `make npm-web-require PACKAGE=...`. После `git pull` с новыми зависимостями выполните `make composer-install` и `make npm-web-install`.
- Чтобы редактор видел типы, выполните на хосте `npm install` в `web/`.
- Порты Laravel, PostgreSQL, Redis и pgAdmin открыты только для вашей машины.
- После правки `api/.env` выполните `make up`.
- **Запускайте через `make`.** Обычному `docker compose` нужен путь к настройкам: `docker compose --env-file api/.env up -d`.

**Xdebug.** Поставьте в `api/.env` `XDEBUG_MODE=debug` и `XDEBUG_START=yes`, затем `make up`. В PhpStorm слушайте порт 9003 и сопоставьте папку `api/` с `/var/www/laravel`.

### Production на своей машине

```bash
cp .env.production.example .env.production
make key         # напечатает ключ: впишите его в APP_KEY
make up-prod
```

- Код собран внутрь образа, пакетов для разработки в нём нет, процесс работает не от root.
- Миграции выполняет отдельный контейнер `laravel-migrate-apache-tcp-vue` и завершается. Приложение ждёт его.
- Наружу открыт только порт сайта. Laravel доступен лишь через него.
- Данные лежат в отдельных томах, с базой разработки они не смешиваются.
- Порт сайта общий с разработкой, поэтому сначала выполните `make down`.
- Laravel видит только переменные, перечисленные в начале `docker-compose.prod.yml`. Нужна новая — допишите её туда.

---

## Сайт на Vue

Браузер знает один адрес — сайта. Запросы к `/api/**`, `/sanctum/**` и `/storage/**` передаются в Laravel по внутренней сети Docker:

```text
разработка:  браузер → http://localhost:3000/api/users → Vite  → http://laravel-apache-tcp-vue/api/users
production:  браузер → https://example.com/api/users   → Nginx → http://laravel-apache-tcp-vue/api/users
```

- **CORS не нужен,** cookie работают: для браузера всё это один сайт.
- **В `routes/api.php` приставку `/api` не пишите,** её добавляет Laravel: `Route::get('/users', ...)`, а в Vue — `fetch('/api/users')`.
- **Адрес Laravel** задаёт переменная `API_URL`. Она читается при запуске, поэтому поменять адрес можно без пересборки образа.
- **`routes/web.php` через сайт не открыть.** Нужен такой адрес, например `/horizon`, — допишите его в `web/vite.config.ts` и `web/docker/nginx/templates/default.conf.template`.
- **Загрузка файлов** — до 20 МБ вместе с остальной формой. Файлы с диска `public` открываются по `/storage/...`.

**Переменные `VITE_*`** Vite вписывает в код при сборке, и их видит любой посетитель. Секреты в них не кладите. Для адреса API они не нужны.

| Обычный Laravel | Здесь |
|---|---|
| Blade, Inertia | страницы в `web/src/views/` |
| `routes/web.php` | `web/src/router/index.ts` |
| контроллер возвращает `view()` | контроллер возвращает данные или API Resource |
| `npm run dev` (Vite) | ничего запускать не нужно: сайт в контейнере `laravel-web-apache-tcp-vue` |

---

## Вход через Sanctum

Вход работает на обычных сессиях Laravel: cookie с сессией недоступна для JavaScript, поэтому токены в браузере хранить не нужно. В boilerplate это уже настроено в `api/bootstrap/app.php`, остаётся добавить маршруты в `api/routes/api.php`:

```php
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

Route::post('/login', function (Request $request) {
    $credentials = $request->validate([
        'email' => ['required', 'email'],
        'password' => ['required'],
    ]);

    if (! Auth::attempt($credentials)) {
        throw ValidationException::withMessages(['email' => 'Неверная почта или пароль']);
    }

    $request->session()->regenerate();

    return $request->user();
})->middleware('throttle:5,1');

Route::post('/logout', function (Request $request) {
    Auth::guard('web')->logout();
    $request->session()->invalidate();
    $request->session()->regenerateToken();

    return response()->noContent();
})->middleware('auth:sanctum');
```

На сайте:

```ts
await fetch('/api/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
  body: JSON.stringify({ email, password }),
})
```

- **Кто вошёл,** отвечает `GET /api/user`: данные пользователя или код 401. Свои маршруты закрывайте тем же `->middleware('auth:sanctum')`.
- **CSRF-токен отправлять не нужно:** Laravel 13 видит по заголовку браузера, что запрос пришёл со своего сайта. Браузер шлёт этот заголовок только на `localhost` и по HTTPS, поэтому по адресу вида `http://192.168.0.5:3000` вход ответит 419.
- **`APP_URL` должен совпадать с адресом сайта:** по нему Sanctum узнаёт свой сайт. При другом адресе вошедший пользователь выглядит гостем.
- **Мобильному приложению** нужны токены: добавьте в модель `User` трейт `HasApiTokens` и передавайте токен в заголовке `Authorization: Bearer ...`.

---

## Очередь и расписание

Очередь (`laravel-queue-apache-tcp-vue`) и планировщик (`laravel-scheduler-apache-tcp-vue`) — отдельные контейнеры с тем же образом, что и приложение. Запускать `queue:work` и `schedule:work` руками не нужно.

- **В production после ошибки** задача повторяется до трёх раз, на одну попытку даётся 50 секунд. Нужно больше — поднимите в `docker-compose.prod.yml` `--timeout` и `stop_grace_period` очереди и `retry_after` в `config/queue.php`. Порядок такой: `--timeout` меньше `retry_after`.
- **Не хватает одной очереди** — запустите несколько копий в Dokploy или через `docker compose up --scale`. Планировщик держите в одной копии.

---

## Команды Makefile

`make` или `make help` покажет весь список.

### Управление контейнерами

| Команда | Описание |
|---|---|
| `make setup` | Полная инициализация проекта с нуля |
| `make key` | Напечатать новый APP_KEY для .env.production |
| `make up` | Запустить контейнеры (Dev) |
| `make up-prod` | Собрать и запустить контейнеры (Prod) |
| `make down` | Остановить контейнеры |
| `make down-prod` | Остановить контейнеры (Prod) |
| `make restart` | Перезапустить контейнеры |
| `make build` | Собрать образы (Dev) |
| `make build-prod` | Собрать образы (Prod) |
| `make rebuild` | Пересобрать образы без кэша (Dev) |
| `make rebuild-prod` | Пересобрать prod образы без кэша |
| `make status` | Статус контейнеров |
| `make status-prod` | Статус контейнеров (Prod) |
| `make clean` | Удалить контейнеры и тома |
| `make clean-all` | Полная очистка (контейнеры, образы, тома) |
| `make clean-prod` | Удалить prod контейнеры и тома |
| `make clean-all-prod` | Полная очистка prod (контейнеры, образы, тома) |
| `make dev-reset` | Сброс среды разработки |
| `make prod-reset` | Сброс prod среды |

### Логи

| Команда | Описание |
|---|---|
| `make logs` | Показать логи всех сервисов |
| `make logs-prod` | Показать логи всех сервисов (Prod) |
| `make logs-web` | Просмотр логов сайта (Vue) |
| `make logs-web-prod` | Просмотр логов сайта (Prod) |
| `make logs-app` | Просмотр логов приложения |
| `make logs-app-prod` | Просмотр логов приложения (Prod) |
| `make logs-apache` | Просмотр логов Apache |
| `make logs-apache-prod` | Просмотр логов Apache (Prod) |
| `make logs-queue` | Просмотр логов очереди |
| `make logs-queue-prod` | Просмотр логов очереди (Prod) |
| `make logs-scheduler` | Просмотр логов планировщика |
| `make logs-scheduler-prod` | Просмотр логов планировщика (Prod) |
| `make logs-migrate-prod` | Просмотр логов миграций (Prod) |
| `make logs-postgres` | Просмотр логов PostgreSQL |
| `make logs-postgres-prod` | Просмотр логов PostgreSQL (Prod) |
| `make logs-redis` | Просмотр логов Redis |
| `make logs-redis-prod` | Просмотр логов Redis (Prod) |
| `make logs-pgadmin` | Просмотр логов pgAdmin |

### Shell-доступ

| Команда | Описание |
|---|---|
| `make shell-web` | Войти в контейнер сайта (Vue) |
| `make shell-web-prod` | Войти в контейнер сайта (Prod) |
| `make shell` | Войти в контейнер приложения |
| `make shell-prod` | Войти в контейнер приложения (Prod) |
| `make shell-apache` | Войти в контейнер Apache |
| `make shell-apache-prod` | Войти в контейнер Apache (Prod) |
| `make shell-queue` | Войти в контейнер очереди |
| `make shell-queue-prod` | Войти в контейнер очереди (Prod) |
| `make shell-scheduler` | Войти в контейнер планировщика |
| `make shell-scheduler-prod` | Войти в контейнер планировщика (Prod) |
| `make shell-postgres` | Подключиться к PostgreSQL CLI |
| `make shell-postgres-prod` | Подключиться к PostgreSQL CLI (Prod) |
| `make shell-redis` | Подключиться к Redis CLI |
| `make shell-redis-prod` | Подключиться к Redis CLI (Prod) |

### Laravel, сайт и миграции

| Команда | Описание |
|---|---|
| `make composer-install` | Установить зависимости через Composer |
| `make composer-update` | Обновить зависимости через Composer |
| `make composer-require` | Установить пакет в api (make composer-require PACKAGE=vendor/package) |
| `make composer` | Запустить команду composer (make composer CMD="outdated") |
| `make artisan` | Запустить команду artisan (make artisan CMD="make:model Post -mc") |
| `make tinker` | Запустить Laravel Tinker |
| `make npm-web-install` | Установить NPM зависимости в web |
| `make npm-web-require` | Установить пакет в web (make npm-web-require PACKAGE=@vueuse/core) |
| `make npm-web` | Запустить команду npm в web (make npm-web CMD="outdated") |
| `make migrate` | Запустить миграции |
| `make migrate-status` | Показать, какие миграции выполнены |
| `make rollback` | Откатить миграции |
| `make fresh` | Пересоздать базу и запустить сиды |
| `make test` | Запустить тесты Laravel (PHPUnit) |
| `make test-coverage` | Запустить тесты с покрытием кода |
| `make lint` | Проверить и исправить стиль кода Laravel (Pint) |
| `make test-web` | Запустить тесты сайта (Vitest) |
| `make lint-web` | Проверить и исправить код сайта линтером |
| `make permissions` | Исправить права на storage и bootstrap/cache |
| `make info` | Показать информацию о проекте |
| `make validate` | Проверить доступность сервисов по HTTP |

---

## Тестирование

```bash
make test           # тесты Laravel, папка api/tests/
make test-coverage
make lint           # стиль кода Laravel (Pint)
make test-web       # тесты сайта, папки web/src/**/__tests__/
make lint-web
```

Тесты Laravel работают с SQLite в памяти (`api/phpunit.xml`), базу разработки они не трогают.

---

## Production-деплой

Перед деплоем проверьте:
- `APP_KEY` создан для этого сервера и сохранён в надёжном месте: без него не расшифровать данные;
- `APP_URL` — настоящий адрес сайта с `https://`;
- `DB_PASSWORD` и `REDIS_PASSWORD` длинные и случайные. Пустые compose не примет;
- `MAIL_*` заполнены, если проект отправляет письма. Значение `log` письма не отправляет;
- настроены резервные копии томов `postgres-data-prod` и `storage-app-prod` (загруженные файлы).

### Dokploy

1. Создайте сервис типа **Compose** и укажите файл `docker-compose.prod.yml`.
2. Перенесите значения из `.env.production` в **Environment**. `WEB_PORT` не нужен: порты наружу не открываются.
3. В **Domains** выберите сервис `laravel-web-apache-tcp-vue` и порт `80`. Laravel отдельный домен не нужен: запросы к нему идут через сайт, на `/api/...`. HTTPS и домен берёт на себя Traefik.
4. Если на сервере несколько проектов из этого boilerplate, включите **Isolated Deployments**: имена сервисов у них одинаковые.

Миграции запускаются при каждом деплое сами.

**Если миграция упала,** новая версия не запустится, а старая к этому моменту уже остановлена: сайт не работает до исправления. Посмотрите `make logs-migrate-prod` или логи в Dokploy, исправьте миграцию или верните прошлую версию кода и повторите деплой. Рискованную миграцию сначала проверяйте через `make up-prod`.

---

## Архитектура Docker

```text
                 ┌─────────────┐
                 │   Client    │
                 └──────┬──────┘
                        │ :3000
                 ┌──────▼──────┐
                 │  web, Vue   │  Vite, в prod — Nginx
                 └──────┬──────┘
                        │ /api/**, /sanctum/**, /storage/**
                 ┌──────▼──────┐
                 │    Apache   │
                 └──────┬──────┘
                        │ TCP
                 ┌──────▼──────┐  кладёт задачи   ┌────────────┐
                 │   Laravel   │─────────────────►│ Redis 8.12 │
                 │   PHP-FPM   │                  └─────┬──────┘
                 └──────┬──────┘                        │ забирает
                        │                               │ задачи
                 ┌──────▼──────────┐              ┌─────▼──────┐
                 │ PostgreSQL 18.7 │◄─────────────│  очередь   │
                 └──────▲──────────┘              └────────────┘
                        │
              ┌─────────┴─────────┐
       ┌──────┴──────┐     ┌──────┴──────┐
       │   migrate   │     │ планировщик │
       └─────────────┘     └─────────────┘
      один раз перед
      запуском (prod)
```

В разработке Laravel открыт ещё и напрямую, на порту 8050.

---

## Конфигурация сервисов

- **Сайт** (`laravel-web-apache-tcp-vue`). В разработке это Vite, в production — Nginx с готовыми файлами: Node там не нужен. Если API недоступен, сайт работает и показывает ошибку.
- **Apache** (`laravel-apache-tcp-vue`). Принимает запросы к API, передаёт их в PHP-FPM и отдаёт файлы из `/storage`.
- **Приложение** (`laravel-php-apache-tcp-vue`). PHP-FPM. Число процессов и таймауты — в `api/docker/php/www.conf`.
- **Очередь и планировщик** (`laravel-queue-apache-tcp-vue`, `laravel-scheduler-apache-tcp-vue`). Если процесс упадёт, Docker перезапустит контейнер.
- **Миграции** (`laravel-migrate-apache-tcp-vue`). Только production. Статус `Exited (0)` для него нормальный.
- **PostgreSQL.** Данные в томе `postgres-data`, в production — `postgres-data-prod`.
- **Redis.** Кеш, сессии и очередь. Сохраняет данные на диск.
- **pgAdmin.** Только разработка.

При запуске в production приложение выполняет `php artisan optimize`: запоминает настройки и маршруты, и запросы обрабатываются быстрее. Поэтому `env()` вызывайте только в файлах `config/`, а в остальном коде берите `config()`.

**Адреса для проверки:** `/up` — Laravel запущен, `/api/health` — отвечают ещё и база с Redis.

---

## Отличия от варианта без Vue

| Что | `laravel-starter-apache-tcp` | Здесь |
|---|---|---|
| Код Laravel | в корне | в `api/` |
| Сайт | страницы Laravel (Blade, Inertia, Livewire) | `web/`, сервис `laravel-web-apache-tcp-vue` |
| Настройки | `.env` | `api/.env` |
| Порты в разработке | сайт 8050 | сайт 3000, Laravel 8050 |
| Порт в production | Laravel | только сайт |
| Команды фронтенда | `npm-install`, `npm-require`, `npm`, `logs-node`, `shell-node` | `npm-web-install`, `npm-web-require`, `npm-web`, `logs-web`, `shell-web` |

---

## Troubleshooting

### Сайт не открывается
- `make status`, затем `make logs-web`.
- `port is already allocated` — порт занят. Поменяйте его в `api/.env`.

### Страница пишет «API не отвечает», или `/api/...` отдаёт 502
- `make logs-app` и `make logs-apache`.
- Подробности ошибки Laravel — в `api/storage/logs/laravel.log`.

### Вход отвечает 419
Откройте сайт через `localhost` или HTTPS: см. раздел «Вход через Sanctum».

### Вошёл, а `/api/user` отвечает 401
`APP_URL` не совпадает с адресом сайта в браузере.

### `password authentication failed`
PostgreSQL запоминает пароль при первом запуске. Если поменяли `DB_PASSWORD` позже, верните прежний или удалите данные: `make clean`, затем `make setup`.

### `NOAUTH Authentication required`
Пароль Redis в `api/.env` поменялся, а контейнер остался старый: `make up`.

### Задачи не выполняются
`make logs-queue`. В production очередь помнит старый код до перезапуска, при деплое она перезапускается сама.

### `relation "..." does not exist`
Миграции не выполнены: `make migrate`.

### Нет прав на запись в `storage`
`make permissions`.

### После деплоя открывается старая версия сайта
`index.html` браузер не хранит, а у остальных файлов меняются имена. Если перед сайтом стоит CDN, очистите его кеш.

### Загрузка файла отдаёт 413
Запрос больше 20 МБ. Поднимите предел в `web/docker/nginx/templates/default.conf.template` (`client_max_body_size`), в `php.ini` и `php.prod.ini` (`upload_max_filesize`, `post_max_size`).
