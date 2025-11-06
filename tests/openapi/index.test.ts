import { testClient } from "hono/testing";
import { describe, expect, test } from "vitest";

import { type AppType, app } from "@/app.js";

describe.concurrent("/", () => {
  describe.concurrent("GET", () => {
    test("ローカル環境はlocalhostのドメインを返す", async () => {
      const client = testClient<AppType>(app, {});
      const res = await client.index.$get();

      expect(await res.json()).toEqual({ apiDomain: "localhost:8787" });
    });

    test("APIGateway + Lambda環境はlambda環境下のドメインを返す", async () => {
      const client = testClient<AppType>(app, {
        requestContext: {
          domainName: "test.example.com",
        },
      });

      const res = await client.index.$get();

      expect(await res.json()).toEqual({ apiDomain: "test.example.com" });
    });
  });
});
