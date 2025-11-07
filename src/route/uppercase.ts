import { createRoute, z } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { validationError } from "@/error.js";

const postRequestBody = z
  .object({
    input: z
      .string()
      .nonempty()
      .openapi({ examples: ["hello world"] }),
  })
  .openapi("uppercasePostRequestParams", {});

const postResponse = z
  .object({
    output: z.string().nonempty(),
  })
  .openapi({
    examples: [
      {
        output: "HELLO WORLD",
      },
    ],
  });

const postRoute = createRoute({
  path: "/uppercase",
  method: "post",
  operationId: "uppercasePost",
  description: "UpperCaseに変換します",
  tags: ["all"],
  request: {
    body: {
      content: {
        "application/json": {
          schema: postRequestBody,
        },
      },
      required: true,
    },
  },
  responses: {
    200: {
      description: "OK",
      content: {
        "application/json": {
          schema: postResponse,
        },
      },
    },
    ...validationError,
  },
});

export const postHandler: RouteHandler<typeof postRoute, Env> = (c) => {
  const { input } = c.req.valid("json");

  // 入力文字列を大文字に変換
  const output = input.toUpperCase();

  return c.json({ output });
};

export const routePair = [
  {
    route: postRoute,
    handler: postHandler,
  },
] as const;
