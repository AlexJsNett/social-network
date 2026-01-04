import { describe, it, expect, vi, beforeEach } from "vitest";
import { readFileSync } from "fs";
import { execSync } from "child_process";
import { generateBuildId, getBuildVersion } from "../lib/build-utils";
// getVersion - внутренняя функция, тестируем через generateBuildId и getBuildVersion

/**
 * Пример тестирования утилитных функций
 *
 * Этот файл демонстрирует базовые паттерны тестирования:
 * - Тестирование чистых функций
 * - Мокирование файловой системы
 * - Тестирование обработки ошибок
 * - Тестирование асинхронных функций
 *
 * Использование:
 * 1. Импортируйте функцию для тестирования
 * 2. Используйте vi.mock() для мокирования зависимостей
 * 3. Тестируйте различные сценарии (успех, ошибки, граничные случаи)
 */

// Мокируем fs модуль
vi.mock("fs", () => ({
  readFileSync: vi.fn(),
}));

// Мокируем child_process
vi.mock("child_process", () => ({
  execSync: vi.fn(),
}));

describe("build-utils", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  // getVersion - внутренняя функция, тестируется косвенно через generateBuildId и getBuildVersion

  describe("generateBuildId", () => {
    it("should use NEXT_PUBLIC_BUILD_ID if set", async () => {
      process.env.NEXT_PUBLIC_BUILD_ID = "custom-build-id";
      const buildId = await generateBuildId();
      expect(buildId).toBe("custom-build-id");
      delete process.env.NEXT_PUBLIC_BUILD_ID;
    });

    it("should use BUILD_VERSION if set", async () => {
      process.env.BUILD_VERSION = "custom-version";
      const buildId = await generateBuildId();
      expect(buildId).toBe("custom-version");
      delete process.env.BUILD_VERSION;
    });

    it("should generate build ID with version and timestamp", async () => {
      const mockPackageJson = { version: "1.0.0" };
      vi.mocked(readFileSync).mockReturnValue(
        JSON.stringify(mockPackageJson) as unknown as string
      );

      const buildId = await generateBuildId("./package.json");
      expect(buildId).toMatch(/^1\.0\.0-\d+$/);
    });
  });

  describe("getBuildVersion", () => {
    it("should return version from script execution", () => {
      // execSync with encoding: "utf-8" returns string, not Buffer
      vi.mocked(execSync).mockReturnValue("1.0.0-1234567890");

      const version = getBuildVersion("./package.json");
      expect(version).toBe("1.0.0-1234567890");
    });

    it("should fallback to default if script fails", () => {
      vi.mocked(execSync).mockImplementation(() => {
        throw new Error("Script failed");
      });

      const mockPackageJson = { version: "2.0.0" };
      vi.mocked(readFileSync).mockReturnValue(
        JSON.stringify(mockPackageJson) as unknown as string
      );

      const version = getBuildVersion("./package.json");
      expect(version).toMatch(/^2\.0\.0-\d+$/);
    });
  });
});

/**
 * Пример теста для функции с побочными эффектами:
 *
 * describe("saveToFile", () => {
 *   it("should write data to file", () => {
 *     const writeFileSync = vi.fn();
 *     vi.mock("fs", () => ({ writeFileSync }));
 *
 *     saveToFile("test.txt", "content");
 *     expect(writeFileSync).toHaveBeenCalledWith("test.txt", "content");
 *   });
 * });
 */

/**
 * Пример теста для функции с async операциями:
 *
 * describe("fetchData", () => {
 *   it("should fetch and return data", async () => {
 *     const mockData = { id: 1, name: "test" };
 *     global.fetch = vi.fn().mockResolvedValue({
 *       json: async () => mockData,
 *     });
 *
 *     const result = await fetchData("/api/data");
 *     expect(result).toEqual(mockData);
 *   });
 * });
 */
