import { env as honoenv } from "hono/adapter";
import { z } from "zod";

import type { Context } from "hono";

const Env = z.object({
  TEST: z.string().default("TEST"),
});

export const env = <C extends Context>(c: C) => {
  // TODO キャッシュしたい
  return Env.parse(honoenv<z.infer<typeof Env>>(c));
};
