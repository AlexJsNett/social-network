import { defineConfig } from "vitest/config";

export default defineConfig({
  test: {
    globals: true,
    environment: "node",
    // Компактный вывод во время build
    reporters:
      process.env.CI || process.env.BUILD_MODE ? ["basic"] : ["verbose"],
    coverage: {
      provider: "v8",
      reporter: ["text", "json", "html"],
      exclude: ["node_modules/", "**/*.config.{js,ts}", "**/__tests__/**"],
    },
  },
});
