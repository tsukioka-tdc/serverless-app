import path from "path";

import { defineConfig } from "vitest/config";

const base = path.resolve(__dirname, "./src");

export default defineConfig({
  test: {
    alias: {
      "@": base,
    },
    coverage: {
      enabled: true,
      include: ["src/**/*.ts"],
      exclude: ["src/handler/**/*.ts", "src/app.ts"],
      all: true,
      reporter: ["cobertura", "html", "text-summary"],
    },
  },
});
