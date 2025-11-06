import { swaggerUI } from "@hono/swagger-ui";
import { OpenAPIHono } from "@hono/zod-openapi";

import { setAllRoute } from "./_route.js";
import { type Env, middlewares } from "./middleware.js";

export const app = new OpenAPIHono<Env>({
  defaultHook: (result, c) => {
    // 日本語化したいなら: https://github.com/aiji42/zod-i18n
    if (!result.success) {
      return c.json(
        {
          ok: false,
          errors: result.error,
        },
        422,
      );
    }
    return;
  },
});

app.use(...middlewares);

// For Type use
// eslint-disable-next-line @typescript-eslint/no-unused-vars
const routes = setAllRoute(app);

app.doc31("/spec", (c) => ({
  openapi: "3.1.1",
  info: {
    version: "1.0.0",
    title: "FaaS Seed V2",
    contact: {},
    description: "FaaS Seed V2 Sample API",
  },
  servers: [
    {
      url: new URL(c.req.url).origin,
      description: "Current environment",
    },
  ],
  tags: [{ name: "all" }],
}));

app.get(
  "/docs",
  swaggerUI({
    url: "/spec",
  }),
);

export type AppType = typeof routes;
