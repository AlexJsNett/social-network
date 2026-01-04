# 🚀 Improvements & Optimization Guide

Руководство по улучшению проекта с конкретными командами и инструкциями.

---

## 📦 Bundle Analysis

### Установка Bundle Analyzer

```bash
# Установить bundle analyzer для Next.js
cd apps/web
pnpm add -D @next/bundle-analyzer
```

### Настройка

Добавить в `apps/web/next.config.ts`:

```typescript
const withBundleAnalyzer = require("@next/bundle-analyzer")({
  enabled: process.env.ANALYZE === "true",
});

const nextConfig: NextConfig = {
  // ... existing config
};

export default process.env.ANALYZE === "true"
  ? withBundleAnalyzer(nextConfig)
  : nextConfig;
```

### Использование

```bash
# Запустить анализ бандла
cd apps/web
ANALYZE=true pnpm build

# Или добавить скрипт в package.json:
# "analyze": "ANALYZE=true next build"
```

---

## ⚡ Turbopack (Next.js 16)

### Использование Turbopack для ускорения разработки

```bash
# Запустить dev сервер с Turbopack
cd apps/web
pnpm dev --turbo

# Или обновить скрипт в package.json:
# "dev": "next dev --turbo"
```

**Преимущества:**

- До 10x быстрее сборка
- Быстрее HMR (Hot Module Replacement)
- Лучшая производительность в больших проектах

---

## 🔄 Обновление зависимостей

### Проверка устаревших пакетов

```bash
# Проверить устаревшие пакеты
pnpm outdated

# Проверить уязвимости безопасности
pnpm audit

# Исправить уязвимости (автоматически)
pnpm audit --fix
```

### Обновление всех зависимостей

```bash
# Обновить все зависимости до последних версий
pnpm update --latest

# Обновить конкретный пакет
pnpm update <package-name>@latest

# Обновить зависимости в конкретном workspace
cd apps/web
pnpm update --latest
```

### Обновление Next.js

```bash
cd apps/web
pnpm add next@latest react@latest react-dom@latest
```

### Обновление Express

```bash
cd apps/api
pnpm add express@latest
```

---

## 🧪 Тестирование

### Установка Vitest (рекомендуется)

```bash
# В корне проекта
pnpm add -D -w vitest @vitest/ui @testing-library/react @testing-library/jest-dom

# Для API тестов
cd apps/api
pnpm add -D supertest @types/supertest
```

### Настройка Vitest

Создать `vitest.config.ts` в корне:

```typescript
import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    globals: true,
    environment: "jsdom",
    setupFiles: ["./vitest.setup.ts"],
  },
});
```

### Команды для тестирования

```bash
# Запустить все тесты
pnpm test

# Запустить тесты в watch режиме
pnpm test:watch

# Запустить тесты с coverage
pnpm test:coverage

# Запустить тесты в UI режиме
pnpm test:ui
```

Добавить в `package.json`:

```json
{
  "scripts": {
    "test": "vitest",
    "test:watch": "vitest --watch",
    "test:coverage": "vitest --coverage",
    "test:ui": "vitest --ui"
  }
}
```

---

## 🔍 Code Quality Tools

### Установка дополнительных инструментов

```bash
# Bundle size monitoring
pnpm add -D -w bundlewatch

# Dead code elimination check
pnpm add -D -w depcheck

# Type coverage
pnpm add -D -w type-coverage
```

### Использование

```bash
# Проверить неиспользуемые зависимости
pnpm exec depcheck

# Проверить покрытие типами
pnpm exec type-coverage

# Проверить размер бандла
pnpm exec bundlewatch
```

---

## 🐳 Docker

### Создание Dockerfile для API

Создать `apps/api/Dockerfile`:

```dockerfile
FROM node:20-alpine AS base

# Install dependencies
FROM base AS deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
COPY apps/api/package.json ./apps/api/
COPY packages/shared/package.json ./packages/shared/
RUN corepack enable pnpm && pnpm install --frozen-lockfile

# Build
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN pnpm build --filter=api

# Production
FROM base AS runner
WORKDIR /app
ENV NODE_ENV=production
COPY --from=builder /app/apps/api/dist ./dist
COPY --from=builder /app/apps/api/package.json ./
COPY --from=builder /app/node_modules ./node_modules
EXPOSE 4000
CMD ["node", "dist/app.js"]
```

### Создание Dockerfile для Web

Создать `apps/web/Dockerfile`:

```dockerfile
FROM node:20-alpine AS base

# Install dependencies
FROM base AS deps
WORKDIR /app
COPY package.json pnpm-lock.yaml ./
COPY apps/web/package.json ./apps/web/
COPY packages/shared/package.json ./packages/shared/
RUN corepack enable pnpm && pnpm install --frozen-lockfile

# Build
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN pnpm build --filter=web

# Production
FROM base AS runner
WORKDIR /app
ENV NODE_ENV=production
COPY --from=builder /app/apps/web/.next/standalone ./
COPY --from=builder /app/apps/web/.next/static ./apps/web/.next/static
COPY --from=builder /app/apps/web/public ./apps/web/public
EXPOSE 3000
CMD ["node", "apps/web/server.js"]
```

### Docker Compose

Создать `docker-compose.yml`:

```yaml
version: "3.8"

services:
  api:
    build:
      context: .
      dockerfile: apps/api/Dockerfile
    ports:
      - "4000:4000"
    environment:
      - NODE_ENV=production
      - PORT=4000
    env_file:
      - apps/api/.env

  web:
    build:
      context: .
      dockerfile: apps/web/Dockerfile
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - NEXT_PUBLIC_API_URL=http://api:4000
    depends_on:
      - api
```

### Команды Docker

```bash
# Собрать образы
docker-compose build

# Запустить все сервисы
docker-compose up

# Запустить в фоне
docker-compose up -d

# Остановить
docker-compose down

# Просмотреть логи
docker-compose logs -f
```

---

## 🔄 CI/CD (GitHub Actions)

### Создание workflow

Создать `.github/workflows/ci.yml`:

```yaml
name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  lint-and-type-check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v2
        with:
          version: 9.0.0
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: "pnpm"
      - run: pnpm install --frozen-lockfile
      - run: pnpm lint
      - run: pnpm type-check
      - run: pnpm format:check

  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v2
        with:
          version: 9.0.0
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: "pnpm"
      - run: pnpm install --frozen-lockfile
      - run: pnpm test
      - run: pnpm test:coverage
      - uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info

  build:
    runs-on: ubuntu-latest
    needs: [lint-and-type-check, test]
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v2
        with:
          version: 9.0.0
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: "pnpm"
      - run: pnpm install --frozen-lockfile
      - run: pnpm build
      - name: Upload build artifacts
        uses: actions/upload-artifact@v3
        with:
          name: build-artifacts
          path: |
            apps/api/dist
            apps/web/.next

  security-audit:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: pnpm/action-setup@v2
        with:
          version: 9.0.0
      - uses: actions/setup-node@v4
        with:
          node-version: 20
          cache: "pnpm"
      - run: pnpm install --frozen-lockfile
      - run: pnpm audit --audit-level=moderate
```

---

## 📊 Monitoring & Analytics

### Установка Sentry (Error Tracking)

```bash
# Для Next.js
cd apps/web
pnpm add @sentry/nextjs

# Для Express
cd apps/api
pnpm add @sentry/node
```

### Настройка Sentry

```bash
# Инициализация Sentry для Next.js
cd apps/web
pnpm exec @sentry/wizard@latest -i nextjs

# Инициализация Sentry для Express
cd apps/api
pnpm exec @sentry/wizard@latest -i node
```

### Установка Web Vitals

```bash
cd apps/web
pnpm add @next/third-parties
```

Добавить в `apps/web/src/app/layout.tsx`:

```typescript
import { GoogleAnalytics } from "@next/third-parties/google";

export default function RootLayout({ children }) {
  return (
    <html>
      <body>
        {children}
        <GoogleAnalytics gaId="G-XXXXXXXXXX" />
      </body>
    </html>
  );
}
```

---

## 🗄️ Database Setup

### PostgreSQL с Prisma

```bash
# Установить Prisma
cd apps/api
pnpm add prisma @prisma/client
pnpm add -D prisma

# Инициализировать Prisma
pnpm exec prisma init

# Создать миграцию
pnpm exec prisma migrate dev --name init

# Генерировать Prisma Client
pnpm exec prisma generate
```

### MongoDB с Mongoose

```bash
cd apps/api
pnpm add mongoose
pnpm add -D @types/mongoose
```

---

## 🔐 Authentication Setup

### JWT Authentication

```bash
cd apps/api
pnpm add jsonwebtoken bcryptjs
pnpm add -D @types/jsonwebtoken @types/bcryptjs
```

### NextAuth.js (для Next.js)

```bash
cd apps/web
pnpm add next-auth
```

---

## ✅ Validation Setup

### Zod (рекомендуется)

```bash
# В shared package для переиспользования
cd packages/shared
pnpm add zod

# В API для валидации
cd apps/api
pnpm add zod
```

### Пример использования

```typescript
import { z } from "zod";

export const createUserSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
  name: z.string().min(2),
});
```

---

## 📚 API Documentation

### Swagger/OpenAPI

```bash
cd apps/api
pnpm add swagger-ui-express swagger-jsdoc
pnpm add -D @types/swagger-ui-express @types/swagger-jsdoc
```

### tRPC (альтернатива)

```bash
# Установить tRPC
pnpm add -w @trpc/server @trpc/client @trpc/react-query @trpc/next
```

---

## 🎨 Storybook

### Установка

```bash
cd apps/web
pnpm add -D @storybook/react @storybook/react-vite storybook
pnpm exec storybook init
```

### Команды

```bash
# Запустить Storybook
pnpm storybook

# Собрать Storybook
pnpm build-storybook
```

---

## 🧪 E2E Testing

### Playwright (рекомендуется)

```bash
# Установить Playwright
pnpm add -D -w @playwright/test
pnpm exec playwright install
```

### Cypress (альтернатива)

```bash
cd apps/web
pnpm add -D cypress
pnpm exec cypress open
```

---

## 🔍 Performance Monitoring

### Lighthouse CI

```bash
pnpm add -D -w @lhci/cli
```

Создать `lighthouserc.js`:

```javascript
module.exports = {
  ci: {
    collect: {
      url: ["http://localhost:3000"],
      startServerCommand: "pnpm start",
    },
    assert: {
      assertions: {
        "categories:performance": ["error", { minScore: 0.9 }],
        "categories:accessibility": ["error", { minScore: 0.9 }],
      },
    },
  },
};
```

---

## 📦 Dependency Management

### Обновление всех зависимостей

```bash
# Использовать pnpm-update для автоматического обновления
pnpm add -D -w pnpm-update
pnpm exec pnpm-update
```

### Проверка лицензий

```bash
pnpm add -D -w license-checker
pnpm exec license-checker --summary
```

---

## 🚀 Quick Commands Reference

```bash
# Development
pnpm dev                    # Запустить все в dev режиме
pnpm dev --turbo           # С Turbopack (быстрее)

# Building
pnpm build                  # Собрать все
ANALYZE=true pnpm build    # С анализом бандла

# Testing
pnpm test                   # Запустить тесты
pnpm test:watch            # Watch режим
pnpm test:coverage         # С покрытием

# Quality
pnpm lint                   # Линтинг
pnpm type-check            # Проверка типов
pnpm format                # Форматирование
pnpm audit                 # Проверка безопасности

# Docker
docker-compose up          # Запустить в Docker
docker-compose build       # Собрать образы

# Updates
pnpm outdated              # Проверить устаревшие
pnpm update --latest       # Обновить все
pnpm audit --fix           # Исправить уязвимости
```

---

## 📝 Next Steps

1. **Выбрать приоритетные улучшения** из списка выше
2. **Установить необходимые инструменты** используя команды
3. **Настроить CI/CD** для автоматизации
4. **Добавить мониторинг** для production
5. **Настроить тестирование** перед началом разработки

Для детальной оценки проекта см. [PROJECT_ASSESSMENT.md](./PROJECT_ASSESSMENT.md)
