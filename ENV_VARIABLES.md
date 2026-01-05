# 🔐 Environment Variables Guide

Руководство по работе с переменными окружения в монорепозитории.

---

## 📋 Где добавлять переменные окружения

### 1. **Для локальной разработки (dev)**

Создайте `.env` файлы в директориях приложений:

**`apps/api/.env`** - для Backend (API)

```env
PORT=4000
NODE_ENV=development
CORS_ORIGIN=http://localhost:3000
```

**`apps/web/.env`** - для Frontend (Web)

```env
NEXT_PUBLIC_APP_URL=http://localhost:3000
```

> ⚠️ **Важно:** `.env` файлы не должны быть в git! Они уже добавлены в `.gitignore`.

---

### 2. **Для сборки (build)**

Если переменные нужны во время **build** процесса, их нужно добавить в `turbo.json`:

```json
{
  "tasks": {
    "build": {
      "env": [
        "NEXT_PUBLIC_BUILD_ID", // Для Web (используется в браузере)
        "BUILD_VERSION", // Для API
        "BUILD_MODE", // Для оптимизации вывода
        "ВАША_НОВАЯ_ПЕРЕМЕННАЯ" // Добавьте сюда
      ]
    }
  }
}
```

> 💡 **Почему:** Turbo должен знать, какие переменные влияют на результат сборки для правильного кеширования.

---

### 3. **Для разработки (dev)**

Если переменные нужны во время **dev** процесса, добавьте их в `turbo.json`:

```json
{
  "tasks": {
    "dev": {
      "env": ["NODE_ENV", "PORT", "CORS_ORIGIN", "ВАША_НОВАЯ_ПЕРЕМЕННАЯ"]
    }
  }
}
```

---

### 4. **Для тестов (test)**

Для тестов переменные можно установить:

- В `.env.test` файлах
- В `src/__tests__/setup.ts` (для API)
- В `vitest.config.ts` через `define`

---

## 🔍 Типы переменных

### **Backend (API)**

**Обычные переменные** - доступны только на сервере:

```env
PORT=4000
NODE_ENV=production
CORS_ORIGIN=https://example.com
DATABASE_URL=postgresql://...
API_KEY=secret-key
```

**Как использовать:**

```typescript
const port = process.env.PORT || 4000;
```

---

### **Frontend (Web)**

**Публичные переменные** (начинаются с `NEXT_PUBLIC_`) - доступны в браузере:

```env
NEXT_PUBLIC_APP_URL=http://localhost:3000
NEXT_PUBLIC_API_URL=http://localhost:4000
```

**Серверные переменные** - доступны только на сервере Next.js:

```env
DATABASE_URL=postgresql://...
SECRET_KEY=secret-key
```

**Как использовать:**

В браузере:

```typescript
const apiUrl = process.env.NEXT_PUBLIC_API_URL;
```

На сервере (Server Components, API Routes):

```typescript
const dbUrl = process.env.DATABASE_URL;
```

> ⚠️ **Безопасность:** Никогда не используйте `NEXT_PUBLIC_` для секретных ключей!

---

## 📝 Примеры

### Пример 1: Добавить новую переменную для API

1. **Создайте/обновите `.env` файл:**

   ```bash
   # apps/api/.env
   DATABASE_URL=postgresql://user:password@localhost:5432/dbname
   ```

2. **Если используется в build, добавьте в `turbo.json`:**

   ```json
   {
     "tasks": {
       "build": {
         "env": ["BUILD_VERSION", "DATABASE_URL"]
       }
     }
   }
   ```

3. **Используйте в коде:**
   ```typescript
   const dbUrl = process.env.DATABASE_URL;
   ```

---

### Пример 2: Добавить публичную переменную для Web

1. **Создайте/обновите `.env` файл:**

   ```bash
   # apps/web/.env
   NEXT_PUBLIC_API_URL=http://localhost:4000
   ```

2. **Добавьте в `turbo.json`:**

   ```json
   {
     "tasks": {
       "build": {
         "env": ["NEXT_PUBLIC_BUILD_ID", "NEXT_PUBLIC_API_URL"]
       },
       "dev": {
         "env": ["NEXT_PUBLIC_API_URL"]
       }
     }
   }
   ```

3. **Используйте в коде:**
   ```typescript
   const apiUrl = process.env.NEXT_PUBLIC_API_URL;
   ```

---

### Пример 3: Переменные для всех задач

Если переменная нужна везде, добавьте её во все задачи:

```json
{
  "tasks": {
    "build": {
      "env": ["NODE_ENV", "YOUR_VAR"]
    },
    "dev": {
      "env": ["NODE_ENV", "YOUR_VAR"]
    },
    "test": {
      "env": ["NODE_ENV", "YOUR_VAR"]
    }
  }
}
```

---

## ✅ Чеклист при добавлении новой переменной

- [ ] Создал `.env` файл (если нужно для dev)
- [ ] Добавил переменную в `turbo.json` → `tasks.{task}.env` (если используется в build/test/dev)
- [ ] Добавил `.env.example` (с пустыми значениями для примера)
- [ ] Использовал `NEXT_PUBLIC_` префикс для публичных переменных Web
- [ ] Не использовал `NEXT_PUBLIC_` для секретных данных
- [ ] Добавил в `.gitignore` (`.env` файлы должны быть там)

---

## 🚨 Частые ошибки

**Ошибка:** Переменная не работает в build
**Решение:** Добавьте её в `turbo.json` → `tasks.build.env`

**Ошибка:** `NEXT_PUBLIC_*` переменная не видна в браузере
**Решение:** Убедитесь что она установлена перед запуском `next build` или `next dev`

**Ошибка:** Переменная не работает в dev режиме
**Решение:** Перезапустите dev сервер после изменения `.env` файла

---

## 📚 Дополнительная информация

- **Next.js Environment Variables:** https://nextjs.org/docs/app/building-your-application/configuring/environment-variables
- **Turbo Environment Variables:** https://turbo.build/repo/docs/core-concepts/env-vars
- **dotenv (для API):** https://github.com/motdotla/dotenv
