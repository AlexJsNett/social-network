# 🧪 Testing Guide

Руководство по тестированию проекта с примерами и лучшими практиками.

---

## 📋 Содержание

- [Быстрый старт](#быстрый-старт)
- [Структура тестов](#структура-тестов)
- [Backend тесты](#backend-тесты)
- [Frontend тесты](#frontend-тесты)
- [Shared тесты](#shared-тесты)
- [Паттерны и примеры](#паттерны-и-примеры)
- [Команды](#команды)

---

## 🚀 Быстрый старт

### Установка зависимостей

```bash
pnpm install
```

### Запуск тестов

```bash
# Запустить все тесты
pnpm test

# Запустить тесты в watch режиме
pnpm test:watch

# Запустить тесты с coverage
pnpm test:coverage
```

### Запуск тестов для конкретного пакета

```bash
# Backend
cd apps/api
pnpm test

# Frontend
cd apps/web
pnpm test

# Shared
cd packages/shared
pnpm test
```

---

## 📁 Структура тестов

```
social-network/
├── apps/
│   ├── api/
│   │   ├── src/
│   │   │   ├── __tests__/
│   │   │   │   ├── setup.ts          # Настройка для тестов
│   │   │   │   └── api.test.ts      # Тесты API endpoints
│   │   │   └── app.ts
│   │   └── vitest.config.ts
│   └── web/
│       ├── src/
│       │   ├── __tests__/
│       │   │   ├── setup.ts          # Настройка для тестов
│       │   │   └── components/
│       │   │       └── Home.test.tsx # Тесты компонентов
│       │   └── app/
│       └── vitest.config.ts
└── packages/
    └── shared/
        ├── src/
        │   ├── __tests__/
        │   │   └── build-utils.test.ts # Тесты утилит
        │   └── lib/
        └── vitest.config.ts
```

---

## 🔧 Backend тесты

### Пример: Тестирование API endpoints

Файл: `apps/api/src/__tests__/api.test.ts`

```typescript
import { describe, it, expect } from "vitest";
import request from "supertest";
import { app } from "../app";

describe("GET /api/health", () => {
  it("should return 200 and health status", async () => {
    const response = await request(app).get("/api/health");

    expect(response.status).toBe(200);
    expect(response.body).toHaveProperty("status", "ok");
  });
});
```

### Паттерны для backend тестов

#### 1. Тестирование GET endpoints

```typescript
describe("GET /api/users", () => {
  it("should return list of users", async () => {
    const response = await request(app).get("/api/users");

    expect(response.status).toBe(200);
    expect(Array.isArray(response.body)).toBe(true);
  });
});
```

#### 2. Тестирование POST endpoints

```typescript
describe("POST /api/users", () => {
  it("should create a new user", async () => {
    const newUser = {
      name: "John Doe",
      email: "john@example.com",
    };

    const response = await request(app)
      .post("/api/users")
      .send(newUser)
      .set("Content-Type", "application/json");

    expect(response.status).toBe(201);
    expect(response.body).toHaveProperty("id");
    expect(response.body.name).toBe(newUser.name);
  });
});
```

#### 3. Тестирование валидации

```typescript
describe("POST /api/users", () => {
  it("should reject invalid email", async () => {
    const invalidUser = {
      name: "John",
      email: "invalid-email",
    };

    const response = await request(app).post("/api/users").send(invalidUser);

    expect(response.status).toBe(400);
    expect(response.body).toHaveProperty("error");
  });
});
```

#### 4. Тестирование аутентификации

```typescript
describe("GET /api/protected", () => {
  it("should require authentication", async () => {
    const response = await request(app).get("/api/protected");

    expect(response.status).toBe(401);
  });

  it("should allow access with valid token", async () => {
    const token = "valid-token";
    const response = await request(app)
      .get("/api/protected")
      .set("Authorization", `Bearer ${token}`);

    expect(response.status).toBe(200);
  });
});
```

---

## ⚛️ Frontend тесты

### Пример: Тестирование React компонентов

Файл: `apps/web/src/__tests__/components/Home.test.tsx`

```typescript
import { describe, it, expect } from "vitest";
import { render, screen } from "@testing-library/react";
import Home from "../../app/page";

describe("Home Component", () => {
  it("should render without crashing", () => {
    render(<Home />);
    expect(screen.getByText("Home")).toBeInTheDocument();
  });
});
```

### Паттерны для frontend тестов

#### 1. Тестирование рендеринга

```typescript
describe("UserCard Component", () => {
  it("should display user information", () => {
    const user = { name: "John", email: "john@example.com" };
    render(<UserCard user={user} />);

    expect(screen.getByText("John")).toBeInTheDocument();
    expect(screen.getByText("john@example.com")).toBeInTheDocument();
  });
});
```

#### 2. Тестирование интерактивности

```typescript
import { userEvent } from "@testing-library/user-event";

describe("Button Component", () => {
  it("should call onClick when clicked", async () => {
    const handleClick = vi.fn();
    const user = userEvent.setup();

    render(<Button onClick={handleClick}>Click me</Button>);

    await user.click(screen.getByRole("button"));
    expect(handleClick).toHaveBeenCalledTimes(1);
  });
});
```

#### 3. Тестирование форм

```typescript
describe("LoginForm Component", () => {
  it("should submit form with valid data", async () => {
    const handleSubmit = vi.fn();
    const user = userEvent.setup();

    render(<LoginForm onSubmit={handleSubmit} />);

    await user.type(screen.getByLabelText("Email"), "test@example.com");
    await user.type(screen.getByLabelText("Password"), "password123");
    await user.click(screen.getByRole("button", { name: /submit/i }));

    expect(handleSubmit).toHaveBeenCalledWith({
      email: "test@example.com",
      password: "password123",
    });
  });
});
```

#### 4. Тестирование с моками

```typescript
import { vi } from "vitest";

vi.mock("../../hooks/useAuth", () => ({
  useAuth: () => ({
    user: { id: "1", name: "John" },
    isLoading: false,
  }),
}));

describe("Profile Component", () => {
  it("should display user profile", () => {
    render(<Profile />);
    expect(screen.getByText("John")).toBeInTheDocument();
  });
});
```

---

## 📦 Shared тесты

### Пример: Тестирование утилитных функций

Файл: `packages/shared/src/__tests__/build-utils.test.ts`

```typescript
import { describe, it, expect, vi } from "vitest";
import { getVersion } from "../lib/build-utils";

vi.mock("fs", () => ({
  readFileSync: vi.fn(),
}));

describe("getVersion", () => {
  it("should return version from package.json", () => {
    const mockPackageJson = { version: "1.2.3" };
    vi.mocked(readFileSync).mockReturnValue(
      JSON.stringify(mockPackageJson) as any
    );

    const version = getVersion("./package.json");
    expect(version).toBe("1.2.3");
  });
});
```

### Паттерны для shared тестов

#### 1. Тестирование чистых функций

```typescript
describe("formatDate", () => {
  it("should format date correctly", () => {
    const date = new Date("2024-01-01");
    const formatted = formatDate(date);
    expect(formatted).toBe("01.01.2024");
  });
});
```

#### 2. Тестирование обработки ошибок

```typescript
describe("parseJSON", () => {
  it("should parse valid JSON", () => {
    const result = parseJSON('{"key": "value"}');
    expect(result).toEqual({ key: "value" });
  });

  it("should throw error for invalid JSON", () => {
    expect(() => parseJSON("invalid")).toThrow();
  });
});
```

---

## 🎯 Паттерны и примеры

### 1. Arrange-Act-Assert (AAA)

```typescript
it("should calculate total price", () => {
  // Arrange - подготовка данных
  const items = [
    { price: 10, quantity: 2 },
    { price: 5, quantity: 3 },
  ];

  // Act - выполнение действия
  const total = calculateTotal(items);

  // Assert - проверка результата
  expect(total).toBe(35);
});
```

### 2. Тестирование асинхронного кода

```typescript
it("should fetch user data", async () => {
  const userId = "123";
  const user = await fetchUser(userId);

  expect(user).toHaveProperty("id", userId);
  expect(user).toHaveProperty("name");
});
```

### 3. Использование beforeEach/afterEach

```typescript
describe("Database operations", () => {
  let db: Database;

  beforeEach(() => {
    db = createTestDatabase();
  });

  afterEach(() => {
    db.cleanup();
  });

  it("should insert record", () => {
    db.insert({ id: "1", name: "Test" });
    expect(db.find("1")).toBeDefined();
  });
});
```

### 4. Параметризованные тесты

```typescript
describe.each([
  ["admin", true],
  ["user", false],
  ["guest", false],
])("checkPermission for %s", (role, expected) => {
  it(`should return ${expected}`, () => {
    expect(checkPermission(role)).toBe(expected);
  });
});
```

---

## 📝 Команды

### Основные команды

```bash
# Запустить все тесты
pnpm test

# Запустить тесты в watch режиме
pnpm test:watch

# Запустить тесты с coverage
pnpm test:coverage

# Запустить тесты для конкретного файла
pnpm test api.test.ts

# Запустить тесты с фильтром
pnpm test -t "should return 200"
```

### Запуск тестов в UI режиме

```bash
# Открыть Vitest UI
pnpm test:ui
```

### Coverage отчеты

После запуска `pnpm test:coverage` отчеты будут доступны в:

- `coverage/index.html` - HTML отчет
- `coverage/coverage-final.json` - JSON отчет

---

## 🔍 Best Practices

### 1. Именование тестов

✅ Хорошо:

```typescript
it("should return 200 when user is authenticated", () => {});
it("should throw error when email is invalid", () => {});
```

❌ Плохо:

```typescript
it("test1", () => {});
it("works", () => {});
```

### 2. Один assertion на тест (когда возможно)

✅ Хорошо:

```typescript
it("should return user with correct id", () => {
  const user = getUser("123");
  expect(user.id).toBe("123");
});
```

### 3. Используйте описательные сообщения

```typescript
expect(result).toBe(expected); // ✅
expect(result).toBeTruthy(); // ❌ (менее информативно)
```

### 4. Изолируйте тесты

Каждый тест должен быть независимым и не зависеть от других тестов.

### 5. Тестируйте поведение, а не реализацию

✅ Хорошо:

```typescript
it("should display error message when login fails", () => {});
```

❌ Плохо:

```typescript
it("should call setError function", () => {});
```

---

## 📚 Дополнительные ресурсы

- [Vitest Documentation](https://vitest.dev/)
- [React Testing Library](https://testing-library.com/react)
- [Supertest Documentation](https://github.com/visionmedia/supertest)
- [Testing Best Practices](https://kentcdodds.com/blog/common-mistakes-with-react-testing-library)

---

## 🆘 Troubleshooting

### Тесты не запускаются

```bash
# Очистить кеш
rm -rf node_modules
pnpm install
```

### Проблемы с импортами

Убедитесь, что пути в `vitest.config.ts` настроены правильно.

### Проблемы с моками

Убедитесь, что моки определены до импорта модулей.

---

## ✅ Чеклист для новых тестов

- [ ] Тест имеет описательное имя
- [ ] Тест изолирован от других тестов
- [ ] Используется паттерн AAA (Arrange-Act-Assert)
- [ ] Тестируется как успешный сценарий, так и ошибки
- [ ] Тест запускается и проходит
- [ ] Код покрыт тестами (минимум 70% для критичных частей)

---

**Готово!** Теперь вы можете создавать тесты, используя примеры выше как шаблоны.
