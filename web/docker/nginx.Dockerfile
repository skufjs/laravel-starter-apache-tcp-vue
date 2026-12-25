# ==============================================================================
# Production образ сайта — Nginx (Alpine) с готовыми файлами
# ==============================================================================
# Context: папка web/
# Stages:
#   build       — проверка типов и сборка в dist/
#   production  — Nginx: отдаёт dist/ и передаёт /api/** в Laravel
# ==============================================================================

FROM node:24.24.0-trixie-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . ./
RUN npm run build

# ==============================================================================
# Production образ
# ==============================================================================
FROM nginx:1.31.11-alpine AS production

# Взять адрес DNS-сервера Docker из контейнера: он нужен для адреса Laravel
ENV NGINX_ENTRYPOINT_LOCAL_RESOLVERS=1

# При запуске Nginx сам подставит в шаблон переменные окружения
COPY docker/nginx/templates/ /etc/nginx/templates/

RUN rm -rf /usr/share/nginx/html/*
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
