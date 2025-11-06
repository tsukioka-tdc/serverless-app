import { createRoute } from "@hono/zod-openapi";

import type { Env } from "@/middleware.js";
import type { RouteHandler } from "@hono/zod-openapi";

import { env } from "@/env.js";

const getRoute = createRoute({
  path: "/health",
  method: "get",
  operationId: "healthCheck",
  description: "health check",
  tags: ["all"],
  responses: {
    200: {
      description: "OK",
    },
    500: {
      description: "initError",
    },
  },
});

const getHandler: RouteHandler<typeof getRoute, Env> = (c) => {
  // initialize and validation env
  env(c);

  c.status(200);
  return c.body(null);
};

export const routePair = [
  {
    route: getRoute,
    handler: getHandler,
  },
] as const;
