import { serve } from "@hono/node-server";

import { app } from "@/app.js";
import { Logger } from "@/logger.js";

const PORT = Number(process.env["PORT"]) || 8787;

const logger = new Logger({
  type: "pretty",
});
logger.info(`Listening to http://localhost:${PORT}`);

serve({ fetch: app.fetch, port: PORT });

// health check and caching
await app.request("/health");
