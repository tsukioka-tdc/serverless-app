import { setTimeout } from "timers/promises";

import { createRoute, z } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { validationError } from "@/error.js";

const postRequestBody = z
  .object({
    id: z
      .string()
      .nonempty()
      .uuid("Invalid UUID format")
      .openapi({ examples: ["00000000-0000-0000-0000-000000000000"] }),
  })
  .openapi("longProcessPostRequestParams", {});

const postResponse = z
  .object({
    result: z.string().nonempty(),
  })
  .openapi({
    examples: [
      {
        result:
          "Process ID '00000000-0000-0000-0000-000000000000' was completed!",
      },
    ],
  });

const postRoute = createRoute({
  path: "/long-process",
  method: "post",
  operationId: "longProcessPost",
  description:
    "To learn the issue of serverless architecture, this endpoint is used to simulate a long-running process.",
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

export const postHandler: RouteHandler<typeof postRoute, Env> = async (c) => {
  const { id } = c.req.valid("json");
  // 1分間スリープする
  c.get("logger").info(`Starting long process for ID: ${id}`);
  await setTimeout(60000);
  c.get("logger").info(`ID: ${id} process completed!`);
  return c.json({ result: `Process ID '${id}' was completed!` }, 200);
};

export const routePair = [
  {
    route: postRoute,
    handler: postHandler,
  },
] as const;
