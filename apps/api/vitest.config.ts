import { defineConfig } from "vitest/config";

/**
 * Vitest конфигурация для Express API
 *
 * ВАЖНО: Vite здесь используется ТОЛЬКО для тестов (Vitest использует Vite под капотом).
 * Для сборки Express используется tsup (см. tsup.config.ts).
 *
 * Vite ≠ сборщик для Express
 * Vite = только для тестов (через Vitest)
 */
export default defineConfig({
  test: {
    globals: true,
    environment: "node",
    setupFiles: ["./src/__tests__/setup.ts"],
    // Компактный вывод во время build
    reporters:
      process.env.CI || process.env.BUILD_MODE ? ["basic"] : ["verbose"],
    coverage: {
      provider: "v8",
      reporter: ["text", "json", "html"],
      exclude: [
        "node_modules/",
        "dist/",
        "**/*.config.{js,ts}",
        "**/__tests__/**",
      ],
    },
  },
});
