// @ts-check
import path from "node:path";
import { fileURLToPath } from "node:url";

import { includeIgnoreFile } from "@eslint/compat";
import pluginJs from "@eslint/js";
import eslintConfigPrettier from "eslint-config-prettier";
// @ts-expect-error: TS2307
import importPlugin from "eslint-plugin-import";
import globals from "globals";
import tseslint from "typescript-eslint";

// https://eslint.org/docs/latest/use/configure/ignore#including-gitignore-files
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const gitignorePath = path.resolve(__dirname, ".gitignore");

export default tseslint.config(
  includeIgnoreFile(gitignorePath),
  { files: ["**/*.{js,mjs,cjs,ts}"] },
  { languageOptions: { globals: globals.node } },
  pluginJs.configs.recommended,
  importPlugin.flatConfigs.recommended,
  tseslint.configs.strictTypeChecked,
  tseslint.configs.stylisticTypeChecked,
  {
    languageOptions: {
      parserOptions: {
        projectService: true,
        tsconfigRootDir: import.meta.dirname,
      },
    },
  },
  {
    files: ["**/*.js"],
    ...tseslint.configs.disableTypeChecked,
  },
  {
    files: ["**/*.{ts,tsx}"],
    extends: [
      importPlugin.flatConfigs.recommended,
      importPlugin.flatConfigs.typescript,
    ],
    rules: {
      // (型情報が必要なものはここに)
      // ルールを強める方向への変更

      // ルールを緩める方向への変更
      // stringのみはちょっと厳しすぎる
      "@typescript-eslint/restrict-template-expressions": [
        "error",
        {
          allowNumber: true,
          allowBoolean: true,
          allowNullish: true,
          allowAny: false,
        },
      ],

      // ルールの無効化
      "@typescript-eslint/no-unnecessary-type-parameters": "off",
    },
  },
  eslintConfigPrettier,
  {
    rules: {
      // ルールを強める方向への変更
      eqeqeq: ["warn", "smart"],
      // お好みで
      "import/order": [
        "error",
        {
          groups: [
            "builtin",
            "external",
            "sibling",
            "parent",
            "object",
            "type",
            "index",
          ],
          alphabetize: { order: "asc", caseInsensitive: false },
          "newlines-between": "always",
        },
      ],
      // Loggerを推奨する
      "no-console": "warn",
      "@typescript-eslint/no-unused-vars": [
        "warn",
        {
          argsIgnorePattern: "^_",
          varsIgnorePattern: "^_",
          caughtErrorsIgnorePattern: "^_",
          destructuredArrayIgnorePattern: "^_",
        },
      ],
      "@typescript-eslint/ban-ts-comment": [
        "error",
        {
          // // @ts-expect-error: TS2307のように書く
          "ts-expect-error": { descriptionFormat: "^: TS\\d+.*$" },
          "ts-ignore": true,
          "ts-nocheck": false,
          "ts-check": false,
        },
      ],

      // ルールを緩める方向への変更
      // Errorは厳しすぎる
      "@typescript-eslint/no-non-null-assertion": "warn",

      // 不要なルールの無効化
      "import/no-unresolved": "off", // false positiveが多い
    },
  },
);
