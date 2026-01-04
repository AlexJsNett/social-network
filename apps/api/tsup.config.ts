import { defineConfig } from "tsup";

export default defineConfig({
  entry: ["src/app.ts"],
  format: ["esm"],
  target: "es2022",
  platform: "node",
  outDir: "dist",
  clean: true,
  sourcemap: process.env.NODE_ENV === "development",
  splitting: false,
  bundle: true,
  minify: process.env.NODE_ENV === "production",
  treeshake: true,
  dts: false,
  define: {
    "process.env.BUILD_VERSION": JSON.stringify(
      process.env.BUILD_VERSION || "unknown"
    ),
    "process.env.NODE_ENV": JSON.stringify(
      process.env.NODE_ENV || "production"
    ),
  },
  noExternal: [/^@sn\//],
});
