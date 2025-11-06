import { createRoute, z } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { validationError } from "@/error.js";

const getResponse = z
  .object({
    apiDomain: z.string().nonempty(),
  })
  .openapi({
    examples: [
      {
        apiDomain: "localhost:3000",
      },
    ],
  });

const getRoute = createRoute({
  path: "/",
  method: "get",
  operationId: "indexGet",
  description: "description",
  tags: ["all"],
  responses: {
    200: {
      description: "OK",
      content: {
        "application/json": {
          schema: getResponse,
        },
      },
    },
    ...validationError,
  },
});

export const getHandler: RouteHandler<typeof getRoute, Env> = (c) => {
  const PORT = Number(process.env["PORT"]) || 8787;
  // TODO コンテナ上でデプロイしたときの挙動を考える
  const domainName = c.env.requestContext?.domainName ?? `localhost:${PORT}`;
  return c.json({ apiDomain: domainName }, 200);
};

export const routePair = [
  {
    route: getRoute,
    handler: getHandler,
  },
] as const;
