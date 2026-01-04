import cors from "cors";
import express from "express";
import rateLimit from "express-rate-limit";
import helmet from "helmet";
import request from "supertest";
import { describe, it, expect, beforeAll } from "vitest";

/**
 * Пример тестирования API endpoints
 *
 * Этот файл демонстрирует базовые паттерны тестирования API:
 * - Тестирование health check endpoint
 * - Тестирование security headers
 * - Тестирование CORS
 * - Тестирование rate limiting
 *
 * Использование:
 * 1. Скопируйте структуру теста для новых endpoints
 * 2. Адаптируйте под ваши конкретные endpoints
 * 3. Добавьте больше assertions по мере необходимости
 */

// Создаем тестовое приложение (можно вынести в отдельный файл)
function createTestApp() {
  const app = express();

  app.use(
    helmet({
      contentSecurityPolicy: false, // Отключаем для тестов
    })
  );

  app.use(cors({ origin: "http://localhost:3000" }));

  // Rate limiter для тестов (более мягкий)
  app.use(
    rateLimit({
      windowMs: 15 * 60 * 1000,
      max: 1000,
      standardHeaders: true,
      legacyHeaders: false,
    })
  );

  app.use(express.json());

  // Тестовые endpoints
  app.get("/api/health", (_, res) => {
    res.json({ status: "ok", version: "1.0.0-test" });
  });

  app.get("/api/test", (_, res) => {
    res.json({ message: "test endpoint" });
  });

  app.post("/api/test", (req, res) => {
    res.json({ received: req.body });
  });

  return app;
}

describe("API Endpoints", () => {
  let app: express.Application;

  beforeAll(() => {
    app = createTestApp();
  });

  describe("GET /api/health", () => {
    it("should return 200 and health status", async () => {
      const response = await request(app).get("/api/health");

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty("status", "ok");
      expect(response.body).toHaveProperty("version");
    });

    it("should have correct content-type", async () => {
      const response = await request(app).get("/api/health");

      expect(response.headers["content-type"]).toMatch(/json/);
    });
  });

  describe("Security Headers", () => {
    it("should include security headers", async () => {
      const response = await request(app).get("/api/health");

      // Helmet добавляет эти заголовки
      expect(response.headers["x-content-type-options"]).toBe("nosniff");
      expect(response.headers["x-frame-options"]).toBeDefined();
    });
  });

  describe("CORS", () => {
    it("should allow requests from allowed origin", async () => {
      const response = await request(app)
        .get("/api/health")
        .set("Origin", "http://localhost:3000");

      expect(response.status).toBe(200);
    });
  });

  describe("POST /api/test", () => {
    it("should accept JSON body", async () => {
      const testData = { name: "test", value: 123 };

      const response = await request(app)
        .post("/api/test")
        .send(testData)
        .set("Content-Type", "application/json");

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty("received");
      expect(response.body.received).toEqual(testData);
    });

    it("should reject invalid JSON", async () => {
      const response = await request(app)
        .post("/api/test")
        .send("invalid json")
        .set("Content-Type", "application/json");

      // Express вернет 400 для невалидного JSON
      expect([400, 500]).toContain(response.status);
    });
  });

  describe("Rate Limiting", () => {
    it("should allow requests within limit", async () => {
      // Делаем несколько запросов
      for (let i = 0; i < 10; i++) {
        const response = await request(app).get("/api/test");
        expect(response.status).toBe(200);
      }
    });
  });
});

/**
 * Пример теста для реального приложения:
 *
 * import { app } from "../app";
 *
 * describe("Real API", () => {
 *   it("should return health status", async () => {
 *     const response = await request(app).get("/api/health");
 *     expect(response.status).toBe(200);
 *   });
 * });
 */
