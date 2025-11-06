import { createRoute, z } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { validationError } from "@/error.js";

const getRequestParams = z
  .object({
    name: z
      .string()
      .nonempty()
      .openapi({ examples: ["Tester"] }),
    age: z.coerce
      .number()
      .int()
      .positive()
      .openapi({ examples: [22] }),
  })
  .openapi("indexGetRequestParams", {});

const getResponse = z
  .object({
    message: z.string().nonempty(),
  })
  .openapi({
    examples: [
      {
        message: "Hello Tester!",
      },
    ],
  });

const getRoute = createRoute({
  path: "/valid",
  method: "get",
  operationId: "validGet",
  description: "description",
  tags: ["all"],
  request: {
    query: getRequestParams,
  },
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
  const { age, name } = c.req.valid("query");

  c.var.logger.info("100 years later", { age: age + 100 });

  return c.json({ message: `Hello ${name}!` }, 200);
};

export const routePair = [
  {
    route: getRoute,
    handler: getHandler,
  },
] as const;
