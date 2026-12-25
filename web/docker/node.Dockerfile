# ==============================================================================
# Образ Node.js для Vue — Node 24 LTS (Debian slim), только разработка
# ==============================================================================
# Context: папка web/
# Production собирает отдельный файл: nginx.Dockerfile
# ==============================================================================

FROM node:24.24.0-trixie-slim AS development

ENV NODE_ENV=development

WORKDIR /app
RUN chown node:node /app
USER node

EXPOSE 5173

# Код приходит с хоста, node_modules живут в томе
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci

CMD ["npm", "run", "dev"]
