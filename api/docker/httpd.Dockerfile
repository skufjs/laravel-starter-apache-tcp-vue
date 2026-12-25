# ==============================================================================
# Образ Apache (Laravel API)
# ==============================================================================
# Context: папка api/
# Stages:
#   httpd-base   — Apache с нашими настройками
#   development  — код монтируется с хоста
#   production   — папка public/ внутри образа
# ==============================================================================

FROM httpd:2.4.72-alpine3.25 AS httpd-base

WORKDIR /var/www/laravel
COPY docker/httpd/conf/httpd.conf /usr/local/apache2/conf/httpd.conf

EXPOSE 80

FROM httpd-base AS development

FROM httpd-base AS production

COPY public ./public
RUN ln -s /var/www/laravel/storage/app/public public/storage
