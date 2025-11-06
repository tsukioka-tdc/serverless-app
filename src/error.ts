import { type RouteConfig, z } from "@hono/zod-openapi";

const validationErrorSchema = z
  .object({
    ok: z.literal(false),
    errors: z.any(),
  })
  .openapi("ValidationError");

export const validationError: RouteConfig["responses"] = {
  422: {
    description: "validation Error",
    content: {
      "application/json": {
        schema: validationErrorSchema,
      },
    },
  },
};
